//+------------------------------------------------------------------+
//|                                             Fibo_Inspector.mq4   |
//| Read-only chart-object observer for DARIC FIBO (MT4).             |
//| Attach as a Custom Indicator to the same chart as DARIC FIBO.     |
//| No trading calls and no chart-object modifications are used.     |
//+------------------------------------------------------------------+
#property strict
#property indicator_chart_window
#property version   "1.00"
#property description "Read-only object and Fibonacci recorder for live charts and Strategy Tester Visual Mode."

input int    InpScanIntervalSeconds       = 1;
input int    InpMarketSampleSeconds       = 5;
input double InpTriggerRatio              = 0.382;
input double InpTakeProfitRatio           = 0.618;
input string InpOneCentObjectName         = "";     // Set only after One Cent identity is verified.

struct ObjectState
{
   string   name;
   int      type;
   string   signature;
   bool     present;
   bool     seen_current;
   bool     ever_seen;
};

ObjectState g_states[];
long        g_scan_sequence = 0;
long        g_event_sequence = 0;
long        g_snapshot_sequence = 0;
datetime    g_last_market_sample = 0;
string      g_session_id = "";

//---------------------------- CSV helpers ---------------------------
string Csv(string value)
{
   StringReplace(value, "\"", "\"\"");
   if(StringFind(value, ",") >= 0 || StringFind(value, "\"") >= 0 ||
      StringFind(value, "\r") >= 0 || StringFind(value, "\n") >= 0)
      return "\"" + value + "\"";
   return value;
}

bool AppendCsv(string file_name, string header, string row)
{
   int handle = FileOpen(file_name, FILE_READ|FILE_WRITE|FILE_TXT|FILE_ANSI|FILE_SHARE_READ|FILE_SHARE_WRITE);
   if(handle == INVALID_HANDLE)
   {
      Print("Fibo Inspector: cannot open ", file_name, ", error=", GetLastError());
      ResetLastError();
      return false;
   }

   if(FileSize(handle) == 0)
      FileWriteString(handle, header + "\r\n");

   FileSeek(handle, 0, SEEK_END);
   FileWriteString(handle, row + "\r\n");
   FileFlush(handle);
   FileClose(handle);
   return true;
}

string ObjectEventsHeader()
{
   return "schema_version,event_id,observation_time,chart_time,symbol,timeframe,scan_sequence,event_type,object_name,object_type,object_class,anchor1_time,anchor1_price,anchor2_time,anchor2_price,object_color,arrow_code,text_or_description,visibility_timeframes,signature";
}

string LevelSnapshotsHeader()
{
   return "snapshot_id,observation_time,chart_time,symbol,timeframe,fibo_object_name,fibo_anchor1_time,fibo_anchor1_price,fibo_anchor2_time,fibo_anchor2_price,level_index,level_ratio,level_price,trigger_ratio,take_profit_ratio";
}

string MarketContextHeader()
{
   return "observation_time,bar_time,symbol,timeframe,bid,ask,spread_points,current_bar_open,current_bar_high,current_bar_low,current_bar_close,previous_closed_bar_time,previous_bar_open,previous_bar_high,previous_bar_low,previous_bar_close";
}

string FormatTime(datetime value)
{
   if(value <= 0) return "";
   return TimeToString(value, TIME_DATE|TIME_SECONDS);
}

int FindState(string name, int type)
{
   for(int i=0; i<ArraySize(g_states); i++)
      if(g_states[i].name == name && g_states[i].type == type)
         return i;
   return -1;
}

int EnsureState(string name, int type)
{
   int index = FindState(name, type);
   if(index >= 0) return index;

   int n = ArraySize(g_states);
   if(ArrayResize(g_states, n+1) != n+1) return -1;
   g_states[n].name = name;
   g_states[n].type = type;
   g_states[n].signature = "";
   g_states[n].present = false;
   g_states[n].seen_current = false;
   g_states[n].ever_seen = false;
   return n;
}

string ObjectClass(string name, int type)
{
   if(type == OBJ_FIBO) return "FIBO";
   if(type == OBJ_ARROW && name == "UpArrow") return "BUY_ARROW";
   if(type == OBJ_ARROW && name == "DownArrow") return "SELL_ARROW";
   if(StringLen(InpOneCentObjectName) > 0 && name == InpOneCentObjectName)
      return "ONE_CENT";
   return "OTHER";
}

string ObjectTypeName(int type)
{
   switch(type)
   {
      case OBJ_VLINE: return "VLINE";
      case OBJ_HLINE: return "HLINE";
      case OBJ_TREND: return "TREND";
      case OBJ_TRENDBYANGLE: return "TRENDBYANGLE";
      case OBJ_CHANNEL: return "CHANNEL";
      case OBJ_REGRESSION: return "REGRESSION";
      case OBJ_PITCHFORK: return "PITCHFORK";
      case OBJ_GANNLINE: return "GANNLINE";
      case OBJ_GANNFAN: return "GANNFAN";
      case OBJ_GANNGRID: return "GANNGRID";
      case OBJ_FIBO: return "FIBO";
      case OBJ_FIBOTIMES: return "FIBOTIMES";
      case OBJ_FIBOFAN: return "FIBOFAN";
      case OBJ_FIBOARC: return "FIBOARC";
      case OBJ_EXPANSION: return "EXPANSION";
      case OBJ_RECTANGLE: return "RECTANGLE";
      case OBJ_TRIANGLE: return "TRIANGLE";
      case OBJ_ELLIPSE: return "ELLIPSE";
      case OBJ_ARROW: return "ARROW";
      case OBJ_LABEL: return "LABEL";
      case OBJ_TEXT: return "TEXT";
      case OBJ_BITMAP: return "BITMAP";
      case OBJ_BUTTON: return "BUTTON";
      case OBJ_BITMAP_LABEL: return "BITMAP_LABEL";
      case OBJ_EDIT: return "EDIT";
      case OBJ_EVENT: return "EVENT";
      case OBJ_RECTANGLE_LABEL: return "RECTANGLE_LABEL";
   }
   return "TYPE_" + IntegerToString(type);
}

// Read properties supported by the object's type. Unsupported properties return zero/empty.
void ReadObjectProperties(string name, int &type, datetime &time1, double &price1,
                          datetime &time2, double &price2, color &obj_color,
                          int &arrow_code, string &description, long &visibility)
{
   type = ObjectType(name);
   time1 = (datetime)ObjectGetInteger(0, name, OBJPROP_TIME1);
   price1 = ObjectGetDouble(0, name, OBJPROP_PRICE1);
   time2 = (datetime)ObjectGetInteger(0, name, OBJPROP_TIME2);
   price2 = ObjectGetDouble(0, name, OBJPROP_PRICE2);
   obj_color = (color)ObjectGetInteger(0, name, OBJPROP_COLOR);
   arrow_code = (int)ObjectGetInteger(0, name, OBJPROP_ARROWCODE);
   description = ObjectGetString(0, name, OBJPROP_TEXT);
   visibility = ObjectGetInteger(0, name, OBJPROP_TIMEFRAMES);
}

string BuildSignature(int type, datetime time1, double price1, datetime time2,
                      double price2, color obj_color, int arrow_code,
                      string description, long visibility)
{
   return IntegerToString(type) + "|" +
          IntegerToString((int)time1) + "|" + DoubleToString(price1, 10) + "|" +
          IntegerToString((int)time2) + "|" + DoubleToString(price2, 10) + "|" +
          IntegerToString((int)obj_color) + "|" + IntegerToString(arrow_code) + "|" +
          description + "|" + IntegerToString((int)visibility);
}

void WriteObjectEvent(string event_type, string name, int type, datetime time1,
                      double price1, datetime time2, double price2, color obj_color,
                      int arrow_code, string description, long visibility, string signature)
{
   g_event_sequence++;
   string event_id = g_session_id + "-" + IntegerToString((int)g_event_sequence);
   string row =
      "1.0," + Csv(event_id) + "," +
      Csv(FormatTime(TimeLocal())) + "," + Csv(FormatTime(TimeCurrent())) + "," +
      Csv(Symbol()) + "," + IntegerToString(Period()) + "," +
      IntegerToString((int)g_scan_sequence) + "," + Csv(event_type) + "," +
      Csv(name) + "," + Csv(ObjectTypeName(type)) + "," + Csv(ObjectClass(name, type)) + "," +
      Csv(FormatTime(time1)) + "," + Csv(DoubleToString(price1, Digits)) + "," +
      Csv(FormatTime(time2)) + "," + Csv(DoubleToString(price2, Digits)) + "," +
      Csv(IntegerToString((int)obj_color)) + "," + IntegerToString(arrow_code) + "," +
      Csv(description) + "," + Csv(IntegerToString((int)visibility)) + "," + Csv(signature);

   AppendCsv("Fibo_ObjectEvents.csv", ObjectEventsHeader(), row);
}

void WriteFiboSnapshot(string name, datetime time1, double price1, datetime time2, double price2)
{
   int levels = (int)ObjectGetInteger(0, name, OBJPROP_LEVELS);
   g_snapshot_sequence++;
   string snapshot_id = g_session_id + "-F" + IntegerToString((int)g_snapshot_sequence);
   string common =
      Csv(snapshot_id) + "," + Csv(FormatTime(TimeLocal())) + "," +
      Csv(FormatTime(TimeCurrent())) + "," + Csv(Symbol()) + "," +
      IntegerToString(Period()) + "," + Csv(name) + "," +
      Csv(FormatTime(time1)) + "," + Csv(DoubleToString(price1, Digits)) + "," +
      Csv(FormatTime(time2)) + "," + Csv(DoubleToString(price2, Digits));

   if(levels <= 0)
   {
      string row = common + ",-1,,," + DoubleToString(InpTriggerRatio, 6) + "," +
                   DoubleToString(InpTakeProfitRatio, 6);
      AppendCsv("Fibo_LevelSnapshots.csv", LevelSnapshotsHeader(), row);
      return;
   }

   for(int level=0; level<levels; level++)
   {
      double ratio = ObjectGetDouble(0, name, OBJPROP_LEVELVALUE, level);
      double level_price = price1 + (price2-price1)*ratio;
      string row = common + "," + IntegerToString(level) + "," +
                   DoubleToString(ratio, 10) + "," + DoubleToString(level_price, Digits) + "," +
                   DoubleToString(InpTriggerRatio, 6) + "," +
                   DoubleToString(InpTakeProfitRatio, 6);
      AppendCsv("Fibo_LevelSnapshots.csv", LevelSnapshotsHeader(), row);
   }
}

void ScanChartObjects()
{
   g_scan_sequence++;
   for(int s=0; s<ArraySize(g_states); s++) g_states[s].seen_current = false;

   int total = ObjectsTotal(0, 0, -1);
   for(int i=0; i<total; i++)
   {
      string name = ObjectName(0, i, 0, -1);
      if(name == "") continue;

      int type;
      datetime time1, time2;
      double price1, price2;
      color obj_color;
      int arrow_code;
      string description;
      long visibility;

      ReadObjectProperties(name, type, time1, price1, time2, price2,
                           obj_color, arrow_code, description, visibility);

      string signature = BuildSignature(type, time1, price1, time2, price2,
                                        obj_color, arrow_code, description, visibility);

      if(type == OBJ_FIBO)
      {
         int level_count = (int)ObjectGetInteger(0, name, OBJPROP_LEVELS);
         signature += "|L" + IntegerToString(level_count);
         for(int l=0; l<level_count; l++)
            signature += "|" + DoubleToString(ObjectGetDouble(0, name, OBJPROP_LEVELVALUE, l), 10);
      }

      int state_index = EnsureState(name, type);
      if(state_index < 0) continue;

      string event_type = "";
      if(!g_states[state_index].ever_seen)
         event_type = "CREATE";
      else if(!g_states[state_index].present)
         event_type = "REAPPEAR";
      else if(g_states[state_index].signature != signature)
         event_type = "CHANGE";

      if(event_type != "")
      {
         WriteObjectEvent(event_type, name, type, time1, price1, time2, price2,
                          obj_color, arrow_code, description, visibility, signature);
         if(type == OBJ_FIBO)
            WriteFiboSnapshot(name, time1, price1, time2, price2);
      }

      g_states[state_index].signature = signature;
      g_states[state_index].present = true;
      g_states[state_index].seen_current = true;
      g_states[state_index].ever_seen = true;
   }

   for(int j=0; j<ArraySize(g_states); j++)
   {
      if(!g_states[j].seen_current && g_states[j].present)
      {
         // Retain the last signature so a later return can be classified as REAPPEAR.
         WriteObjectEvent("DISAPPEAR", g_states[j].name, g_states[j].type,
                          0, 0.0, 0, 0.0, clrNONE, 0, "", 0,
                          g_states[j].signature);
         g_states[j].present = false;
      }
   }
}

void CaptureMarketContext()
{
   datetime now = TimeCurrent();
   if(g_last_market_sample > 0 && (now - g_last_market_sample) < InpMarketSampleSeconds)
      return;
   g_last_market_sample = now;

   double bid = Bid;
   double ask = Ask;
   double spread = (ask-bid)/Point;

   datetime current_bar_time = iTime(Symbol(), Period(), 0);
   datetime previous_bar_time = iTime(Symbol(), Period(), 1);

   string row =
      Csv(FormatTime(TimeLocal())) + "," + Csv(FormatTime(current_bar_time)) + "," +
      Csv(Symbol()) + "," + IntegerToString(Period()) + "," +
      DoubleToString(bid, Digits) + "," + DoubleToString(ask, Digits) + "," +
      DoubleToString(spread, 1) + "," +
      DoubleToString(iOpen(Symbol(), Period(), 0), Digits) + "," +
      DoubleToString(iHigh(Symbol(), Period(), 0), Digits) + "," +
      DoubleToString(iLow(Symbol(), Period(), 0), Digits) + "," +
      DoubleToString(iClose(Symbol(), Period(), 0), Digits) + "," +
      Csv(FormatTime(previous_bar_time)) + "," +
      DoubleToString(iOpen(Symbol(), Period(), 1), Digits) + "," +
      DoubleToString(iHigh(Symbol(), Period(), 1), Digits) + "," +
      DoubleToString(iLow(Symbol(), Period(), 1), Digits) + "," +
      DoubleToString(iClose(Symbol(), Period(), 1), Digits);

   AppendCsv("Fibo_MarketContext.csv", MarketContextHeader(), row);
}

//------------------------- Indicator events -------------------------
int OnInit()
{
   if(InpScanIntervalSeconds < 1 || InpMarketSampleSeconds < 1)
   {
      Print("Fibo Inspector: scan and market intervals must be at least one second.");
      return INIT_PARAMETERS_INCORRECT;
   }

   g_session_id = IntegerToString((int)TimeLocal()) + "-" +
                  IntegerToString((int)GetTickCount());
   Print("Fibo Inspector Indicator started. Session=", g_session_id,
         ". It must share this chart with DARIC FIBO. CSV files are in the terminal/tester Files sandbox.");

   EventSetTimer(InpScanIntervalSeconds);
   ScanChartObjects();
   CaptureMarketContext();
   return INIT_SUCCEEDED;
}

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   ScanChartObjects();
   CaptureMarketContext();
   return(rates_total);
}

void OnTimer()
{
   ScanChartObjects();
   CaptureMarketContext();
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   Print("Fibo Inspector Indicator stopped. Reason=", reason,
         ". CSV files: Fibo_ObjectEvents.csv, Fibo_LevelSnapshots.csv, Fibo_MarketContext.csv");
}
//+------------------------------------------------------------------+
