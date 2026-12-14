//+------------------------------------------------------------------+
//|                                                   NQREX.mq5       |
//|                        Copyright 2024, MetaQuotes Software Corp. |
//|                                                                  |
//+------------------------------------------------------------------+

#property description "NQ REX - NASDAQ ALGORITHMIC SYSTEM"
#property link        "https://kia64.ir"
#property description "NQ REX Trading Expert Advisor"
input string AllowedBroker = "AMarkets"; // Allowed broker name fragment; supports AMarkets server variants
input int TopDistance = 20; // Top Distance
input int LeftDistance = 10; // Left Distance
#define EXPIRATION_DATE "2027.01.20"
#define CORRECT_PASSWORD "Kia64"

#include <Trade\Trade.mqh>
CTrade m_trade;
bool NQLicenseOK = false;

// Dashboard zoom and responsive layout state.
#define NQ_BASE_FONT_SIZE 6
double NQPanelZoom = 0.95;
double NQPanelAutoScale = 1.0;
double NQPanelDpiScale = 1.0;
int NQPanelLastDPI = 0;
int NQPanelLastChartWidth = 0;
int NQPanelLastChartHeight = 0;
bool NQPanelForceRefresh = false;
bool NQPanelMinimized = false;


input string st ="==Security==";
input string user_password = "";
string Set = "==========Setting Bot=========";
string KamalEA = "NQ REX"; // in
int MagicNumber = 8398;//Magic Number                           // in
int MaxSpread = 500;//Legacy max spread in points (for open a trade)
bool KiaXAM_EnableSpreadFilter = true; // Enable live spread filter for new entries
double KiaXAM_MaxSpreadPrice = 2.50; // Maximum Bid/Ask difference in symbol price units

string Separo0="------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------";//------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

string Money = "IF MONEY MANAGEMENT IS FALSE, Kia64 WORK WITH 'Lots'";//MONEY MANAGEMENT SETTINGS  // in
input double Lots = 0.01;//Lots 
double LottoDaTradare;
bool MoneyManagement = false;//Money Management  // in
double RiskPercent = 1;//Risk Percent    //in

double MaxLot = 0;//Max Lot Amount (0 = disabled)    //in


string Separo1="------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------";//------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


string INDICATORS = "INDICATORS SETTINGS";     //in
bool EnableBollingerBands = true;//Enable Bollinger Bands   // in
enum ENUM_BB
  {
   SellAboveAndBuyBelow = 0,//Sell Above and Buy Below
   BuyAboveAndSellBelow = 1,//Buy Above and Sell Below
   UpTrendBuyAndDownTrendSell = 2,//Up Trend Buy and Down Trend Sell
   DownTrendBuyAndUpTrendSell = 3,//Down Trend Buy and Up Trend Sell
   CrossUpCentralBandInUpTrendBuy = 4, //Cross Up Central Band in Up Trend Buy
   CrossDownCentralBandInDownTrendBuy = 5 //Cross Down Central Band in Down Trend Buy
  };
ENUM_BB BollingerBandsStrategies = SellAboveAndBuyBelow;//Bollinger Bands Strategies  // in
enum ENUM_MOMENT
  {
   CurrentPrice = 0,//Current Price
   BarClosePrice = 1//Bar Close Price
  };
ENUM_MOMENT MomentOfTheSignal = BarClosePrice; //Moment of the Signal      //in
int BollingerBandsPeriod = 20;//Bollinger Bands Period                     //in
double BollingerBandsDeviations = 2.0;//Bollinger Bands Deviations         //in
ENUM_APPLIED_PRICE BollingerBandsPrice = PRICE_CLOSE;//Bollinger Bands Price    // in
ENUM_TIMEFRAMES BollingerBandsTimeframe = PERIOD_CURRENT;//Bollinger Bands Timeframe   //in




//ZONA INDICATORI NASCOSTA INIZIO
 string MA_Settings = "------------------------------------------------------------------------------------------------------------------------------------------------------------";//MA Settings
 bool EnableMa = false;//Enable Ma
 int FastMaPeriod = 70;//Fast Ma Period
 int SlowMaPeriod = 100;//Slow Ma Period
 ENUM_MA_METHOD MaMethod = MODE_SMA;//Ma Method
 ENUM_APPLIED_PRICE MaPrice = PRICE_CLOSE;//Ma Price
 ENUM_TIMEFRAMES MaTimeframe = PERIOD_CURRENT;//Ma Timeframe


 string Stochastic_Settings = "------------------------------------------------------------------------------------------------------------------------------------------------------------";//Stochastic Settings
 bool EnableStochastic = false;//Enable Stochastic
 int K_Period = 5;//K Period
 int D_Period = 3;//D Period
 int Slowing = 3;//Slowing
 int UpperLevel = 80;//Upper Level
 int LowerLevel = 20;//Lower Level
 ENUM_MA_METHOD StochasticMethod = MODE_SMA;
 ENUM_STO_PRICE StochasticPrice = STO_LOWHIGH;
 bool StochasticReverseRules = false;//Stochastic Reverse Rules
 ENUM_TIMEFRAMES StochasticTimeframe = PERIOD_CURRENT;//Stochastic Timeframe
enum StochasticValue
  {
   Main = 0,
   Signal = 1
  };
 StochasticValue StochasticMode = Main;//Stochastic Mode


 string CCI_Settings = "------------------------------------------------------------------------------------------------------------------------------------------------------------";//CCI Settings
 bool EnableCCI = false;//Enable CCI
 int CCIPeriods = 14;//CCI Periods
 int CCIUpperLevel = 100;//CCI Upper Level
 int CCILowerLevel = -100;//CCI Lower Level
 bool CCIReverseRules = false;//CCI Reverse Rules
 ENUM_TIMEFRAMES CCITimeframe = PERIOD_CURRENT;//CCI Timeframe
 ENUM_APPLIED_PRICE CCIPrice = PRICE_TYPICAL;//CCI Price


 string Parabolic_Sar =  "------------------------------------------------------------------------------------------------------------------------------------------------------------";//Parabolic Sar
 bool EnableSar = false;//Enable Parabolic Sar
 double SarStep = 0.02;//Sar Step
 double SarMaxStep = 0.2;//Sar Max Step
 ENUM_TIMEFRAMES SarTimeframe = PERIOD_CURRENT;//Sar Timeframe
 bool SarReverseRules = false; //Sar Reverse Rules
 bool SarOnlyOnCrossing = false;//Parabolic Sar Only On Crossing


 string Adx_Settings =  "------------------------------------------------------------------------------------------------------------------------------------------------------------";//Adx Settings
 bool EnableAdx = false;//Enable Adx
 int AdxPeriod = 14;//Adx Period
 int AdxLimit = 30;//Adx Limit
 bool AdxReverseRules = false;//Adx Reverse Rules
 ENUM_MA_METHOD AdxMethod = MODE_SMA;//Adx Method
 ENUM_APPLIED_PRICE AdxPrice = PRICE_CLOSE;//Adx Price
 ENUM_TIMEFRAMES AdxTimeframe = PERIOD_CURRENT;//Adx Timeframe


 string ATR_Settings =  "------------------------------------------------------------------------------------------------------------------------------------------------------------";//Atr Settings
 bool EnableAtr = false;//Enable Atr
 int AtrPeriod = 9;//Atr Period
 int AtrMinPoint = 10;//Atr Min Point
 int AtrMaxPoint = 100;//Atr Max Point
 ENUM_TIMEFRAMES AtrTimeframe = PERIOD_CURRENT;//Atr Timeframe

//ZONA INDICATORI NASCOSTA FINE


string Separo2="------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------";//------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


string orari="TRADING HOUR ON SYSTEM LOCAL TIME";//TRADING HOUR    // in
input bool EnableOrari = false;//Enable Time Filter                    
input int TradingStartHour = 0;//Trading Start Hour                      
input int TradingStartMinute = 0;//Trading Start Minute                  
input int TradingStopHour = 9;//Trading Stop Hour                         
input int TradingStopMinute = 0;//Trading Stop Minute                     
input bool CloseOutHour = false;//Close After Hours
int coefstart;
int coefstop;

string Separo3="------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------";//------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

string Days="TRADING DAYS";//TRADING DAYS      // in
bool Monday = true;                            // in
bool Tuesday = true;                           // in
bool Wednesday = true;                         // in
bool Thursday = true;                          // in
bool Friday = true;                            // in
bool Saturday = false;                         // in
bool Sunday = false;                           // in

string Separo4="------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------";//------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

string Direction="TRADING DIRECTIONS";//TRADING DIRECTIONS  // in
bool AllowBuy = true;//Allow Buy                            
bool AllowSell = true;//Allow Sell                          
bool AllowBuyAndSellAtSameTime = true; //Allow Buy and Sell at the same time    
bool AllowOrdersFromOthersPairsAtSameTime = true; //Allow Order From Others Charts, At Same Time    // in
string ForTheParameterAbove = "(if it is false, will not open orders if there are Open Trades with a Magic numbers between +10 and -10, Compared to the current Magic Number)";//For This Parameter Above    // in 
string Separo5="------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------";//------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

string TradeSettings="STANDARD TRADING SETTINGS";//TRADE SETTINGS  // in
int MaxBuyOrders = 50;//Max Buy Orders                             // in
int MaxSellOrders = 50;//Max Sell Orders                            // in

bool OneTradeBar = true;//One Trade Bar (if true, open max one trade for bar)     // in
bool DoNotOpenOrdersIfThereIsClosedOrderOnBar = true; //Do Not Open Orders if there is Closed Order On Current Bar     // in
ENUM_TIMEFRAMES OrderTimeframe = PERIOD_CURRENT;//Order Timeframe   (related to One Trade Bar and DoNotOpenOrders...)   // in
int AlternationOpeningBars = 0;//Alternation Opening Bars   (related to One Trade Bar)

string Separo6="------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------";//------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

string GridSettings="GRID TRADING SETTINGS";//GRID SETTINGS  // in

bool EnableGrid = true; //Enable Grid                 // in
bool GridOrdersComplyMaxSpreadConditions = true; //Grid Orders Comply Max Spread Conditions    // in
bool GridOrdersComplyIndicatorsConditions = false; //Grid Orders Comply Indicators Conditions   // in
bool GridOrdersComplyHoursConditions = false; //Grid Orders Comply Hours Conditions         // in
bool GridOrdersComplyWeekDaysConditions = false; //Grid Orders Comply Week Days Conditions   // in


enum tipigestione
  {
   LotsSum = 0,//Lots Sum
   Martingale = 1,//Martingale
   AllLotsSum = 2,//All Lots Sum
   Fix = 3//Fix
  };

tipigestione GridManagement = LotsSum;//Grid Management  // in

double CoefficientGridManagement = 1;//Coefficient Grid Management  // in

input int GridStepPoints = 500;// Grid Distance (Points)
double MinDistanceMultiplier = 1;   //Min Distance Multiplier (multiply Min Distance for each order) // in
bool OneTradeBarGrid = true;//One Trade Bar Grid (if true, open max one trade for bar)   // in

ENUM_TIMEFRAMES NewOpenPeriod = PERIOD_CURRENT;//Grid Order Timeframe (Related to One Trade Bar Grid)   // in

bool MinDistanceOnAtr = false;//Min Distance On Atr     // in
int DistanceAtrPeriod = 9;//Atr Period      // in
double AtrMultiplier = 2;//Atr Multiplier    // in
ENUM_TIMEFRAMES DistanceAtrTimeframe = PERIOD_CURRENT;//Atr Timeframe  // in



string Separo6_5="------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------";//------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


string IndicatorsCloseSettings = "CLOSURE ON INDICATOR";//CLOSURE ON INDICATOR   // in

bool EnableClosingOnBollingerBands = false;//Enable Closing on Bollinger Bands  // in
enum ENUM_CLOSEBB
  {
   CloseOnOppositeSignal = 0,//Close on Opposite Signal
   CloseOnTheCentralBand = 1//Close on Central Band
  };
ENUM_CLOSEBB ClosureType = CloseOnOppositeSignal;//Closure Type    // in
string Note55 = "'Close on Central Band' Work only with 'Sell Above and Buy Below' and 'Buy Above and Sell Below'";//Note:   // in
bool RespectSpreadAllowedWhileClosingOnIndicator = true; //Respect Spread Allowed While Closing On Indicator    // in



string Separo7="------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------";//------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


string TargetSettings = "GAIN/LOSS TARGET SETTINGS";//TARGET SETTINGS   // in
enum ENUM_NQREX_TP_MODE
  {
   Micro = 0,    // Micro - $0.05
   Standard = 1, // Standard - $0.075
   Pro = 2       // Pro - $0.10
  };
input ENUM_NQREX_TP_MODE NQREX_TakeProfitMode = Standard; // TP Mode
int TakeTarget = 1000;//Take Target     // in
int TakeTargetBuy = 0;
int TakeTargetSell = 0;

bool DifferentTakeTargetForFirstOrder = false;   //Different Take Target For First Order   // in
int TakeTargetFirstOrder = 50; //Take Target First Order        // in

bool TakeTargetOnAtr = false;//Take Target On Atr
int TakeTargetAtrPeriod = 9;//Take Target Atr Period
double TakeTargetAtrMultiplier = 2;//Take Target Atr Multiplier
 ENUM_TIMEFRAMES TakeTargetAtrTimeframe = PERIOD_CURRENT;//Take Target Atr Timeframe



int StopTarget = 500;//Stop Target      // in

enum ENUM_STOPTARGET_TYPE
  {
   Default = 0,//Default
   FirstOrder = 1,//First Order
   Disabled = 2 //Disabled
  };

ENUM_STOPTARGET_TYPE StopTargetMode = Disabled;//Stop Target Mode     // in


bool OnlyEndOfBar = false;//Close Trades Only at End Of Bar      // in
datetime EndBar;


enum ClosureModality
  {
   AveragePoint = 0,          //Average Point
   AveragePointWeighted = 1,  //Average Point Weighted
   Breakeven = 2,             //Breakeven
   FixPoint = 3,              //Fix Point
   //LastDD = 7                //LastDD
  };


 ClosureModality CloseMode = AveragePointWeighted;//Close Mode   // in



string MonetaryLoss = "Monetary Loss Settings";//Monetary Loss  // in
input bool MonetaryStopLoss = false;//Money Loss Protection
bool EveryMicrolot = false;//If true, Multiply Monetary Stop Loss Amount*Start Lot size*100   
input bool StopTradingWhenHit = false;//Stop After Loss
input int MaximumMonetaryLoss = 35;//Max Money Loss

string PercentageLoss = "Percentage Loss Settings";//Percentage Loss // in
input bool CloseInPercentageLoss = false;//Loss Protection
input bool StopTradingAfterPercentageLoss = false;//Stop After Loss
input int LossPercentage = 25;//Max Loss %

string DailyProfitSettings = "DAILY PROFIT PROTECTION";
input bool DailyProfitProtection = false; // Daily Profit Guard
input double DailyProfitTargetPercent = 1.0; // Target %

string Separo8="------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------";//------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


string Average_Trailing_Stop = "--------------------------";//Average Virtual Trailing Stop    // in
bool EnableAverageTrailingStop = false;//Enable Average Trailing Stop    // in
bool   AverageOnlyInProfit = true;//Only In Profit      //in
int AverageBrokerCommission = 7;//Broker Commission    // in
int    AverageTrailingStop  =50;  //Average Trailing Stop Value   // in
int    AverageTrailingStep  =10;   //Average Trailing Step Value   // in


string Separo9="------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------";//------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

string CloseSettings="CLOSE TRADING SETTINGS";//CLOSE TRADE SETTINGS   // in


bool FreezesAllFriday = false;//Freezes All Friday // in
int FreezesHour = 18;//Freezes Hour     // in
bool CloseFriday = false;//Close Friday Night   // in
int CloseFridayHour = 18;//Close Friday Hour    // in
bool ForcedCloseFriday = false;//Forced Close Friday Night  //in
int ForcedCloseFridayHour = 23;//Forced Close Friday Hour     // in






string Separo10="------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------";//------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
string GraphicSettings = "GRAPHIC SETTINGS"; //GRAPHIC SETTINGS // in

string CustomComment = "NQ REX";//Custom Comment (each order will show this comment in the trades) //in

bool ShowPanel = true; //Show Panel // in
bool ShowButton = false;//Show Button  // in
bool CustomChart = true;//Custom Chart   // in
 int SpreadValueForAlert = 10; //Spread Value for Alert
 int LatencyValueForAlert = 30000;//Latency Value for Alert in Microseconds (1000 = 1 Milliseconds)
bool SiamoInTestOscuro = false;

string Separo11="------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------";//------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

string Optimization = "OPTIMIZATION SETTINGS";//OPTIMIZATION   // in
int MinimumTrades = 100;//Minimum Trades for "OnTester" result  // in


bool AllowNetting = false;//Allow Trading on Netting Account  // in


//ADATTAMENTI MT5

double Bid_ = 0;	
double Ask_ = 0;

// Persistent run-state: daily-profit pauses auto-resume next broker day;
// manual pauses and loss locks remain until PLAY is pressed.
enum NQREX_RUN_STATE
{
   NQREX_ACTIVE = 0,
   NQREX_MANUAL_PAUSE = 1,
   NQREX_DAILY_PROFIT_PAUSE = 2,
   NQREX_MONEY_LOCK = 3,
   NQREX_PERCENT_LOCK = 4
};
string NQREXProtectionPrefix()
{
   string symbolKey=_Symbol;
   StringReplace(symbolKey,".","_");
   StringReplace(symbolKey,"-","_");
   StringReplace(symbolKey,"#","_");
   return "NQX_"+IntegerToString((long)AccountInfoInteger(ACCOUNT_LOGIN))+"_"+
          IntegerToString(MagicNumber)+"_"+symbolKey;
}
int NQREXBrokerDayStamp()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(),dt);
   return dt.year*10000+dt.mon*100+dt.day;
}
NQREX_RUN_STATE NQREXGetRunState()
{
   string key=NQREXProtectionPrefix()+"_STATE";
   if(!GlobalVariableCheck(key)) return NQREX_ACTIVE;
   int value=(int)GlobalVariableGet(key);
   if(value<NQREX_ACTIVE || value>NQREX_PERCENT_LOCK) return NQREX_ACTIVE;
   return (NQREX_RUN_STATE)value;
}
void NQREXSetRunState(NQREX_RUN_STATE state)
{
   GlobalVariableSet(NQREXProtectionPrefix()+"_STATE",(double)state);
   GlobalVariablesFlush();
}
double NQREXDailyStartingEquity()
{
   string key=NQREXProtectionPrefix()+"_BASE";
   if(!GlobalVariableCheck(key)) return AccountInfoDouble(ACCOUNT_EQUITY);
   return GlobalVariableGet(key);
}
double NQREXDailyProfitPercent()
{
   double base=NQREXDailyStartingEquity();
   if(base<=0.0) return 0.0;
   return ((AccountInfoDouble(ACCOUNT_EQUITY)-base)/base)*100.0;
}
double NQREXDailyProfitUsagePercent()
{
   if(!DailyProfitProtection || DailyProfitTargetPercent<=0.0) return 0.0;
   return MathMax(0.0,MathMin(100.0,(NQREXDailyProfitPercent()/DailyProfitTargetPercent)*100.0));
}
void NQREXInitializeProtection()
{
   string prefix=NQREXProtectionPrefix();
   string stateKey=prefix+"_STATE", dayKey=prefix+"_DAY";
   string baseKey=prefix+"_BASE", overrideKey=prefix+"_OVERRIDE";
   int today=NQREXBrokerDayStamp();
   if(!GlobalVariableCheck(stateKey)) GlobalVariableSet(stateKey,(double)NQREX_ACTIVE);
   if(!GlobalVariableCheck(dayKey) || (int)GlobalVariableGet(dayKey)!=today)
   {
      if(NQREXGetRunState()==NQREX_DAILY_PROFIT_PAUSE) NQREXSetRunState(NQREX_ACTIVE);
      GlobalVariableSet(dayKey,(double)today);
      GlobalVariableSet(baseKey,AccountInfoDouble(ACCOUNT_EQUITY));
      GlobalVariableSet(overrideKey,0.0);
   }
   else if(!GlobalVariableCheck(baseKey))
      GlobalVariableSet(baseKey,AccountInfoDouble(ACCOUNT_EQUITY));
}
void NQREXUpdateDailyProtection()
{
   string prefix=NQREXProtectionPrefix();
   string dayKey=prefix+"_DAY", baseKey=prefix+"_BASE", overrideKey=prefix+"_OVERRIDE";
   int today=NQREXBrokerDayStamp();
   if(!GlobalVariableCheck(dayKey) || (int)GlobalVariableGet(dayKey)!=today)
   {
      if(NQREXGetRunState()==NQREX_DAILY_PROFIT_PAUSE)
      {
         NQREXSetRunState(NQREX_ACTIVE);
         Print("NQ REX: new broker day started; daily-profit pause released automatically.");
      }
      GlobalVariableSet(dayKey,(double)today);
      GlobalVariableSet(baseKey,AccountInfoDouble(ACCOUNT_EQUITY));
      GlobalVariableSet(overrideKey,0.0);
   }
   if(!DailyProfitProtection || DailyProfitTargetPercent<=0.0) return;
   if(NQREXGetRunState()!=NQREX_ACTIVE) return;
   if(GlobalVariableCheck(overrideKey) && (int)GlobalVariableGet(overrideKey)==today) return;
   double dailyProfit=NQREXDailyProfitPercent();
   if(dailyProfit>=DailyProfitTargetPercent)
   {
      NQREXSetRunState(NQREX_DAILY_PROFIT_PAUSE);
      Print("NQ REX: daily profit target reached (",DoubleToString(dailyProfit,2),
            "%). New entries paused until next broker day or manual PLAY.");
   }
}
void NQREXManualPlay()
{
   NQREXSetRunState(NQREX_ACTIVE);
   GlobalVariableSet(NQREXProtectionPrefix()+"_OVERRIDE",(double)NQREXBrokerDayStamp());
   GlobalVariablesFlush();
}
void NQREXManualPause(){ NQREXSetRunState(NQREX_MANUAL_PAUSE); }
bool NQREXCanOpenTrades(){ return NQREXGetRunState()==NQREX_ACTIVE; }
void NQREXUpdateControlHeader();
ENUM_ORDER_TYPE OP_BUY = ORDER_TYPE_BUY;	
ENUM_ORDER_TYPE OP_SELL = ORDER_TYPE_SELL;	




//+------------------------------------------------------------------+
//| MANUAL GRID MODULE - BEGIN                                       |
//| Isolated manual grid. Disable by commenting this entire section  |
//| and the guarded event-hook blocks marked MG MODULE HOOK.          |
//+------------------------------------------------------------------+
#define NQREX_MANUAL_GRID_ENABLED

input double MG_InitialLot = 0.01;       // User-selected first manual-grid lot
const ulong MG_MagicNumber = 839801;    // Internal Manual Grid identifier; keep different from the EA MagicNumber

CTrade MG_Trade;
double MG_InternalProfit = 0.0;
string MG_IncrementText = "0.02";
double MG_CurrentInitialLot = 0.01;

#define MG_BUY_BUTTON   "MG_START_BUY"
#define MG_SELL_BUTTON  "MG_START_SELL"
#define MG_CLOSE_BUTTON "MG_CLOSE_GRID"
#define MG_INCREMENT_MINUS_BUTTON "MG_INCREMENT_MINUS"
#define MG_INCREMENT_PLUS_BUTTON  "MG_INCREMENT_PLUS"
#define MG_STARTLOT_MINUS_BUTTON "MG_STARTLOT_MINUS"
#define MG_STARTLOT_PLUS_BUTTON  "MG_STARTLOT_PLUS"

bool MG_IsHedgingAccount()
{
   return (AccountInfoInteger(ACCOUNT_MARGIN_MODE)==ACCOUNT_MARGIN_MODE_RETAIL_HEDGING);
}

bool MG_GetState(int &direction,double &largestLot,int &count)
{
   direction=0;
   largestLot=0.0;
   count=0;
   for(int i=PositionsTotal()-1;i>=0;i--)
   {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0) continue;
      if(PositionGetString(POSITION_SYMBOL)!=_Symbol) continue;
      if((ulong)PositionGetInteger(POSITION_MAGIC)!=MG_MagicNumber) continue;

      ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
      int currentDirection=(type==POSITION_TYPE_BUY ? 1 : -1);
      if(direction!=0 && direction!=currentDirection)
      {
         Print("Manual Grid: mixed directions detected for its Magic Number; new entries are blocked.");
         return false;
      }
      direction=currentDirection;
      largestLot=MathMax(largestLot,PositionGetDouble(POSITION_VOLUME));
      count++;
   }
   return true;
}

double MG_NormalizeVolume(double volume)
{
   double step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(step<=0.0) return 0.0;
   return NormalizeDouble(MathRound(volume/step)*step,8);
}

bool MG_ValidVolume(double volume)
{
   double minLot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double maxLot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
   double step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(step<=0.0 || volume<minLot-1e-8 || volume>maxLot+1e-8) return false;
   double aligned=MG_NormalizeVolume(volume);
   return (MathAbs(aligned-volume)<=MathMax(1e-8,step*1e-6));
}

string MG_StartLotStorageKey()
{
   uint symbolHash=2166136261;
   for(int i=0;i<StringLen(_Symbol);i++) symbolHash=(symbolHash^(uint)StringGetCharacter(_Symbol,i))*16777619;
   string login=StringFormat("%I64d",AccountInfoInteger(ACCOUNT_LOGIN));
   string magic=IntegerToString((int)(MG_MagicNumber%2147483647));
   return "NQMG_START_"+login+"_"+magic+"_"+IntegerToString((int)symbolHash);
}
int MG_VolumeDigits()
{
   double step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP); int digits=0;
   while(digits<8 && MathAbs(step-MathRound(step))>1e-8){step*=10.0;digits++;}
   return digits;
}
void MG_InitializeStartLot()
{
   MG_CurrentInitialLot=MG_InitialLot; string key=MG_StartLotStorageKey();
   if(GlobalVariableCheck(key)){double saved=GlobalVariableGet(key);if(MG_ValidVolume(saved))MG_CurrentInitialLot=saved;else Print("Manual Grid: saved START LOT is invalid for this symbol; using the input default.");}
}
bool MG_AdjustStartLot(int adjustment)
{
   if(adjustment==0)return false; double step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(step<=0.0||!MG_ValidVolume(MG_CurrentInitialLot)){Print("Manual Grid: START LOT is invalid or incompatible with the symbol volume step.");return false;}
   double requested=MG_CurrentInitialLot+(adjustment*step); double candidate=MG_NormalizeVolume(requested);
   if(!MG_ValidVolume(candidate)||MathAbs(candidate-requested)>MathMax(1e-8,step*1e-6)){Print("Manual Grid: START LOT cannot be changed beyond the broker volume limits.");return false;}
   ResetLastError(); if(GlobalVariableSet(MG_StartLotStorageKey(),candidate)==0){Print("Manual Grid: failed to persist START LOT. Error=",GetLastError());return false;}
   MG_CurrentInitialLot=candidate;
   if(ObjectFind(0,"MG_STARTLOT_EDIT")>=0)ObjectSetString(0,"MG_STARTLOT_EDIT",OBJPROP_TEXT,DoubleToString(candidate,MG_VolumeDigits()));
   ChartRedraw(0);return true;
}
bool MG_AdjustIncrement(int adjustment)
{
   if(adjustment==0) return false;
   double step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(step<=0.0) return false;
   string currentText=MG_IncrementText;
   if(ObjectFind(0,"MG_INCREMENT_EDIT")>=0)
   {
      string editText=ObjectGetString(0,"MG_INCREMENT_EDIT",OBJPROP_TEXT);
      if(StringLen(editText)>0) currentText=editText;
   }
   double currentValue=StringToDouble(currentText);
   double currentNormalized=MG_NormalizeVolume(currentValue);
   double tolerance=MathMax(1e-8,step*1e-6);
   if(currentValue<=0.0 || MathAbs(currentNormalized-currentValue)>tolerance)
   {
      Print("Manual Grid: current lot increase must be positive and aligned to the symbol volume step.");
      return false;
   }
   double requestedValue=currentValue+(adjustment*step);
   double newValue=MG_NormalizeVolume(requestedValue);
   if(newValue<=0.0 || MathAbs(newValue-requestedValue)>tolerance)
   {
      Print("Manual Grid: lot increase must remain positive and aligned to the symbol volume step.");
      return false;
   }
   int digits=0;
   double scaledStep=step;
   while(digits<8 && MathAbs(scaledStep-MathRound(scaledStep))>1e-8)
   {
      scaledStep*=10.0;
      digits++;
   }
   MG_IncrementText=DoubleToString(newValue,digits);
   if(ObjectFind(0,"MG_INCREMENT_EDIT")>=0)
      ObjectSetString(0,"MG_INCREMENT_EDIT",OBJPROP_TEXT,MG_IncrementText);
   ChartRedraw(0);
   return true;
}

bool MG_OpenLevel(int requestedDirection)
{
   if(!MG_IsHedgingAccount())
   {
      Print("Manual Grid: a Hedging account is required. Netting accounts are not supported.");
      return false;
   }
   if(MG_MagicNumber==0 || MathAbs((double)MG_MagicNumber-(double)MagicNumber)<=10.0)
   {
      Print("Manual Grid: its Magic Number must be non-zero and outside the main EA Magic Number +/- 10 range.");
      return false;
   }

   int activeDirection=0,count=0;
   double largestLot=0.0;
   if(!MG_GetState(activeDirection,largestLot,count)) return false;
   if(count>0 && activeDirection!=requestedDirection)
   {
      Print("Manual Grid: opposite direction is blocked until the active manual grid is closed.");
      return false;
   }

   double requestedLot=MG_CurrentInitialLot;
   double volumeStep=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(count>0)
   {
      string incrementText=ObjectGetString(0,"MG_INCREMENT_EDIT",OBJPROP_TEXT);
      double incrementLot=StringToDouble(incrementText);
      double normalizedIncrement=MG_NormalizeVolume(incrementLot);
      if(volumeStep<=0.0 || incrementLot<=0.0 ||
         MathAbs(normalizedIncrement-incrementLot)>MathMax(1e-8,volumeStep*1e-6))
      {
         Print("Manual Grid: lot increase must be a positive value aligned to the symbol volume step.");
         return false;
      }
      requestedLot=largestLot+incrementLot;
   }

   double volume=MG_NormalizeVolume(requestedLot);
   if(!MG_ValidVolume(volume) || volumeStep<=0.0 ||
      MathAbs(volume-requestedLot)>MathMax(1e-8,volumeStep*1e-6))
   {
      Print("Manual Grid: requested volume is outside the symbol limits or is not aligned to the volume step. Requested=",DoubleToString(requestedLot,8));
      return false;
   }

   MqlTick tick;
   if(!SymbolInfoTick(_Symbol,tick) || tick.ask<=0.0 || tick.bid<=0.0)
   {
      Print("Manual Grid: current market prices are unavailable.");
      return false;
   }

   MG_Trade.SetExpertMagicNumber(MG_MagicNumber);
   MG_Trade.SetTypeFillingBySymbol(_Symbol);
   MG_Trade.SetAsyncMode(false);

   bool sent=false;
   if(requestedDirection>0)
      sent=MG_Trade.Buy(volume,_Symbol,0.0,0.0,0.0,"NQREX Manual Grid BUY");
   else
      sent=MG_Trade.Sell(volume,_Symbol,0.0,0.0,0.0,"NQREX Manual Grid SELL");

   uint retcode=MG_Trade.ResultRetcode();
   if(!sent || (retcode!=TRADE_RETCODE_DONE && retcode!=TRADE_RETCODE_DONE_PARTIAL && retcode!=TRADE_RETCODE_PLACED))
   {
      Print("Manual Grid: order failed. Retcode=",retcode," ",MG_Trade.ResultRetcodeDescription());
      return false;
   }
   Print("Manual Grid: level opened. Direction=",(requestedDirection>0 ? "BUY" : "SELL"),
         ", volume=",DoubleToString(volume,8),", price=",DoubleToString(MG_Trade.ResultPrice(),_Digits));
   return true;
}

double MG_TotalProfit()
{
   double total=0.0;
   for(int i=PositionsTotal()-1;i>=0;i--)
   {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0) continue;
      if(PositionGetString(POSITION_SYMBOL)!=_Symbol) continue;
      if((ulong)PositionGetInteger(POSITION_MAGIC)!=MG_MagicNumber) continue;

      total+=PositionGetDouble(POSITION_PROFIT)+PositionGetDouble(POSITION_SWAP);
      ulong positionId=(ulong)PositionGetInteger(POSITION_IDENTIFIER);
      if(positionId>0 && HistorySelectByPosition(positionId))
      {
         int deals=HistoryDealsTotal();
         for(int d=0;d<deals;d++)
         {
            ulong deal=HistoryDealGetTicket(d);
            if(deal>0)
               total+=HistoryDealGetDouble(deal,DEAL_COMMISSION);
         }
      }
   }
   return total;
}

#define MG_TP_DISTANCE_POINTS 500.0

void MG_DeleteTakeProfitLines()
{
   if(ObjectFind(0,"MG_TP_BUY")>=0) ObjectDelete(0,"MG_TP_BUY");
   if(ObjectFind(0,"MG_TP_SELL")>=0) ObjectDelete(0,"MG_TP_SELL");
}

void MG_UpdateTakeProfit()
{
   if(!MG_IsHedgingAccount())
   {
      MG_DeleteTakeProfitLines();
      return;
   }

   double weightedPrice=0.0;
   double totalVolume=0.0;
   int direction=0;
   bool mixedDirections=false;

   for(int i=PositionsTotal()-1;i>=0;i--)
   {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0) continue;
      if(PositionGetString(POSITION_SYMBOL)!=_Symbol) continue;
      if((ulong)PositionGetInteger(POSITION_MAGIC)!=MG_MagicNumber) continue;

      ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
      int currentDirection=(type==POSITION_TYPE_BUY ? 1 : (type==POSITION_TYPE_SELL ? -1 : 0));
      if(currentDirection==0) continue;
      if(direction!=0 && direction!=currentDirection)
      {
         mixedDirections=true;
         break;
      }

      direction=currentDirection;
      double volume=PositionGetDouble(POSITION_VOLUME);
      weightedPrice+=PositionGetDouble(POSITION_PRICE_OPEN)*volume;
      totalVolume+=volume;
   }

   if(mixedDirections || direction==0 || totalVolume<=0.0)
   {
      MG_DeleteTakeProfitLines();
      if(mixedDirections)
         Print("Manual Grid TP: mixed BUY/SELL positions detected; automatic TP is suspended for safety.");
      return;
   }

   double averagePrice=weightedPrice/totalVolume;
   double targetPrice=averagePrice+(direction>0 ? 1.0 : -1.0)*MG_TP_DISTANCE_POINTS*_Point;
   targetPrice=NormalizeDouble(targetPrice,_Digits);

   string activeLine=(direction>0 ? "MG_TP_BUY" : "MG_TP_SELL");
   string inactiveLine=(direction>0 ? "MG_TP_SELL" : "MG_TP_BUY");
   if(ObjectFind(0,inactiveLine)>=0) ObjectDelete(0,inactiveLine);

   if(ObjectFind(0,activeLine)<0)
   {
      if(!ObjectCreate(0,activeLine,OBJ_HLINE,0,0,targetPrice))
      {
         Print("Manual Grid TP: failed to create target line. Error=",GetLastError());
         return;
      }
      ObjectSetInteger(0,activeLine,OBJPROP_COLOR,clrGreenYellow);
      ObjectSetInteger(0,activeLine,OBJPROP_STYLE,STYLE_DASH);
      ObjectSetInteger(0,activeLine,OBJPROP_WIDTH,1);
      ObjectSetInteger(0,activeLine,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,activeLine,OBJPROP_HIDDEN,true);
      ObjectSetString(0,activeLine,OBJPROP_TEXT,(direction>0 ? "Manual Grid BUY TP" : "Manual Grid SELL TP"));
   }
   else
   {
      ObjectSetDouble(0,activeLine,OBJPROP_PRICE,targetPrice);
   }

   MqlTick tick;
   if(!SymbolInfoTick(_Symbol,tick)) return;

   if(direction>0 && tick.bid>=targetPrice)
   {
      Print("Manual Grid TP reached for BUY. Closing only Manual Grid positions. Target=",
            DoubleToString(targetPrice,_Digits));
      MG_CloseGrid();
      MG_DeleteTakeProfitLines();
   }
   else if(direction<0 && tick.ask<=targetPrice)
   {
      Print("Manual Grid TP reached for SELL. Closing only Manual Grid positions. Target=",
            DoubleToString(targetPrice,_Digits));
      MG_CloseGrid();
      MG_DeleteTakeProfitLines();
   }
}

void MG_CloseGrid()
{
   if(!MG_IsHedgingAccount())
   {
      Print("Manual Grid: close operation requires a Hedging account; no account-wide close was attempted.");
      return;
   }

   MG_Trade.SetExpertMagicNumber(MG_MagicNumber);
   MG_Trade.SetTypeFillingBySymbol(_Symbol);
   MG_Trade.SetAsyncMode(false);
   int failures=0;

   for(int i=PositionsTotal()-1;i>=0;i--)
   {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0) continue;
      if(PositionGetString(POSITION_SYMBOL)!=_Symbol) continue;
      if((ulong)PositionGetInteger(POSITION_MAGIC)!=MG_MagicNumber) continue;

      if(!MG_Trade.PositionClose(ticket))
      {
         failures++;
         Print("Manual Grid: failed to close ticket ",ticket,". Retcode=",MG_Trade.ResultRetcode(),
               " ",MG_Trade.ResultRetcodeDescription());
      }
   }
   if(failures==0) Print("Manual Grid: close request completed for matching manual-grid positions only.");
}

void MG_DeletePanelControls()
{
   if(ObjectFind(0,"MG_INCREMENT_EDIT")>=0)
   {
      string currentText=ObjectGetString(0,"MG_INCREMENT_EDIT",OBJPROP_TEXT);
      if(StringLen(currentText)>0) MG_IncrementText=currentText;
   }
   ObjectDelete(0,MG_BUY_BUTTON);
   ObjectDelete(0,MG_SELL_BUTTON);
   ObjectDelete(0,MG_CLOSE_BUTTON);
   ObjectDelete(0,MG_INCREMENT_MINUS_BUTTON);
   ObjectDelete(0,MG_INCREMENT_PLUS_BUTTON);
   ObjectDelete(0,MG_STARTLOT_MINUS_BUTTON);
   ObjectDelete(0,MG_STARTLOT_PLUS_BUTTON);
   ObjectDelete(0,"MG_STARTLOT_LABEL");
   ObjectDelete(0,"MG_STARTLOT_EDIT");
   ObjectDelete(0,"MG_CARD_BG");
   ObjectDelete(0,"MG_CARD_ACCENT");
   ObjectDelete(0,"MG_CARD_TITLE");
   ObjectDelete(0,"MG_INCREMENT_LABEL");
   ObjectDelete(0,"MG_INCREMENT_EDIT");
}

void MG_CreatePanelCard(int x,int y,int w,int h)
{
   MG_DeletePanelControls();
   NQCreateRect("MG_CARD_BG",x,y,w,h,NQ_CARD,NQ_BORDER);
   NQCreateRect("MG_CARD_ACCENT",x,y,w,MathMax(1,NQScaleY(2)),NQ_PURPLE,NQ_PURPLE);
   ObjectSetInteger(0,"MG_CARD_ACCENT",OBJPROP_ZORDER,2);
   NQCreateLabel("MG_CARD_TITLE",x+NQScaleX(12),y+NQScaleY(7),"MANUAL GRID",NQScaleFont(6),NQ_PURPLE,true);
   int gap=NQScaleX(6),buttonY=y+NQScaleY(25),buttonH=MathMax(18,NQScaleY(22));
   int buttonW=MathMax(1,(w-2*gap)/3);
   NQCreateButton(MG_BUY_BUTTON,x,buttonY,buttonW,buttonH,"START BUY",clrWhite,C'24,78,55',C'24,78,55',NQScaleFont(6));
   NQCreateButton(MG_SELL_BUTTON,x+buttonW+gap,buttonY,buttonW,buttonH,"START SELL",clrWhite,C'99,33,43',C'99,33,43',NQScaleFont(6));
   NQCreateButton(MG_CLOSE_BUTTON,x+2*(buttonW+gap),buttonY,w-2*(buttonW+gap),buttonH,"CLOSE GRID",clrWhite,C'49,49,55',C'49,49,55',NQScaleFont(5));
   int editW=NQScaleX(60),editH=MathMax(18,NQScaleY(20)),stepButtonW=NQScaleX(15),stepGap=NQScaleX(3);
   int controlsW=editW+2*stepButtonW+2*stepGap,controlsY=y+NQScaleY(59);
   int leftControlsX=x+NQScaleX(12),rightControlsX=x+w-NQScaleX(12)-controlsW;
   NQCreateLabel("MG_STARTLOT_LABEL",x+NQScaleX(12),y+NQScaleY(47),"START LOT",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("MG_INCREMENT_LABEL",x+w-NQScaleX(12),y+NQScaleY(47),"LOT INCREASE / LEVEL",NQScaleFont(5),NQ_MUTED,false);
   if(ObjectCreate(0,"MG_STARTLOT_EDIT",OBJ_EDIT,0,0,0))
   {
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_XDISTANCE,leftControlsX+stepButtonW+stepGap);
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_YDISTANCE,controlsY);
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_XSIZE,editW);
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_YSIZE,editH);
      ObjectSetString(0,"MG_STARTLOT_EDIT",OBJPROP_TEXT,DoubleToString(MG_CurrentInitialLot,MG_VolumeDigits()));
      ObjectSetString(0,"MG_STARTLOT_EDIT",OBJPROP_FONT,"Tahoma");
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_FONTSIZE,NQScaleFont(7));
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_COLOR,clrBlack);
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_BGCOLOR,clrWhite);
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_BORDER_COLOR,clrSilver);
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_ALIGN,ALIGN_CENTER);
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_READONLY,true);
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_BACK,false);
      ObjectSetInteger(0,"MG_STARTLOT_EDIT",OBJPROP_ZORDER,1002);
      NQCreateButton(MG_STARTLOT_MINUS_BUTTON,leftControlsX,controlsY,stepButtonW,editH,"-",clrWhite,C'62,55,78',C'62,55,78',NQScaleFont(7));
      NQCreateButton(MG_STARTLOT_PLUS_BUTTON,leftControlsX+stepButtonW+stepGap+editW+stepGap,controlsY,stepButtonW,editH,"+",clrWhite,C'62,55,78',C'62,55,78',NQScaleFont(7));
   }
   if(ObjectCreate(0,"MG_INCREMENT_EDIT",OBJ_EDIT,0,0,0))
   {
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_XDISTANCE,rightControlsX+stepButtonW+stepGap);
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_YDISTANCE,controlsY);
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_XSIZE,editW);
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_YSIZE,editH);
      ObjectSetString(0,"MG_INCREMENT_EDIT",OBJPROP_TEXT,MG_IncrementText);
      ObjectSetString(0,"MG_INCREMENT_EDIT",OBJPROP_FONT,"Tahoma");
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_FONTSIZE,NQScaleFont(7));
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_COLOR,clrBlack);
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_BGCOLOR,clrWhite);
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_BORDER_COLOR,clrSilver);
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_ALIGN,ALIGN_CENTER);
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_READONLY,false);
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_SELECTABLE,true);
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_BACK,false);
      ObjectSetInteger(0,"MG_INCREMENT_EDIT",OBJPROP_ZORDER,1002);
      NQCreateButton(MG_INCREMENT_MINUS_BUTTON,rightControlsX,controlsY,stepButtonW,editH,"-",clrWhite,C'62,55,78',C'62,55,78',NQScaleFont(7));
      NQCreateButton(MG_INCREMENT_PLUS_BUTTON,rightControlsX+stepButtonW+stepGap+editW+stepGap,controlsY,stepButtonW,editH,"+",clrWhite,C'62,55,78',C'62,55,78',NQScaleFont(7));
   }
   ChartRedraw(0);
}

void MG_HandleChartEvent(const int id,const string &sparam)
{
   if(id==CHARTEVENT_OBJECT_ENDEDIT && sparam=="MG_INCREMENT_EDIT")
   {
      string currentText=ObjectGetString(0,"MG_INCREMENT_EDIT",OBJPROP_TEXT);
      if(StringLen(currentText)>0) MG_IncrementText=currentText;
      return;
   }
   if(id!=CHARTEVENT_OBJECT_CLICK) return;
   if(sparam==MG_BUY_BUTTON)
   {
      ObjectSetInteger(0,MG_BUY_BUTTON,OBJPROP_STATE,false);
      MG_OpenLevel(1);
      ChartRedraw(0);
   }
   else if(sparam==MG_SELL_BUTTON)
   {
      ObjectSetInteger(0,MG_SELL_BUTTON,OBJPROP_STATE,false);
      MG_OpenLevel(-1);
      ChartRedraw(0);
   }
   else if(sparam==MG_CLOSE_BUTTON)
   {
      ObjectSetInteger(0,MG_CLOSE_BUTTON,OBJPROP_STATE,false);
      MG_CloseGrid();
      ChartRedraw(0);
   }
   else if(sparam==MG_INCREMENT_MINUS_BUTTON)
   {
      ObjectSetInteger(0,MG_INCREMENT_MINUS_BUTTON,OBJPROP_STATE,false);
      MG_AdjustIncrement(-1);
   }
   else if(sparam==MG_INCREMENT_PLUS_BUTTON)
   {
      ObjectSetInteger(0,MG_INCREMENT_PLUS_BUTTON,OBJPROP_STATE,false);
      MG_AdjustIncrement(1);
   }
   else if(sparam==MG_STARTLOT_MINUS_BUTTON)
   {
      ObjectSetInteger(0,MG_STARTLOT_MINUS_BUTTON,OBJPROP_STATE,false);
      MG_AdjustStartLot(-1);
   }
   else if(sparam==MG_STARTLOT_PLUS_BUTTON)
   {
      ObjectSetInteger(0,MG_STARTLOT_PLUS_BUTTON,OBJPROP_STATE,false);
      MG_AdjustStartLot(1);
   }
}

void MG_Cleanup()
{
   ObjectsDeleteAll(0,"MG_");
}
//+------------------------------------------------------------------+
//| MANUAL GRID MODULE - END                                         |
//+------------------------------------------------------------------+

int OnInit()
  {
// Enable mouse movement events for the CLOSE ALL hover effect.
   ChartSetInteger(0,CHART_EVENT_MOUSE_MOVE,true);
   
   // Keep the EA chart on M1. A successful period change causes chart reinitialization.
   if(_Period != PERIOD_M1)
   {
      ResetLastError();
      if(ChartSetSymbolPeriod(0,_Symbol,PERIOD_M1))
      {
         Print("NQ REX: switching chart to M1.");
         return(INIT_SUCCEEDED);
      }
      Print("NQ REX: failed to switch chart to M1. Error: ",GetLastError());
      return(INIT_FAILED);
   }
//---
//==================================coder robo ===============================
 string broker_name = AccountInfoString(ACCOUNT_SERVER);

    if (StringFind(broker_name,AllowedBroker) < 0)
    {
        Print("This Expert only works on broker servers containing: ", AllowedBroker);
        ExpertRemove();
        return(INIT_FAILED); 
    }

    Print("Expert is activated. Brokerage is allowed : ", broker_name);
    
    
    
 if (CheckExpiration())
   {
      Print("تاریخ انقضای اکسپرت به پایان رسیده است!");
      ExpertRemove(); // اکسپرت را غیرفعال می‌کند
      return INIT_FAILED; // خطا در شروع
   }
   
  //  GetTradeInfo();
    if(user_password != CORRECT_PASSWORD)
       {
          Print("رمز عبور اشتباه است! لطفاً رمز عبور صحیح را وارد کنید.");
          ExpertRemove();
          return INIT_FAILED;
       }
     Print(" password is corect ");
     NQLicenseOK = true;
     NQREXInitializeProtection();
//=================================================================================  
m_trade.SetExpertMagicNumber(MagicNumber);
#ifdef NQREX_MANUAL_GRID_ENABLED
   MG_InitializeStartLot();
#endif
// Use the filling policy reported by the active chart symbol for CTrade operations.
m_trade.SetTypeFillingBySymbol(_Symbol);

Bid_ = Bid();
Ask_ = Ask();
KiaXAMLogSymbolSpecs();







NQPanelAutoScale=NQCalculateAutoScale();
CommentoInit();



if(CustomChart)
{
   ChartSetInteger(0,CHART_COLOR_BACKGROUND,clrBlack);
   ChartSetInteger(0,CHART_COLOR_FOREGROUND,clrWhiteSmoke);
   ChartSetInteger(0,CHART_SHOW_GRID,0);

   // Hollow candles: transparent bodies with colored outlines and wicks.
   ChartSetInteger(0,CHART_COLOR_CHART_UP,C'82,118,185');
   ChartSetInteger(0,CHART_COLOR_CHART_DOWN,C'187,131,245');
   ChartSetInteger(0,CHART_COLOR_CANDLE_BULL,clrBlack);
   ChartSetInteger(0,CHART_COLOR_CANDLE_BEAR,clrBlack);

   ChartSetInteger(0,CHART_SHOW_ASK_LINE,1);
   ChartSetInteger(0,CHART_COLOR_BID,C'187,131,245');
   ChartSetInteger(0,CHART_COLOR_ASK,C'82,118,185');
   ChartSetInteger(0,CHART_MODE,CHART_CANDLES);
   ChartRedraw(0);
}
LottoDaTradare = Lots;

//Orari
coefstart = Hour_trade_Calculator(TradingStartHour,TradingStartMinute);
coefstop = Hour_trade_Calculator(TradingStopHour,TradingStopMinute);


//Take Target
TakeTargetBuy = TakeTarget;
TakeTargetSell = TakeTarget;



// Start the responsive panel watcher only after successful initialization.
   EventSetTimer(2);
//---
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Expert onchart event function                                |
//+------------------------------------------------------------------+




void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   // Track a left-button press target for Manual Grid pressed-border feedback.
   static string pressedManualButton="";
   static bool leftMouseWasDown=false;
#ifdef NQREX_MANUAL_GRID_ENABLED
   MG_HandleChartEvent(id,sparam);
#endif
   if(id == CHARTEVENT_CHART_CHANGE)
   {
      // Keep the existing M1 restriction, then adapt the dashboard to chart changes.
      if(_Period != PERIOD_M1)
      {
         ResetLastError();
         if(!ChartSetSymbolPeriod(0,_Symbol,PERIOD_M1))
            Print("NQ REX: failed to restore M1 timeframe. Error: ",GetLastError());
         return;
      }
      NQRefreshAutoLayout();
      return;
   }

   // Hover feedback plus a distinct pressed border for Manual Grid controls only.
   if(id == CHARTEVENT_MOUSE_MOVE)
   {
      string buttonNames[13]={"NQ_ZoomIn","NQ_ZoomOut","NQ_Minimize","NQ_Play","NQ_Pause","NQ_CloseAll",
                              MG_BUY_BUTTON,MG_SELL_BUTTON,MG_CLOSE_BUTTON,
                              MG_INCREMENT_MINUS_BUTTON,MG_INCREMENT_PLUS_BUTTON,
                              MG_STARTLOT_MINUS_BUTTON,MG_STARTLOT_PLUS_BUTTON};
      color normalColors[13]={C'48,43,62',C'48,43,62',C'48,43,62',C'34,112,78',C'151,105,35',C'142,47,62',
                              C'24,78,55',C'99,33,43',C'49,49,55',C'62,55,78',C'62,55,78',C'62,55,78',C'62,55,78'};
      color hoverColors[13]={C'91,70,135',C'91,70,135',C'91,70,135',C'45,145,100',C'185,130,45',C'180,65,80',
                             C'43,105,78',C'130,56,66',C'78,70,91',C'104,88,133',C'104,88,133',C'104,88,133',C'104,88,133'};
      int mouseX=(int)lparam;
      int mouseY=(int)dparam;
      uint mouseState=(uint)StringToInteger(sparam);
      bool leftMouseDown=((mouseState&1)!=0);
      bool changed=false;

      if(leftMouseDown && !leftMouseWasDown)
      {
         pressedManualButton="";
         for(int i=6;i<13;i++)
         {
            if(ObjectFind(0,buttonNames[i])<0)
               continue;
            int bx=(int)ObjectGetInteger(0,buttonNames[i],OBJPROP_XDISTANCE);
            int by=(int)ObjectGetInteger(0,buttonNames[i],OBJPROP_YDISTANCE);
            int bw=(int)ObjectGetInteger(0,buttonNames[i],OBJPROP_XSIZE);
            int bh=(int)ObjectGetInteger(0,buttonNames[i],OBJPROP_YSIZE);
            if(mouseX>=bx && mouseX<bx+bw && mouseY>=by && mouseY<by+bh)
            {
               pressedManualButton=buttonNames[i];
               break;
            }
         }
      }
      if(!leftMouseDown)
         pressedManualButton="";
      leftMouseWasDown=leftMouseDown;

      for(int i=0;i<13;i++)
      {
         if(ObjectFind(0,buttonNames[i]) < 0)
            continue;

         int buttonX=(int)ObjectGetInteger(0,buttonNames[i],OBJPROP_XDISTANCE);
         int buttonY=(int)ObjectGetInteger(0,buttonNames[i],OBJPROP_YDISTANCE);
         int buttonW=(int)ObjectGetInteger(0,buttonNames[i],OBJPROP_XSIZE);
         int buttonH=(int)ObjectGetInteger(0,buttonNames[i],OBJPROP_YSIZE);
         bool isHovered=(mouseX>=buttonX && mouseX<buttonX+buttonW &&
                         mouseY>=buttonY && mouseY<buttonY+buttonH);

         color buttonColor=isHovered ? hoverColors[i] : normalColors[i];
         bool isManualPressed=(i>=6 && buttonNames[i]==pressedManualButton && isHovered && leftMouseDown);
         color borderColor=isManualPressed ? C'235,225,255' : buttonColor;

         color currentColor=(color)ObjectGetInteger(0,buttonNames[i],OBJPROP_BGCOLOR);
         color currentBorder=(color)ObjectGetInteger(0,buttonNames[i],OBJPROP_BORDER_COLOR);
         if(currentColor!=buttonColor)
         {
            ObjectSetInteger(0,buttonNames[i],OBJPROP_BGCOLOR,buttonColor);
            changed=true;
         }
         if(currentBorder!=borderColor)
         {
            ObjectSetInteger(0,buttonNames[i],OBJPROP_BORDER_COLOR,borderColor);
            changed=true;
         }
      }

      if(changed)
         ChartRedraw(0);
      return;
   }

   if(id == CHARTEVENT_OBJECT_CLICK && sparam == "NQ_ZoomIn")
   {
      ObjectSetInteger(0,"NQ_ZoomIn",OBJPROP_STATE,false);
      NQPanelZoom=MathMin(1.50,NQPanelZoom+0.05);
      NQPanelAutoScale=NQCalculateAutoScale();
      NQPanelForceRefresh=true;
      NQCreatePanel();
      NQUpdatePanel();
      ChartRedraw(0);
      return;
   }
   if(id == CHARTEVENT_OBJECT_CLICK && sparam == "NQ_ZoomOut")
   {
      ObjectSetInteger(0,"NQ_ZoomOut",OBJPROP_STATE,false);
      NQPanelZoom=MathMax(0.35,NQPanelZoom-0.05);
      NQPanelAutoScale=NQCalculateAutoScale();
      NQPanelForceRefresh=true;
      NQCreatePanel();
      NQUpdatePanel();
      ChartRedraw(0);
      return;
   }
   if(id == CHARTEVENT_OBJECT_CLICK && sparam == "NQ_Minimize")
   {
      ObjectSetInteger(0,"NQ_Minimize",OBJPROP_STATE,false);
      NQPanelMinimized=!NQPanelMinimized;
      NQPanelForceRefresh=true;
      ObjectsDeleteAll(0,"NQ_");
      NQCreatePanel();
      NQUpdatePanel();
      ChartRedraw(0);
      return;
   }

   if(id == CHARTEVENT_OBJECT_CLICK && sparam == "NQ_Play")
   {
      ObjectSetInteger(0,"NQ_Play",OBJPROP_STATE,false);
      NQREXManualPlay();
      NQREXUpdateControlHeader();
      ChartRedraw(0);
      return;
   }
   if(id == CHARTEVENT_OBJECT_CLICK && sparam == "NQ_Pause")
   {
      ObjectSetInteger(0,"NQ_Pause",OBJPROP_STATE,false);
      NQREXManualPause();
      NQREXUpdateControlHeader();
      ChartRedraw(0);
      return;
   }
   if(id == CHARTEVENT_OBJECT_CLICK && sparam == "NQ_CloseAll")
   {
      ObjectSetInteger(0,"NQ_CloseAll",OBJPROP_STATE,false);
      ChartRedraw(0);
      NQCloseAllAccountBulk();
      return;
   }
}


















// Re-check DPI and chart dimensions even when no new market tick arrives.
void OnTimer()
{
#ifdef NQREX_MANUAL_GRID_ENABLED
   MG_InternalProfit=MG_TotalProfit();
#endif
   NQRefreshAutoLayout();
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
#ifdef NQREX_MANUAL_GRID_ENABLED
MG_Cleanup();
#endif
EventKillTimer();
ObjectsDeleteAll(0,-1,OBJ_BUTTON);
ObjectsDeleteAll(0,-1,OBJ_LABEL);
ObjectsDeleteAll(0,-1,OBJ_EDIT);
ObjectsDeleteAll(0,-1,OBJ_RECTANGLE_LABEL);







  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
double NQREXSelectedTargetPoints()
{
   switch(NQREX_TakeProfitMode)
   {
      case Micro:    return 500.0;
      case Standard: return 750.0;
      case Pro:      return 1000.0;
   }
   return 1000.0;
}

string NQREXSelectedTargetName()
{
   switch(NQREX_TakeProfitMode)
   {
      case Micro:    return "MICRO";
      case Standard: return "STD";
      case Pro:      return "PRO";
   }
   return "PRO";
}

void OnTick()
  {
#ifdef NQREX_MANUAL_GRID_ENABLED
   MG_UpdateTakeProfit();
#endif
//---
   Kia64UpdateSessionObserver();
   KiaXAMUpdateCycleObserver();


if ( !AllowNetting &&  IsTesting() && AccountInfoInteger(ACCOUNT_MARGIN_MODE) == ACCOUNT_MARGIN_MODE_RETAIL_NETTING && (StringFind(_Symbol,"XAUUSD") > -1 || StringFind(_Symbol,"EURUSD") > -1) &&  StringFind(AccountInfoString(ACCOUNT_SERVER),"eta") > -1 )
{
Comment("Your account is netting, if you want to continue anyway Enable the 'Allow Netting' setting");
return ;
}


Bid_ = Bid();
Ask_ = Ask();
NQREXUpdateDailyProtection();


if (MoneyManagement)
LottoDaTradare = MoneySize();
else
LottoDaTradare=Lots;

Commento();

if ( FreezesAllFriday && Hour() > FreezesHour && DayOfWeek() == 5 )
{
return;
}




int ordinibuy = (int) OrdiniAperti(MagicNumber,OP_BUY);
int ordinisell = (int) OrdiniAperti(MagicNumber,OP_SELL);

      if ( DifferentTakeTargetForFirstOrder )
      {
            if ( ordinibuy <= 1 )
            {
            TakeTargetBuy = TakeTargetFirstOrder;
            }
            else
            if ( ordinibuy > 1 )
            {
            TakeTargetBuy = TakeTarget;
            }
            
            if ( ordinisell <= 1 )
            {
            TakeTargetSell = TakeTargetFirstOrder;
            }
            else
            if ( ordinisell > 1 )
            {
            TakeTargetSell = TakeTarget;
            }
      }


bool ordiniapertibuy = ordinibuy < 1;
bool ordiniapertisell = ordinisell < 1;
if ( ordiniapertibuy )
{
HLineMove(0,"TargetLineBuy",EMPTY_VALUE);
HLineMove(0,"StopLineBuy",EMPTY_VALUE);
}
if ( ordiniapertisell )
{
HLineMove(0,"TargetLineSell",EMPTY_VALUE);
HLineMove(0,"StopLineSell",EMPTY_VALUE);
}
if (!OnlyEndOfBar || (EndBar < iTime(_Symbol,OrderTimeframe,0)) )
{

      if ( TakeTargetOnAtr )
      {
      TakeTargetBuy = NormalizeDouble(TakeTargetAtrMultiplier*iatr(_Symbol,TakeTargetAtrTimeframe,TakeTargetAtrPeriod,1),_Digits);
      TakeTargetSell = NormalizeDouble(TakeTargetAtrMultiplier*iatr(_Symbol,TakeTargetAtrTimeframe,TakeTargetAtrPeriod,1),_Digits);
      }

      // TP modes define a fixed price distance in platform points.
      // Cash profit therefore scales naturally with the total volume on each side.
      TakeTargetBuy=(int)NQREXSelectedTargetPoints();
      TakeTargetSell=(int)NQREXSelectedTargetPoints();

      double prezzomediobuy = 0;
      double prezzomediosell = 0;
      if ( CloseMode == AveragePoint )
      PrezzoMedio(prezzomediobuy,prezzomediosell);
      else if ( CloseMode == AveragePointWeighted )
      PrezzoMedioPonderato(prezzomediobuy,prezzomediosell);
      else if ( CloseMode == FixPoint )
      PuntiFissiMonetari();
      else if ( CloseMode == Breakeven )
      {
      breakeven(ordinibuy,ordinisell);
      if ( ordinibuy == 1 || ordinisell == 1 )
         {
         PrezzoMedioPonderato(prezzomediobuy,prezzomediosell);
         }
      }
      /*else if ( CloseMode == LastDD )
      UltimoDrawdown();*/

      
      if ( prezzomediobuy > 0)
      {
      
         if ( Bid_ >= prezzomediobuy+(TakeTargetBuy*_Point) )
         {
          KiaXAMLogCloseDiagnostic("POINT_TAKE_PROFIT","BUY",prezzomediobuy,prezzomediobuy+(TakeTargetBuy*_Point));
          EliminaOrdiniFifo(MagicNumber,OP_BUY);
          }
      
         if ( StopTargetMode == Default &&  prezzomediobuy-(StopTarget*_Point) > Bid_  )
         EliminaOrdiniFifo(MagicNumber,OP_BUY);
         
        
         if (  StopTargetMode == FirstOrder && PrezzoPrimoOrdineBuy()-(StopTarget*_Point) > Bid_ )
         EliminaOrdiniFifo(MagicNumber,OP_BUY);
      
HLineMove(0,"TargetLineBuy",prezzomediobuy+(TakeTargetBuy*_Point));
if ( StopTargetMode == Default )
HLineMove(0,"StopLineBuy",prezzomediobuy-(StopTarget*_Point));
if ( StopTargetMode == FirstOrder )
HLineMove(0,"StopLineBuy",PrezzoPrimoOrdineBuy()-(StopTarget*_Point));

      }
      if ( prezzomediosell > 0)
      {
      
         if ( Ask_ <= prezzomediosell-(TakeTargetSell*_Point) )
         {
          KiaXAMLogCloseDiagnostic("POINT_TAKE_PROFIT","SELL",prezzomediosell,prezzomediosell-(TakeTargetSell*_Point));
          EliminaOrdiniFifo(MagicNumber,OP_SELL);
          }
      
         if ( StopTargetMode == Default && prezzomediosell+(StopTarget*_Point) < Ask_  )
         EliminaOrdiniFifo(MagicNumber,OP_SELL);
         
        
         if ( StopTargetMode == FirstOrder && PrezzoPrimoOrdineSell()+(StopTarget*_Point) < Ask_  )
         EliminaOrdiniFifo(MagicNumber,OP_SELL);
         
HLineMove(0,"TargetLineSell",prezzomediosell-(TakeTargetSell*_Point));
if ( StopTargetMode == Default )
HLineMove(0,"StopLineSell",prezzomediosell+(StopTarget*_Point));
if ( StopTargetMode == FirstOrder )
HLineMove(0,"StopLineSell",PrezzoPrimoOrdineSell()+(StopTarget*_Point));
      }
      if (MonetaryStopLoss)
      {
               double profit = CalcolaProfitto(MagicNumber);
               //CHIUSURA ORDINI PIRAMIDALI IN PERDITA
               if (LottoDaTradare<0.01)
               LottoDaTradare = 0.01;
               if (profit < ( (EveryMicrolot)? (MaximumMonetaryLoss*(LottoDaTradare*100)) :  MaximumMonetaryLoss)*-1 )
               {
               KiaXAMLogCloseDiagnostic("MONETARY_STOP_LOSS","ALL",0.0,0.0);
                EliminaOrdiniFifo(MagicNumber);
               if (StopTradingWhenHit)
               {
                  NQREXSetRunState(NQREX_MONEY_LOCK);
                  Print("NQ REX: monetary loss limit reached. EA locked; press PLAY to reactivate.");
               }               
               }
                  
               
      }



EndBar = TimeCurrent();
}




if (CloseInPercentageLoss )
{
double profit = CalcolaProfitto(MagicNumber);

   if (  LossPercentage < ((-1*profit)/AccountBalance())*100 )
   {
      KiaXAMLogCloseDiagnostic("PERCENTAGE_LOSS_PROTECTION","ALL",0.0,0.0);
       EliminaOrdiniFifo(MagicNumber);
      if ( StopTradingAfterPercentageLoss )
      {
         NQREXSetRunState(NQREX_PERCENT_LOCK);
         Print("NQ REX: percentage loss limit reached. EA locked; press PLAY to reactivate.");
      }
   }
}





//APERTURA ORDINI PIRAMIDALI
if (ordinibuy < MaxBuyOrders && OrdineInPerdita(OP_BUY,ordinibuy))
OrdinoUn(OP_BUY);
if (ordinisell < MaxSellOrders && OrdineInPerdita(OP_SELL,ordinisell))
OrdinoUn(OP_SELL);



if ( EnableClosingOnBollingerBands && !(ordiniapertibuy && ordiniapertisell) )
CloseOnIndicatorSignal();


int Oggi = DayOfWeek();
if (ForcedCloseFriday && Oggi == 5 && Hour()/*-(utc-2)*/>ForcedCloseFridayHour )
{
EliminaOrdiniFifo(MagicNumber);
return;
} 

if (CloseFriday && Oggi == 5 && Hour()/*-(utc-2)*/>CloseFridayHour )
{
if (CalcolaProfitto(MagicNumber) > 0 )
EliminaOrdiniFifo(MagicNumber);
return;
} 



bool KiaXAMSpreadOK = (MaxSpread*_Point >= Ask_-Bid_) && KiaXAMSpreadAllowed();
if (MaxSpread*_Point < Ask_-Bid_)
   Kia64TradeDiagnostic("Entry blocked by legacy points spread limit; current_points="+DoubleToString((Ask_-Bid_)/_Point,1)+"; maximum_points="+DoubleToString(MaxSpread,1));


if ( EnableAverageTrailingStop )
AverageTrailingStopFunction();



bool OrarioAbilitato = true;
if (EnableOrari)
OrarioAbilitato = Hour_trade_allowed(coefstart,coefstop);
if (CloseOutHour && EnableOrari && !OrarioAbilitato)
{
EliminaOrdiniFifo(MagicNumber);
}
if ( !OrarioAbilitato )
{
   Kia64TradeDiagnostic("Entry blocked: trading-hours filter.");
   return;
}



bool AtrAbilitato = true;
if ( EnableAtr )
{
double Atr = iatr(_Symbol,AtrTimeframe,AtrPeriod,1);
AtrAbilitato = Atr > AtrMinPoint*_Point && Atr < AtrMaxPoint*_Point;
}
if (!AtrAbilitato)
{
   Kia64TradeDiagnostic("Entry blocked: ATR filter.");
   return;
}




bool ExtraIndicatorsBuy = extraindicatorsbuy();
bool ExtraIndicatorsSell = extraindicatorssell();




if (GridManagement == AllLotsSum)
LottoDaTradare = NormalizeDouble( LottoDaTradare+ (LottoDaTradare *OrdiniAperti(MagicNumber)*CoefficientGridManagement),2);//GestioneOrdini( LottoDaTradare, OP_BUY);



bool Kia64BuyEntryAllowed = KiaXAMSpreadOK && ordiniapertibuy && ExtraIndicatorsBuy && !OrdiniApertiSuBarra(MagicNumber,AlternationOpeningBars) && !ordiniapertichiusisubarra(MagicNumber,AlternationOpeningBars) && !ordinichiusisubarra(MagicNumber,AlternationOpeningBars,"OP BUY") && OrdiniApertiGlobale() && FifoModality(OP_BUY,ordinibuy,ordinisell) && DayCheck(Oggi) && AllowBuy;
if(Kia64BuyEntryAllowed) Ordine(OP_BUY,LottoDaTradare,Ask_,0,0,MagicNumber,0);
else Kia64TradeDiagnostic("BUY not sent: one or more original entry conditions are false; open_buy="+string(ordiniapertibuy)+"; indicators="+string(ExtraIndicatorsBuy)+"; allowed="+string(AllowBuy));

bool Kia64SellEntryAllowed = KiaXAMSpreadOK && ordiniapertisell && ExtraIndicatorsSell && !OrdiniApertiSuBarra(MagicNumber,AlternationOpeningBars) && !ordiniapertichiusisubarra(MagicNumber,AlternationOpeningBars) && !ordinichiusisubarra(MagicNumber,AlternationOpeningBars, "OP SELL") && OrdiniApertiGlobale() && FifoModality(OP_SELL,ordinibuy,ordinisell) && DayCheck(Oggi) && AllowSell;
if(Kia64SellEntryAllowed) Ordine(OP_SELL,LottoDaTradare,Bid_,0,0,MagicNumber,0);
else Kia64TradeDiagnostic("SELL not sent: one or more original entry conditions are false; open_sell="+string(ordiniapertisell)+"; indicators="+string(ExtraIndicatorsSell)+"; allowed="+string(AllowSell));


//Resetto Lotto
LottoDaTradare=Lots;

//Fine on tick
  }




double OrdiniAperti(int Magic)
{

int NumeroOrdini = 0;

   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
if (OrderMagicNumber() == Magic && OrderSymbol() == Symbol())
NumeroOrdini++;
}
}
return NumeroOrdini;
}



bool OrdiniApertiGlobale()
{

if ( AllowOrdersFromOthersPairsAtSameTime )
return true;

   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
         if ( OrderSymbol() == _Symbol && OrderMagicNumber() == MagicNumber )
         continue;
         if (OrderMagicNumber() < MagicNumber+10 && OrderMagicNumber() > MagicNumber-10 )
         return false;
      }
   }
return true;
}





bool ordiniapertichiusisubarra (int Magic,int AlternanzaBarre = 0)
{

if(!OneTradeBar)
return false;

if ( !HistorySelect(0,TimeCurrent()) )
return true;
int total = HistoryDealsTotal();
for ( int i = total-1 ; i >= total-100 ; i--)
{
if(HistoryDealGetTicket(i)<=0)
continue; //interrompo l'esecuzione del ciclo e lo continuo col valore del contatore successivo
ulong id = HistoryDealGetTicket(i);
if (HistoryDealGetString(id,DEAL_SYMBOL) == Symbol () && HistoryDealGetInteger(id,DEAL_MAGIC) == Magic && HistoryDealGetInteger(id,DEAL_TIME) >= iTime(Symbol(),OrderTimeframe,AlternanzaBarre) && HistoryDealGetInteger(id,DEAL_ENTRY) == 0 )
{
return true;
break;   //esco dal ciclo for
}
else if ( HistoryDealGetInteger(id,DEAL_TIME) < iTime(Symbol(),OrderTimeframe,AlternanzaBarre))
{
return false;
}
}
return (false);
}



double OrdiniApertiSuBarra(int Magic, int AlternanzaBarre = 0)
{

if (!OneTradeBar)
return false; 

   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
if (OrderMagicNumber() == Magic && OrderSymbol() == Symbol() && OrderOpenTime () >= iTime(Symbol(),OrderTimeframe,AlternanzaBarre))
return true;
}
}
return false;
}




bool ordinichiusisubarra(int Magic, int AlternanzaBarre = 0,string IngressoType = "") //ordinichiusisubarra
{

if(!DoNotOpenOrdersIfThereIsClosedOrderOnBar)
return false;

if ( !HistorySelect(0,TimeCurrent()) )
return true;
int total = HistoryDealsTotal();
for ( int i = total-1 ; i >= total-100 ; i--)
{
if(HistoryDealGetTicket(i)<=0)
continue; //interrompo l'esecuzione del ciclo e lo continuo col valore del contatore successivo
ulong id = HistoryDealGetTicket(i);

if (HistoryDealGetString(id,DEAL_SYMBOL) == Symbol () && HistoryDealGetInteger(id,DEAL_MAGIC) == Magic && HistoryDealGetInteger(id,DEAL_TIME) >= iTime(Symbol(),OrderTimeframe,AlternanzaBarre) && HistoryDealGetInteger(id,DEAL_ENTRY) == 1 )
{
return true;
break;   //esco dal ciclo for
}
else if (HistoryDealGetInteger(id,DEAL_TIME)  < iTime(Symbol(),OrderTimeframe,AlternanzaBarre))
{
return false;
}
}
return (false);
}






bool ordiniapertichiusisubarragrid (int Magic, int cmd)
{

if(!OneTradeBarGrid)
return false;

if ( !HistorySelect(0,TimeCurrent()) )
return true;
int total = HistoryDealsTotal();
for ( int i = total-1 ; i >= total-100 ; i--)
{
if(HistoryDealGetTicket(i)<=0)
continue; //interrompo l'esecuzione del ciclo e lo continuo col valore del contatore successivo
ulong id = HistoryDealGetTicket(i);
if (HistoryDealGetString(id,DEAL_SYMBOL) == Symbol () && HistoryDealGetInteger(id,DEAL_MAGIC) == Magic && HistoryDealGetInteger(id,DEAL_TYPE) == cmd && HistoryDealGetInteger(id,DEAL_TIME)  >= iTime(Symbol(),NewOpenPeriod,0)&& HistoryDealGetInteger(id,DEAL_ENTRY) == 0 )
{
return true;
break;   //esco dal ciclo for
}
else if (HistoryDealGetInteger(id,DEAL_TIME) < iTime(Symbol(),NewOpenPeriod,0))
{
return false;
}
}
return (false);
}


double OrdiniApertiSuBarraGrid(int Magic, int cmd)
{

if (!OneTradeBarGrid)
return false; 

   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
if (OrderMagicNumber() == Magic && OrderSymbol() == Symbol() && OrderType() == cmd && OrderOpenTime () >= iTime(Symbol(),NewOpenPeriod,0))
return true;
}
}
return false;
}



//////////////////////////////////////////////SEZIONE CHIUSURA ORDINI///////////////////////////////////////

void EliminaOrdini(int Magic,int cmd)
{

   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
if(OrderMagicNumber()== Magic && OrderSymbol() == Symbol())
{
if (MathAbs(OrderType()-cmd)<0.1)
Elimina(OrderType());
}
}
}
}




void EliminaOrdini(int Magic)
{



   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
if (OrderMagicNumber() == Magic && OrderSymbol() == Symbol())
Elimina(OrderType());
}
}
}






void Elimina(int cmd)
{

if ( cmd < 1.5)
{
if (!OrderClose(OrderTicket(),OrderLots(),0,Black))
{
for(int i=0;i<5;i++)
  {
   Sleep(5000);
   if (OrderClose(OrderTicket(),OrderLots(),0,Black))
   return;
  }

}
}
}










void EliminaOrdiniFifo(int Magic,int cmd)
{
   KiaXAMLogCloseDiagnostic("GENERIC_CLOSE_FUNCTION","SIDE_"+IntegerToString(cmd),0.0,0.0);
int Ticket[];
ArrayResize(Ticket,PositionsTotal());

   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
         if(OrderMagicNumber()== Magic && OrderSymbol() == Symbol())
         {
            if (MathAbs(OrderType()-cmd)<0.1)
            Ticket[i] = OrderTicket();
         }
      }
   }



   for(int i = 0; i < ArraySize(Ticket); i++)
   {
            if(PositionGetTicket(Ticket[i]))
            EliminaFifo(Ticket[i],OrderLots(),0,clrBlack,OrderType());
   }


//Elimina(OrderType());
EliminaOrdini(Magic,cmd);
}



void EliminaOrdiniFifo(int Magic)
{
   KiaXAMLogCloseDiagnostic("GENERIC_CLOSE_FUNCTION","ALL",0.0,0.0);
int Ticket[];
ArrayResize(Ticket,PositionsTotal());

   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
         if(OrderMagicNumber()== Magic && OrderSymbol() == Symbol())
         {
            Ticket[i] = OrderTicket();
         }
      }
   }



   for(int i = 0; i < ArraySize(Ticket); i++)
   {
            if(PositionGetTicket(Ticket[i]))
            EliminaFifo(Ticket[i],OrderLots(),0,clrBlack,OrderType());
   }


//Elimina(OrderType());

EliminaOrdini(Magic);
}





void EliminaFifo(int Ticket,double Orderlots,int slippage,color colore,int cmd)
{

if ( cmd < 1.5)
{
if (!OrderClose(Ticket,Orderlots,slippage,colore))
{
for(int i=0;i<5;i++)
  {
   Sleep(5000);
   if (OrderClose(Ticket,Orderlots,slippage,colore))
   return;
  }
}
}
}




bool OrderClose(ulong ticketordine, double lottidachiudere, int slippage,color colore)
{





return m_trade.PositionClose(ticketordine);


MqlTradeRequest Trade;
    ZeroMemory(Trade);
MqlTradeResult Risultati;
    ZeroMemory(Risultati);


   if((ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY)
     {
      //--- prepare request for close BUY position
      Trade.type =ORDER_TYPE_SELL;
      Trade.price=SymbolInfoDouble(_Symbol,SYMBOL_BID);
     }
   else
     {
      //--- prepare request for close SELL position
      Trade.type =ORDER_TYPE_BUY;
      Trade.price=SymbolInfoDouble(_Symbol,SYMBOL_ASK);
     }
//--- setting request
   Trade.action   =TRADE_ACTION_DEAL;
   Trade.position =ticketordine;
   Trade.symbol   =_Symbol;
   Trade.volume   =PositionGetDouble(POSITION_VOLUME);
   Trade.magic    =MagicNumber;
   Trade.deviation=10;
          Trade.type_filling = ORDER_FILLING_IOC;
//--- close position
bool invio= OrderSend(Trade,Risultati);



if (Risultati.retcode == 10030 )
{
Sleep(1000);
   Trade.type_filling = ORDER_FILLING_RETURN;
   ZeroMemory(Risultati);

   bool ritentoprimo = OrderSend(Trade,Risultati);

      if (Risultati.retcode == 10030 )
      {
      Sleep(1000);
      Trade.type_filling = ORDER_FILLING_FOK;
      ZeroMemory(Risultati);      
      bool ritentosecondo = OrderSend(Trade,Risultati); 
      }
}




/*



Gestore.PositionClose(ticketordine);
*/
if (Risultati.deal > 1)
return true;
else
return false;

}







//////////////////////////////////////////////FINE SEZIONE CHIUSURA ORDINI///////////////////////////////////////











void PrezzoMedio(double &PrezzoMedioBuy,double &PrezzoMedioSell)
{
double Prezzobuy = 0;
int contatorebuy = 0;
double Prezzosell = 0;
int contatoresell = 0;
   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
if (OrderMagicNumber() == MagicNumber && OrderSymbol() == _Symbol )
   {
   int tipo = OrderType();
      if ( tipo == OP_BUY)
      {
      Prezzobuy += OrderOpenPrice();
      contatorebuy++;
      }
      else if ( tipo == OP_SELL)
      {
      Prezzosell += OrderOpenPrice();
      contatoresell++;
      }
      
   }
}
}
if ( contatorebuy > 0)
PrezzoMedioBuy = Prezzobuy/contatorebuy;
if ( contatoresell > 0)
PrezzoMedioSell = Prezzosell/contatoresell;
}




void PrezzoMedioPonderato(double &PrezzoMedioBuy,double &PrezzoMedioSell)
{
double Prezzobuy = 0;
double LottoBuy = 0;
double Prezzosell = 0;
double LottoSell = 0;

double SwapBuy = SymbolInfoDouble(_Symbol,SYMBOL_SWAP_LONG);
double SwapSell =  SymbolInfoDouble(_Symbol,SYMBOL_SWAP_SHORT);

   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
if (OrderMagicNumber() == MagicNumber && OrderSymbol() == _Symbol )
   {
   int tipo = OrderType();
   double orderlots = OrderLots();
      if ( tipo == OP_BUY)
      {
      Prezzobuy += PuntoDiIngressoBuy(SwapBuy)*orderlots;
      LottoBuy += orderlots;
      }
      else if ( tipo == OP_SELL)
      {
      Prezzosell += PuntoDiIngressoSell(SwapSell)*orderlots;
      LottoSell += orderlots;
      }
      
   }
}
}
if ( LottoBuy > 0)
PrezzoMedioBuy = Prezzobuy/LottoBuy;
if ( LottoSell > 0)
PrezzoMedioSell = Prezzosell/LottoSell;
}

double PuntoDiIngressoBuy(double SwapBuy)
{

if ( SymbolInfoInteger(_Symbol,SYMBOL_SWAP_MODE)  >= 3 )
return OrderOpenPrice();


int orarioapertura = (int)OrderOpenTime();
int orarioattuale = (int) TimeCurrent();
double differenza = orarioattuale-orarioapertura;
double giorni = 0;

if (differenza > 0)
{
differenza = (differenza/5)*7;
giorni = differenza/86400;
}
else
giorni = 0;

double swappoint = giorni * SwapBuy;

return OrderOpenPrice()-swappoint*_Point;
}

double PuntoDiIngressoSell(double SwapSell)
{


if ( SymbolInfoInteger(_Symbol,SYMBOL_SWAP_MODE)  >= 3 )
return OrderOpenPrice();


int orarioapertura = (int)OrderOpenTime();
int orarioattuale = (int)TimeCurrent();
double differenza = orarioattuale-orarioapertura;
double giorni = 0;

if (differenza > 0)
{
differenza = (differenza/5)*7;
giorni = differenza/86400;
}
else
giorni = 0;

double swappoint = giorni * SwapSell;
return OrderOpenPrice()+swappoint*_Point;
}





void breakeven(int ordinibuy, int ordinisell)
{
   double buyPriceVolume=0.0, sellPriceVolume=0.0;
   double buyLots=0.0, sellLots=0.0;

   for(int i=PositionsTotal()-1;i>=0;i--)
   {
      if(PositionGetTicket(i)==0) continue;
      if(OrderMagicNumber()!=MagicNumber || OrderSymbol()!=_Symbol) continue;

      if(OrderType()==OP_BUY)
      {
         buyPriceVolume+=OrderOpenPrice()*OrderLots();
         buyLots+=OrderLots();
      }
      else if(OrderType()==OP_SELL)
      {
         sellPriceVolume+=OrderOpenPrice()*OrderLots();
         sellLots+=OrderLots();
      }
   }

   double targetDistance=NQREXSelectedTargetPoints()*_Point;
   if(ordinibuy>1 && buyLots>0.0 &&
      Bid_>=((buyPriceVolume/buyLots)+targetDistance))
      EliminaOrdiniFifo(MagicNumber,OP_BUY);

   if(ordinisell>1 && sellLots>0.0 &&
      Ask_<=((sellPriceVolume/sellLots)-targetDistance))
      EliminaOrdiniFifo(MagicNumber,OP_SELL);
}







/*
void breakeven(int ordinibuy, int ordinisell)
{
double Commissioni = 0;
double PrezzoMedioBuy = 0;
double PrezzoMedioSell = 0;
double Prezzobuy = 0;
double LottoBuy = 0;
double Prezzosell = 0;
double LottoSell = 0;

for(int i = OrdersTotal()-1; i >= 0; i--)
{
if(OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
{
if (OrderMagicNumber() == MagicNumber && OrderSymbol() == _Symbol )
   {
   int tipo = OrderType();
   double orderlots = OrderLots();

            if ( tipo == OP_BUY)
            {
            Prezzobuy += OrderOpenPrice()*orderlots;
            LottoBuy += orderlots;
            }
            else if ( tipo == OP_SELL)
            {
            Prezzosell += OrderOpenPrice()*orderlots;
            LottoSell += orderlots;
            }
   if (orderlots > 0)
   Commissioni = OrderCommission()/orderlots ;
   }
}
}

double NewTakeTargetBuy = 0;
double NewStopTargetBuy = 0;
double NewTakeTargetSell = 0;
double NewStopTargetSell = 0;


if ( ordinibuy == 1 )
{
      if (   LottoBuy > 0)
      {
      PrezzoMedioBuy = (Prezzobuy/LottoBuy);
      NewTakeTargetBuy = TakeTarget/(LottoBuy*100);
      NewStopTargetBuy = StopTarget/(LottoBuy*100);
      }
}
else
{
      if ( LottoBuy > 0 )
      {
      PrezzoMedioBuy = (Prezzobuy/LottoBuy);
      NewTakeTargetBuy = 0;
      NewStopTargetBuy = StopTarget/(LottoBuy*100);
      Print( PrezzoMedioBuy," = ( ",Prezzobuy," / ",LottoBuy,")");
      }
}

if ( ordinisell == 1 )
{
      if ( LottoSell > 0)
      {
      PrezzoMedioSell = (Prezzosell/LottoSell);
      NewTakeTargetSell = TakeTarget/(LottoSell*100);
      NewStopTargetSell = StopTarget/(LottoSell*100);
      }
}
else
{
      if ( LottoSell > 0)
      {
      PrezzoMedioSell = (Prezzosell/LottoSell);
      NewTakeTargetSell = 0;
      NewStopTargetSell = StopTarget/(LottoSell*100);
      }
}



NewTakeTargetBuy += Commissioni;
NewTakeTargetSell += Commissioni;
NewStopTargetBuy += Commissioni;
NewStopTargetSell += Commissioni;


if ( LottoBuy > 0)
{
Print ( PrezzoMedioBuy," +( ",NewTakeTargetBuy," * ",_Point," ) < ",Bid);
   if ( PrezzoMedioBuy+(NewTakeTargetBuy*_Point) < Bid  )
   {
   EliminaOrdiniFifo(MagicNumber,OP_BUY);
   Print("Sono Entrato In Take Profit");
   }

   if ( PrezzoMedioBuy-(NewStopTargetBuy*_Point) > Bid  )
   EliminaOrdiniFifo(MagicNumber,OP_BUY);


}
if ( LottoSell > 0)
{

   if (  PrezzoMedioSell-(NewTakeTargetSell*_Point) > Ask  )
   EliminaOrdiniFifo(MagicNumber,OP_SELL);

   if ( PrezzoMedioSell+(NewStopTargetSell*_Point) < Ask  )
   EliminaOrdiniFifo(MagicNumber,OP_SELL);

}

}
*/




double OrdiniAperti(int Magic,int cmd)
{
int NumeroOrdini = 0;
   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
if(OrderMagicNumber()== Magic && OrderSymbol() == Symbol())
{
if (MathAbs(OrderType()-cmd)<0.1)
NumeroOrdini++;
}
}
}
return NumeroOrdini;
}



int Ordine(int cmd, double lotti, double prezzo, double stoploss, double takeprofit, int Magic, datetime expiration)
{
int ticket=0;

if(!NQREXCanOpenTrades())
{
   Kia64TradeDiagnostic("New order blocked: EA is paused or protection-locked.");
   return -1;
}
if (!CheckVolumeValue(lotti))
return -1;


if ( !CheckMoneyForTrade(_Symbol,lotti, cmd))
return -1;

if ( !IsNewOrderAllowed())
return -1;


if(cmd == OP_BUY )
ticket = InvioOrdine(Symbol(),cmd,lotti,prezzo,0,0,CustomComment,Magic,expiration,Blue);
else
ticket = InvioOrdine(Symbol(),cmd,lotti,prezzo,0,0,CustomComment,Magic,expiration,Red);


return ticket;
}





//==================================================================
// KIA XAM: live symbol specification and spread checks
// This filter affects NEW entries only. Position management/closing continues.
//==================================================================
#define KIAXAM_SYMBOL_INFO_FILE "KiaXAM_SymbolInfo.csv"
#define KIAXAM_CLOSE_DIAG_FILE "KiaXAM_CloseDiagnostics_v2.csv"
datetime KiaXAMLastSpreadBlockLog = 0;

// Diagnostic only: records close-trigger context without changing trade decisions.
void KiaXAMLogCloseDiagnostic(string reason, string side, double referencePrice, double targetPrice)
{
   MqlTick tick;
   bool hasTick = SymbolInfoTick(_Symbol,tick);
   double bid = hasTick ? tick.bid : SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double ask = hasTick ? tick.ask : SymbolInfoDouble(_Symbol,SYMBOL_ASK);
   double spread = (bid > 0.0 && ask >= bid) ? ask-bid : 0.0;
   double floatingProfit = 0.0, totalLots = 0.0;
   int count = 0;
   for(int i=PositionsTotal()-1; i>=0; --i)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0) continue;
      if(PositionGetInteger(POSITION_MAGIC) != MagicNumber || PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      floatingProfit += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
      totalLots += PositionGetDouble(POSITION_VOLUME);
      count++;
   }
   int h=FileOpen(KIAXAM_CLOSE_DIAG_FILE,FILE_READ|FILE_WRITE|FILE_CSV|FILE_ANSI|FILE_SHARE_READ|FILE_SHARE_WRITE,';');
   if(h==INVALID_HANDLE)
   {
      Kia64TradeDiagnostic("KiaXAM close diagnostic file open failed; error="+IntegerToString(GetLastError()));
      return;
   }
   if(FileSize(h)==0)
      FileWrite(h,"timestamp","symbol","timeframe","reason","side","reference_price","target_price","bid","ask","spread_price","spread_points","target_gap_price","target_gap_points","point","tick_size","position_count","total_lots","floating_profit","account_currency","only_end_of_bar","close_mode","take_target_points","grid_distance_points");
   FileSeek(h,0,SEEK_END);
   FileWrite(h,TimeToString(TimeCurrent(),TIME_DATE|TIME_SECONDS),_Symbol,EnumToString((ENUM_TIMEFRAMES)_Period),reason,side,
      DoubleToString(referencePrice,_Digits),DoubleToString(targetPrice,_Digits),DoubleToString(bid,_Digits),DoubleToString(ask,_Digits),
      DoubleToString(spread,_Digits),DoubleToString((_Point>0.0 ? spread/_Point : 0.0),1),
      DoubleToString(targetPrice-referencePrice,_Digits),DoubleToString((_Point>0.0 ? (targetPrice-referencePrice)/_Point : 0.0),1),
      DoubleToString(_Point,8),DoubleToString(SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE),8),
      IntegerToString(count),DoubleToString(totalLots,2),DoubleToString(floatingProfit,2),
      AccountInfoString(ACCOUNT_CURRENCY),(OnlyEndOfBar ? "true" : "false"),IntegerToString((int)CloseMode),
      IntegerToString(TakeTarget),IntegerToString(GridStepPoints));
   FileFlush(h);
   FileClose(h);
}

bool KiaXAMSpreadAllowed()
{
   if(!KiaXAM_EnableSpreadFilter) return true;
   MqlTick tick;
   if(!SymbolInfoTick(_Symbol,tick) || tick.ask <= 0.0 || tick.bid <= 0.0 || tick.ask < tick.bid)
   {
      datetime now = TimeCurrent();
      if(now - KiaXAMLastSpreadBlockLog >= 300)
      {
         Kia64TradeDiagnostic("KiaXAM entry blocked: live Bid/Ask quote unavailable.");
         KiaXAMLastSpreadBlockLog = now;
      }
      return false;
   }
   double liveSpread = tick.ask - tick.bid;
   if(liveSpread <= KiaXAM_MaxSpreadPrice) return true;
   datetime now = TimeCurrent();
   if(now - KiaXAMLastSpreadBlockLog >= 300)
   {
      Kia64TradeDiagnostic("KiaXAM entry blocked by live spread filter; symbol="+_Symbol+
                           "; spread_price="+DoubleToString(liveSpread,_Digits)+
                           "; max_spread_price="+DoubleToString(KiaXAM_MaxSpreadPrice,_Digits)+
                           "; spread_points="+DoubleToString(liveSpread/_Point,1));
      KiaXAMLastSpreadBlockLog = now;
   }
   return false;
}

void KiaXAMLogSymbolSpecs()
{
   MqlTick tick;
   bool hasTick = SymbolInfoTick(_Symbol,tick);
   double bid = hasTick ? tick.bid : SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double ask = hasTick ? tick.ask : SymbolInfoDouble(_Symbol,SYMBOL_ASK);
   double spreadPrice = (bid > 0.0 && ask >= bid) ? ask-bid : 0.0;
   long digits=0, spreadPoints=0, spreadFloat=0, fillingFlags=0, executionMode=0, tradeMode=0, stopsLevel=0;
   SymbolInfoInteger(_Symbol,SYMBOL_DIGITS,digits);
   SymbolInfoInteger(_Symbol,SYMBOL_SPREAD,spreadPoints);
   SymbolInfoInteger(_Symbol,SYMBOL_SPREAD_FLOAT,spreadFloat);
   SymbolInfoInteger(_Symbol,SYMBOL_FILLING_MODE,fillingFlags);
   SymbolInfoInteger(_Symbol,SYMBOL_TRADE_EXEMODE,executionMode);
   SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE,tradeMode);
   SymbolInfoInteger(_Symbol,SYMBOL_TRADE_STOPS_LEVEL,stopsLevel);
   double point=SymbolInfoDouble(_Symbol,SYMBOL_POINT);
   double tickSize=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   double tickValue=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE);
   double contractSize=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_CONTRACT_SIZE);
   double volumeMin=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double volumeMax=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
   double volumeStep=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   int handle=FileOpen(KIAXAM_SYMBOL_INFO_FILE,FILE_READ|FILE_WRITE|FILE_CSV|FILE_ANSI|FILE_SHARE_READ|FILE_SHARE_WRITE,';');
   if(handle==INVALID_HANDLE)
   {
      Kia64TradeDiagnostic("KiaXAM could not open symbol-spec file; last_error="+IntegerToString(GetLastError()));
      return;
   }
   if(FileSize(handle)==0)
      FileWrite(handle,"timestamp","account_server","account_currency","account_margin_mode","symbol","timeframe",
                "bid","ask","spread_price","spread_points","digits","point","tick_size","tick_value","contract_size",
                "volume_min","volume_max","volume_step","spread_floating","filling_flags","execution_mode",
                "trade_mode","stops_level","max_spread_price","commission_note");
   FileSeek(handle,0,SEEK_END);
   FileWrite(handle,TimeToString(TimeCurrent(),TIME_DATE|TIME_SECONDS),AccountInfoString(ACCOUNT_SERVER),
             AccountInfoString(ACCOUNT_CURRENCY),IntegerToString((int)AccountInfoInteger(ACCOUNT_MARGIN_MODE)),
             _Symbol,EnumToString((ENUM_TIMEFRAMES)_Period),DoubleToString(bid,(int)digits),
             DoubleToString(ask,(int)digits),DoubleToString(spreadPrice,(int)digits),IntegerToString((int)spreadPoints),
             IntegerToString((int)digits),DoubleToString(point,8),DoubleToString(tickSize,8),DoubleToString(tickValue,8),
             DoubleToString(contractSize,4),DoubleToString(volumeMin,4),DoubleToString(volumeMax,4),
             DoubleToString(volumeStep,4),IntegerToString((int)spreadFloat),IntegerToString((int)fillingFlags),
             IntegerToString((int)executionMode),IntegerToString((int)tradeMode),IntegerToString((int)stopsLevel),
             DoubleToString(KiaXAM_MaxSpreadPrice,(int)digits),
             "Not exposed as a universal live symbol property; verify account contract/commission schedule");
   FileFlush(handle);
   FileClose(handle);
}

//==================================================================
// KIA64 TRADE DIAGNOSTICS
// Set to 0 to disable diagnostic messages, or remove this section
// and the Kia64TradeDiagnostic() calls to remove diagnostics entirely.
// This section only reports trade-request details; it does not decide
// entry/exit signals or change money-management rules.
//==================================================================
// File-based diagnostics and performance journal. No diagnostic text is sent to Experts.
#define KIA64_TRADE_DIAGNOSTICS 1
#define KIA64_EVENT_LOG_FILE "Kia64_TradeHistory.csv"
#define KIA64_PERFORMANCE_FILE "Kia64_Performance.csv"

void Kia64AppendCsvRow(string file_name, string row_type, string details)
{
   int handle = FileOpen(file_name, FILE_READ|FILE_WRITE|FILE_CSV|FILE_ANSI|FILE_SHARE_READ|FILE_SHARE_WRITE, ';');
   if(handle == INVALID_HANDLE) return;
   if(FileSize(handle) == 0)
   {
      FileWrite(handle, "timestamp", "event_type", "symbol", "timeframe", "magic", "details");
   }
   FileSeek(handle, 0, SEEK_END);
   FileWrite(handle, TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS), row_type, _Symbol,
             EnumToString((ENUM_TIMEFRAMES)_Period), IntegerToString(MagicNumber), details);
   FileFlush(handle);
   FileClose(handle);
}

// One row per closing deal for this EA/symbol. Includes duration and realized points.
#define KIAXAM_TRADE_PERFORMANCE_FILE "KiaXAM_TradePerformance.csv"
void KiaXAMLogClosedDeal(ulong closingDeal, string symbol, long magic)
{
   if(closingDeal == 0 || !HistoryDealSelect(closingDeal)) return;
   if(symbol != _Symbol || magic != MagicNumber) return;
   long entryType = HistoryDealGetInteger(closingDeal, DEAL_ENTRY);
   if(entryType != DEAL_ENTRY_OUT && entryType != DEAL_ENTRY_OUT_BY && entryType != DEAL_ENTRY_INOUT) return;

   ulong positionId = (ulong)HistoryDealGetInteger(closingDeal, DEAL_POSITION_ID);
   datetime closeTime = (datetime)HistoryDealGetInteger(closingDeal, DEAL_TIME);
   double closePrice = HistoryDealGetDouble(closingDeal, DEAL_PRICE);
   double closeVolume = HistoryDealGetDouble(closingDeal, DEAL_VOLUME);
   double realized = HistoryDealGetDouble(closingDeal, DEAL_PROFIT) +
                     HistoryDealGetDouble(closingDeal, DEAL_SWAP) +
                     HistoryDealGetDouble(closingDeal, DEAL_COMMISSION);
   datetime openTime = 0;
   double entryPriceVolume = 0.0, entryVolume = 0.0;
   string side = "UNKNOWN";

   if(HistorySelectByPosition(positionId))
   {
      int total = HistoryDealsTotal();
      for(int i=0; i<total; i++)
      {
         ulong deal = HistoryDealGetTicket(i);
         if(deal == 0) continue;
         if(HistoryDealGetString(deal, DEAL_SYMBOL) != symbol) continue;
         long e = HistoryDealGetInteger(deal, DEAL_ENTRY);
         if(e != DEAL_ENTRY_IN && e != DEAL_ENTRY_INOUT) continue;
         datetime t = (datetime)HistoryDealGetInteger(deal, DEAL_TIME);
         if(openTime == 0 || t < openTime) openTime = t;
         double v = HistoryDealGetDouble(deal, DEAL_VOLUME);
         entryPriceVolume += HistoryDealGetDouble(deal, DEAL_PRICE) * v;
         entryVolume += v;
         long dealType = HistoryDealGetInteger(deal, DEAL_TYPE);
         if(dealType == DEAL_TYPE_BUY) side = "BUY";
         else if(dealType == DEAL_TYPE_SELL) side = "SELL";
      }
   }

   double entryPrice = (entryVolume > 0.0) ? entryPriceVolume / entryVolume : 0.0;
   double points = 0.0;
   if(_Point > 0.0 && entryPrice > 0.0)
   {
      if(side == "BUY") points = (closePrice-entryPrice)/_Point;
      else if(side == "SELL") points = (entryPrice-closePrice)/_Point;
   }
   long duration = (openTime > 0 && closeTime >= openTime) ? (long)(closeTime-openTime) : -1;
   int h = FileOpen(KIAXAM_TRADE_PERFORMANCE_FILE, FILE_READ|FILE_WRITE|FILE_CSV|FILE_ANSI|FILE_SHARE_READ|FILE_SHARE_WRITE, ';');
   if(h == INVALID_HANDLE)
   {
      Kia64TradeDiagnostic("KiaXAM trade performance file open failed; error="+IntegerToString(GetLastError()));
      return;
   }
   if(FileSize(h) == 0)
      FileWrite(h,"close_time","open_time","symbol","magic","position_id","closing_deal","side","entry_price","exit_price","volume_closed","duration_seconds","duration_minutes","points_gross","realized_net_profit","result");
   FileSeek(h,0,SEEK_END);
   FileWrite(h,TimeToString(closeTime,TIME_DATE|TIME_SECONDS),
      (openTime>0 ? TimeToString(openTime,TIME_DATE|TIME_SECONDS) : ""),symbol,IntegerToString((int)magic),
      IntegerToString((long)positionId),IntegerToString((long)closingDeal),side,
      DoubleToString(entryPrice,_Digits),DoubleToString(closePrice,_Digits),DoubleToString(closeVolume,2),
      IntegerToString((int)duration),DoubleToString((duration>=0 ? (double)duration/60.0 : 0.0),2),
      DoubleToString(points,1),DoubleToString(realized,2),(realized>0.0 ? "PROFIT" : (realized<0.0 ? "LOSS" : "BREAKEVEN")));
   FileFlush(h);
   FileClose(h);
}

void Kia64AppendPerformanceRow(string row_type, ulong deal_ticket, datetime deal_time,
                               double volume, double price, double profit, double swap,
                               double commission, string details)
{
   int handle = FileOpen(KIA64_PERFORMANCE_FILE, FILE_READ|FILE_WRITE|FILE_CSV|FILE_ANSI|FILE_SHARE_READ|FILE_SHARE_WRITE, ';');
   if(handle == INVALID_HANDLE) return;
   if(FileSize(handle) == 0)
      FileWrite(handle, "timestamp", "record_type", "deal_ticket", "symbol", "magic", "volume",
                "price", "profit", "swap", "commission", "net_result", "balance", "equity", "details");
   FileSeek(handle, 0, SEEK_END);
   FileWrite(handle, TimeToString(deal_time, TIME_DATE|TIME_SECONDS), row_type,
             IntegerToString((long)deal_ticket), _Symbol, IntegerToString(MagicNumber),
             DoubleToString(volume, 2), DoubleToString(price, _Digits),
             DoubleToString(profit, 2), DoubleToString(swap, 2), DoubleToString(commission, 2),
             DoubleToString(profit+swap+commission, 2),
             DoubleToString(AccountInfoDouble(ACCOUNT_BALANCE), 2),
             DoubleToString(AccountInfoDouble(ACCOUNT_EQUITY), 2), details);
   FileFlush(handle);
   FileClose(handle);
}

// Suppress repeated identical diagnostic messages for five minutes.
string Kia64LoggedDiagnosticKeys[128];
datetime Kia64LoggedDiagnosticTimes[128];
int Kia64DiagnosticSlot = 0;

void Kia64TradeDiagnostic(string message)
{
   if(KIA64_TRADE_DIAGNOSTICS != 1) return;

   datetime now = TimeCurrent();
   for(int i=0; i<128; i++)
   {
      if(Kia64LoggedDiagnosticKeys[i] == message)
      {
         if(now - Kia64LoggedDiagnosticTimes[i] < 300) return;
         Kia64LoggedDiagnosticTimes[i] = now;
         Kia64AppendCsvRow(KIA64_EVENT_LOG_FILE, "DIAGNOSTIC", message);
         return;
      }
   }

   int slot = Kia64DiagnosticSlot;
   Kia64LoggedDiagnosticKeys[slot] = message;
   Kia64LoggedDiagnosticTimes[slot] = now;
   Kia64DiagnosticSlot = (Kia64DiagnosticSlot + 1) % 128;
   Kia64AppendCsvRow(KIA64_EVENT_LOG_FILE, "DIAGNOSTIC", message);
}

// Independent observer: request failures and actual deal events are written to files only.
void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request, const MqlTradeResult &result)
{
   if(KIA64_TRADE_DIAGNOSTICS != 1) return;

   if(trans.type == TRADE_TRANSACTION_REQUEST)
   {
      bool failed = (result.retcode != TRADE_RETCODE_DONE &&
                     result.retcode != TRADE_RETCODE_PLACED &&
                     result.retcode != TRADE_RETCODE_DONE_PARTIAL);
      if(failed)
         Kia64AppendCsvRow(KIA64_EVENT_LOG_FILE, "ORDER_REJECTED",
                           "symbol="+request.symbol+"; type="+IntegerToString((int)request.type)+
                           "; volume="+DoubleToString(request.volume,2)+
                           "; retcode="+IntegerToString((int)result.retcode)+
                           "; comment="+result.comment+
                           "; order="+IntegerToString((long)result.order)+
                           "; deal="+IntegerToString((long)result.deal));
   }

   if(trans.type == TRADE_TRANSACTION_DEAL_ADD && trans.deal > 0 && HistoryDealSelect(trans.deal))
   {
      string deal_symbol = HistoryDealGetString(trans.deal, DEAL_SYMBOL);
      long deal_magic = HistoryDealGetInteger(trans.deal, DEAL_MAGIC);
      if(deal_magic == MagicNumber)
      {
         datetime deal_time = (datetime)HistoryDealGetInteger(trans.deal, DEAL_TIME);
         double volume = HistoryDealGetDouble(trans.deal, DEAL_VOLUME);
         double price = HistoryDealGetDouble(trans.deal, DEAL_PRICE);
         double profit = HistoryDealGetDouble(trans.deal, DEAL_PROFIT);
         double swap = HistoryDealGetDouble(trans.deal, DEAL_SWAP);
         double commission = HistoryDealGetDouble(trans.deal, DEAL_COMMISSION);
         long entry = HistoryDealGetInteger(trans.deal, DEAL_ENTRY);
         string kind = (entry == DEAL_ENTRY_OUT || entry == DEAL_ENTRY_OUT_BY) ? "CLOSED_DEAL" : "OPEN_OR_IN_DEAL";
         Kia64AppendPerformanceRow(kind, trans.deal, deal_time, volume, price, profit, swap,
                                   commission, "entry="+IntegerToString((int)entry)+"; deal_symbol="+deal_symbol);
         KiaXAMLogClosedDeal(trans.deal, deal_symbol, deal_magic);
      }
   }
}


//==================================================================
// KIA64 SESSION OBSERVER V3
// Reporting only: this block does not make or modify trade decisions.
// Output file is written under the terminal's MQL5/Files directory.
// Session times use broker-server time.
//==================================================================
// Observer-only grid-cycle summary. Does not influence trade decisions.
#define KIAXAM_CYCLE_LOG_FILE "KiaXAM_CycleAnalysis.csv"
bool KiaXAMCycleWasOpen = false;
datetime KiaXAMCycleStartTime = 0;
int KiaXAMCycleMaxPositions = 0;
double KiaXAMCycleMaxLots = 0.0;
double KiaXAMCycleMaxFloatingProfit = 0.0;
double KiaXAMCycleMaxFloatingLoss = 0.0;
int KiaXAMCycleStartTakeTarget = 0;
int KiaXAMCycleStartGridPoints = 0;

void KiaXAMUpdateCycleObserver()
{
   if(KIA64_TRADE_DIAGNOSTICS != 1) return;
   int positions = 0;
   double lots = 0.0, floating = 0.0;
   for(int i=PositionsTotal()-1; i>=0; --i)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0) continue;
      if(PositionGetInteger(POSITION_MAGIC) != MagicNumber ||
         PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      positions++;
      lots += PositionGetDouble(POSITION_VOLUME);
      floating += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
   }

   datetime now = TimeCurrent();
   if(positions > 0)
   {
      if(!KiaXAMCycleWasOpen)
      {
         KiaXAMCycleWasOpen = true;
         KiaXAMCycleStartTime = now;
         KiaXAMCycleMaxPositions = positions;
         KiaXAMCycleMaxLots = lots;
         KiaXAMCycleMaxFloatingProfit = floating;
         KiaXAMCycleMaxFloatingLoss = floating;
         KiaXAMCycleStartTakeTarget = TakeTarget;
         KiaXAMCycleStartGridPoints = GridStepPoints;
         Kia64AppendCsvRow(KIAXAM_CYCLE_LOG_FILE, "CYCLE_STARTED",
            "start_time="+TimeToString(now,TIME_DATE|TIME_SECONDS)+
            "; target_points="+IntegerToString(TakeTarget)+
            "; grid_distance_points="+IntegerToString(GridStepPoints)+
            "; positions="+IntegerToString(positions)+
            "; lots="+DoubleToString(lots,2)+
            "; floating_pl="+DoubleToString(floating,2)+
            "; note=cycle start observed by EA; may be partial if attached after entries");
      }
      if(positions > KiaXAMCycleMaxPositions) KiaXAMCycleMaxPositions = positions;
      if(lots > KiaXAMCycleMaxLots) KiaXAMCycleMaxLots = lots;
      if(floating > KiaXAMCycleMaxFloatingProfit) KiaXAMCycleMaxFloatingProfit = floating;
      if(floating < KiaXAMCycleMaxFloatingLoss) KiaXAMCycleMaxFloatingLoss = floating;
   }
   else if(KiaXAMCycleWasOpen)
   {
      long durationSeconds = (KiaXAMCycleStartTime > 0 && now >= KiaXAMCycleStartTime)
                             ? (long)(now-KiaXAMCycleStartTime) : 0;
      Kia64AppendCsvRow(KIAXAM_CYCLE_LOG_FILE, "CYCLE_ENDED",
         "start_time="+TimeToString(KiaXAMCycleStartTime,TIME_DATE|TIME_SECONDS)+
         "; end_time="+TimeToString(now,TIME_DATE|TIME_SECONDS)+
         "; duration_seconds="+IntegerToString(durationSeconds)+
         "; max_positions="+IntegerToString(KiaXAMCycleMaxPositions)+
         "; max_lots="+DoubleToString(KiaXAMCycleMaxLots,2)+
         "; max_floating_profit="+DoubleToString(KiaXAMCycleMaxFloatingProfit,2)+
         "; max_floating_loss="+DoubleToString(KiaXAMCycleMaxFloatingLoss,2)+
         "; target_points_at_start="+IntegerToString(KiaXAMCycleStartTakeTarget)+
         "; grid_points_at_start="+IntegerToString(KiaXAMCycleStartGridPoints)+
         "; note=observed floating extrema, not realized net P/L");
      KiaXAMCycleWasOpen = false;
      KiaXAMCycleStartTime = 0;
      KiaXAMCycleMaxPositions = 0;
      KiaXAMCycleMaxLots = 0.0;
      KiaXAMCycleMaxFloatingProfit = 0.0;
      KiaXAMCycleMaxFloatingLoss = 0.0;
   }
}

#define KIA64_SESSION_FILE "Kia64_SessionAnalysis.csv"
datetime Kia64SessionLastSnapshotHour = 0;
double Kia64SessionPeakEquity = 0.0;
double Kia64SessionMaxEquityDrawdown = 0.0;

string Kia64SessionName(int hour, int &sessionStart, int &sessionEnd)
{
   if(hour < 6)  { sessionStart=0;  sessionEnd=6;  return "00-06"; }
   if(hour < 12) { sessionStart=6;  sessionEnd=12; return "06-12"; }
   if(hour < 16) { sessionStart=12; sessionEnd=16; return "12-16"; }
   if(hour < 20) { sessionStart=16; sessionEnd=20; return "16-20"; }
   sessionStart=20; sessionEnd=24; return "20-24";
}

void Kia64UpdateSessionObserver()
{
   datetime now = TimeCurrent();
   if(now <= 0) return;

   MqlDateTime nowParts;
   TimeToStruct(now, nowParts);
   MqlDateTime hourParts = nowParts;
   hourParts.min = 0;
   hourParts.sec = 0;
   datetime thisHour = StructToTime(hourParts);
   if(thisHour == Kia64SessionLastSnapshotHour) return;
   Kia64SessionLastSnapshotHour = thisHour;

   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   if(Kia64SessionPeakEquity <= 0.0 || equity > Kia64SessionPeakEquity)
      Kia64SessionPeakEquity = equity;
   double currentDD = MathMax(0.0, Kia64SessionPeakEquity - equity);
   if(currentDD > Kia64SessionMaxEquityDrawdown)
      Kia64SessionMaxEquityDrawdown = currentDD;
   double maxDDPercent = (Kia64SessionPeakEquity > 0.0)
                         ? 100.0*Kia64SessionMaxEquityDrawdown/Kia64SessionPeakEquity : 0.0;

   int sessionStartHour=0, sessionEndHour=0;
   string sessionName = Kia64SessionName(nowParts.hour, sessionStartHour, sessionEndHour);
   MqlDateTime startParts = nowParts;
   startParts.hour = sessionStartHour;
   startParts.min = 0;
   startParts.sec = 0;
   datetime sessionStartTime = StructToTime(startParts);

   int closedExitDeals=0, wins=0, losses=0;
   double closedExitNet=0.0, sessionDealNet=0.0;
   if(HistorySelect(sessionStartTime, now))
   {
      int totalDeals = HistoryDealsTotal();
      for(int d=0; d<totalDeals; d++)
      {
         ulong dealTicket = HistoryDealGetTicket(d);
         if(dealTicket == 0) continue;
         if(HistoryDealGetInteger(dealTicket, DEAL_MAGIC) != MagicNumber) continue;
         if(HistoryDealGetString(dealTicket, DEAL_SYMBOL) != _Symbol) continue;

         double dealProfit = HistoryDealGetDouble(dealTicket, DEAL_PROFIT);
         double dealSwap = HistoryDealGetDouble(dealTicket, DEAL_SWAP);
         double dealCommission = HistoryDealGetDouble(dealTicket, DEAL_COMMISSION);
         double dealNet = dealProfit + dealSwap + dealCommission;
         sessionDealNet += dealNet;

         long dealEntry = HistoryDealGetInteger(dealTicket, DEAL_ENTRY);
         if(dealEntry == DEAL_ENTRY_OUT || dealEntry == DEAL_ENTRY_OUT_BY)
         {
            closedExitDeals++;
            closedExitNet += dealNet;
            if(dealNet > 0.0) wins++;
            else if(dealNet < 0.0) losses++;
         }
      }
   }

   int openPositions=0;
   double openLots=0.0, floatingProfit=0.0;
   for(int p=PositionsTotal()-1; p>=0; p--)
   {
      ulong positionTicket = PositionGetTicket(p);
      if(positionTicket == 0) continue;
      if(PositionGetInteger(POSITION_MAGIC) != MagicNumber) continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      openPositions++;
      openLots += PositionGetDouble(POSITION_VOLUME);
      floatingProfit += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
   }

   double spreadPoints = (_Point > 0.0) ? (Ask_ - Bid_)/_Point : 0.0;
   int handle = FileOpen(KIA64_SESSION_FILE,
                         FILE_READ|FILE_WRITE|FILE_CSV|FILE_ANSI|FILE_SHARE_READ|FILE_SHARE_WRITE, ';');
   if(handle == INVALID_HANDLE) return;

   if(FileSize(handle) == 0)
   {
      FileWrite(handle, "snapshot_time", "server_date", "symbol", "timeframe", "magic",
                "session_server_time", "session_start_hour", "session_end_hour",
                "closed_exit_deal_records", "wins_by_exit_record", "losses_by_exit_record",
                "closed_exit_net_in_session", "all_deal_cashflow_in_session",
                "open_positions", "open_lots", "floating_profit_swap",
                "balance", "equity", "spread_points",
                "max_observed_equity_drawdown_since_attach", "max_observed_equity_drawdown_percent");
   }

   FileSeek(handle, 0, SEEK_END);
   FileWrite(handle,
             TimeToString(now, TIME_DATE|TIME_SECONDS),
             TimeToString(now, TIME_DATE),
             _Symbol,
             EnumToString((ENUM_TIMEFRAMES)_Period),
             IntegerToString(MagicNumber),
             sessionName,
             IntegerToString(sessionStartHour),
             IntegerToString(sessionEndHour),
             IntegerToString(closedExitDeals),
             IntegerToString(wins),
             IntegerToString(losses),
             DoubleToString(closedExitNet, 2),
             DoubleToString(sessionDealNet, 2),
             IntegerToString(openPositions),
             DoubleToString(openLots, 2),
             DoubleToString(floatingProfit, 2),
             DoubleToString(balance, 2),
             DoubleToString(equity, 2),
             DoubleToString(spreadPoints, 1),
             DoubleToString(Kia64SessionMaxEquityDrawdown, 2),
             DoubleToString(maxDDPercent, 2));
   FileFlush(handle);
   FileClose(handle);
}


int InvioOrdine(string simbolo,int cmd,double lotti, double prezzo, double stoploss, double takeprofit,string comment,int Magic,datetime espirazione,color colore)
{
   MqlTradeRequest Trade;
   ZeroMemory(Trade);
   MqlTradeResult Risultati;
   ZeroMemory(Risultati);

   Trade.action = TRADE_ACTION_DEAL;
   Trade.magic = Magic;
   Trade.symbol = simbolo;
   Trade.volume = lotti;
   Trade.price = prezzo;
   Trade.sl = stoploss;
   Trade.tp = takeprofit;
   Trade.deviation = 10;
   Trade.type = (ENUM_ORDER_TYPE)cmd;
   Trade.comment = comment;

   // Select only filling modes supported by this symbol/execution mode.
   long fillingFlags = 0;
   long executionMode = 0;
   if(!SymbolInfoInteger(simbolo,SYMBOL_FILLING_MODE,fillingFlags) ||
      !SymbolInfoInteger(simbolo,SYMBOL_TRADE_EXEMODE,executionMode))
   {
      Kia64TradeDiagnostic("Cannot read filling/execution mode for "+simbolo+
                           "; last_error="+IntegerToString(GetLastError()));
      return -1;
   }

   ENUM_ORDER_TYPE_FILLING fillingModes[3];
   int fillingCount = 0;

   // Request/Instant execution allows IOC and FOK regardless of symbol flags.
   // Market/Exchange execution must respect the symbol's advertised filling flags.
   if(executionMode == SYMBOL_TRADE_EXECUTION_REQUEST ||
      executionMode == SYMBOL_TRADE_EXECUTION_INSTANT)
   {
      fillingModes[fillingCount++] = ORDER_FILLING_IOC;
      fillingModes[fillingCount++] = ORDER_FILLING_FOK;
      fillingModes[fillingCount++] = ORDER_FILLING_RETURN;
   }
   else
   {
      if((fillingFlags & SYMBOL_FILLING_IOC) == SYMBOL_FILLING_IOC)
         fillingModes[fillingCount++] = ORDER_FILLING_IOC;
      if((fillingFlags & SYMBOL_FILLING_FOK) == SYMBOL_FILLING_FOK)
         fillingModes[fillingCount++] = ORDER_FILLING_FOK;
      // RETURN is prohibited for Market Execution, but allowed for Exchange Execution.
      if(executionMode == SYMBOL_TRADE_EXECUTION_EXCHANGE)
         fillingModes[fillingCount++] = ORDER_FILLING_RETURN;
   }

   if(fillingCount == 0)
   {
      Kia64TradeDiagnostic("No supported filling mode found for "+simbolo+
                           "; flags="+IntegerToString((int)fillingFlags)+
                           "; execution="+IntegerToString((int)executionMode));
      return -1;
   }

   Kia64TradeDiagnostic("Request: symbol="+simbolo+
                        "; side="+string(cmd==ORDER_TYPE_BUY ? "BUY" : "SELL")+
                        "; volume="+DoubleToString(lotti,2)+
                        "; filling_flags="+IntegerToString((int)fillingFlags)+
                        "; execution="+IntegerToString((int)executionMode));

   for(int attempt=0; attempt<fillingCount; attempt++)
   {
      Trade.type_filling = fillingModes[attempt];
      ZeroMemory(Risultati);
      ResetLastError();

      bool sent = OrderSend(Trade,Risultati);

      Kia64TradeDiagnostic("Attempt "+IntegerToString(attempt+1)+
                           "; filling="+IntegerToString((int)Trade.type_filling)+
                           "; OrderSend="+string(sent ? "true" : "false")+
                           "; retcode="+IntegerToString((int)Risultati.retcode)+
                           "; comment="+Risultati.comment+
                           "; last_error="+IntegerToString(GetLastError())+
                           "; order="+IntegerToString((int)Risultati.order)+
                           "; deal="+IntegerToString((int)Risultati.deal));

      // Retry with another supported mode only for unsupported filling mode.
      if(Risultati.retcode == 10030)
         continue;

      break;
   }

   if(Risultati.retcode != TRADE_RETCODE_DONE &&
      Risultati.retcode != TRADE_RETCODE_DONE_PARTIAL &&
      Risultati.retcode != TRADE_RETCODE_PLACED)
   {
      Kia64TradeDiagnostic("Trade request failed; final retcode="+
                           IntegerToString((int)Risultati.retcode)+
                           "; comment="+Risultati.comment);
      return -1;
   }

   int ticket = (int)Risultati.deal;
   Sleep(800);
   return ticket;
}



bool CheckVolumeValue(double &volume)
  {

int LotDigit=2;
if ( MathAbs( SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP) - 0.1 ) < 0.001  )
LotDigit = 1;
if ( MathAbs( SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP) - 1 ) < 0.001  )
LotDigit = 0;
if ( MathAbs( SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP) - 0.01 ) < 0.001  )
LotDigit = 2;


volume = NormalizeDouble(volume,LotDigit);

//--- minimal allowed volume for trade operations
   double min_volume=SymbolInfoDouble(Symbol(),SYMBOL_VOLUME_MIN);
   if(volume<min_volume)
     {
     volume = min_volume;
     if(volume<min_volume)
      return(false);
     }

//--- maximal allowed volume of trade operations
   double max_volume= (MaxLot==0)?SymbolInfoDouble(Symbol(),SYMBOL_VOLUME_MAX):MaxLot;
   if(volume>max_volume)
     {
      if (max_volume != 0)
      {
     
          volume = max_volume;
          if(volume>max_volume)
          return(false);

      }

     }

//--- get minimal step of volume changing
   double volume_step=SymbolInfoDouble(Symbol(),SYMBOL_VOLUME_STEP);

   if ( volume_step < 0.01 )
   volume_step = 0.01;
   if ( volume < 0.01 )
   volume = 0.01;

   int ratio=(int)MathRound(volume/volume_step);
   if(MathAbs(ratio*volume_step-volume)>0.0000001)
     {
         
      return(false);
     }

volume = NormalizeDouble(volume,LotDigit);

   return(true);
  }

bool CheckMoneyForTrade(string symb, double lots,int type)
  {
   double free_margin=AccountFreeMarginCheck(symb,type, lots);
   //-- if there is not enough money
   if(free_margin<0)
     {
      string oper=(type==OP_BUY)? "Buy":"Sell";
      return(false);
     }
   //--- checking successful
   return(true);
  }

bool IsNewOrderAllowed()
{
//--- get the number of pending orders allowed on the account
   int max_allowed_orders=(int)AccountInfoInteger(ACCOUNT_LIMIT_ORDERS);

//--- if there is no limitation, return true; you can send an order
   if(max_allowed_orders==0) return(true);

//--- if we passed to this line, then there is a limitation; find out how many orders are already placed
   int orders=OrdersTotal();

//--- return the result of comparing
   return(orders<max_allowed_orders);
}


double OnTester()
  {
double ret=0;


if (TesterStatistics(STAT_TRADES) < MinimumTrades)
return(0);
double MaxDrawDown = TesterStatistics(STAT_BALANCE_DD);
if (TesterStatistics(STAT_EQUITY_DD) > MaxDrawDown)
MaxDrawDown = TesterStatistics(STAT_EQUITY_DD);
if (MaxDrawDown > 0)
return(TesterStatistics(STAT_PROFIT)/MaxDrawDown);
else
return (0);


   return(ret);
  }



//Money Management
double MoneySize()
{
double lottaggio = 0.01;
lottaggio = (AccountBalance()/100000)*RiskPercent;

if (lottaggio < 0.01)
lottaggio = 0.01;

return NormalizeDouble(lottaggio,2);
}



bool extraindicatorsbuy()
{


int MODE_MAIN = BASE_LINE;
int MODE_UPPER = UPPER_BAND;
int MODE_LOWER = LOWER_BAND;


if ( EnableBollingerBands )
{
   if ( BollingerBandsStrategies == SellAboveAndBuyBelow )
   {
      if ( ibands(MODE_LOWER,MomentOfTheSignal) <  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal) ||  ibands(MODE_LOWER,MomentOfTheSignal+1) >  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal+1) ) //MODE_MAIN per la centrale
      return false;
   }
   if ( BollingerBandsStrategies == BuyAboveAndSellBelow )
   {
      if ( ibands(MODE_UPPER,MomentOfTheSignal) >  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal) ||  ibands(MODE_UPPER,MomentOfTheSignal+1) <  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal+1)  ) //MODE_MAIN per la centrale
      return false;
   }
   if ( BollingerBandsStrategies == UpTrendBuyAndDownTrendSell )
   {
         if ( ibands(MODE_MAIN,MomentOfTheSignal) < ibands(MODE_MAIN,MomentOfTheSignal+1) || ibands(MODE_MAIN,MomentOfTheSignal+1) < ibands(MODE_MAIN,MomentOfTheSignal+2) || ibands(MODE_MAIN,MomentOfTheSignal+2) < ibands(MODE_MAIN,MomentOfTheSignal+3)  
         ||  ibands(MODE_MAIN,MomentOfTheSignal+3) < ibands(MODE_MAIN,MomentOfTheSignal+4)  ||  ibands(MODE_MAIN,MomentOfTheSignal+4) < ibands(MODE_MAIN,MomentOfTheSignal+5)  ||  ibands(MODE_MAIN,MomentOfTheSignal+5) < ibands(MODE_MAIN,MomentOfTheSignal+6)
          ||  ibands(MODE_MAIN,MomentOfTheSignal+6) < ibands(MODE_MAIN,MomentOfTheSignal+7)  ||  ibands(MODE_MAIN,MomentOfTheSignal+7) < ibands(MODE_MAIN,MomentOfTheSignal+8)  ||  ibands(MODE_MAIN,MomentOfTheSignal+8) > ibands(MODE_MAIN,MomentOfTheSignal+9)  ) //MODE_MAIN per la centrale
         return false;
   }
   if ( BollingerBandsStrategies == DownTrendBuyAndUpTrendSell )
   {
         if ( ibands(MODE_MAIN,MomentOfTheSignal) > ibands(MODE_MAIN,MomentOfTheSignal+1) || ibands(MODE_MAIN,MomentOfTheSignal+1) > ibands(MODE_MAIN,MomentOfTheSignal+2) || ibands(MODE_MAIN,MomentOfTheSignal+2) > ibands(MODE_MAIN,MomentOfTheSignal+3)  || ibands(MODE_MAIN,MomentOfTheSignal+3) > ibands(MODE_MAIN,MomentOfTheSignal+4) 
          || ibands(MODE_MAIN,MomentOfTheSignal+4) > ibands(MODE_MAIN,MomentOfTheSignal+5)  || ibands(MODE_MAIN,MomentOfTheSignal+5) > ibands(MODE_MAIN,MomentOfTheSignal+6)  || ibands(MODE_MAIN,MomentOfTheSignal+6) > ibands(MODE_MAIN,MomentOfTheSignal+7) 
           || ibands(MODE_MAIN,MomentOfTheSignal+7) > ibands(MODE_MAIN,MomentOfTheSignal+8)  || ibands(MODE_MAIN,MomentOfTheSignal+8) < ibands(MODE_MAIN,MomentOfTheSignal+9)  ) //MODE_MAIN per la centrale
         return false;
   }
   if ( BollingerBandsStrategies == CrossUpCentralBandInUpTrendBuy )
   {
         if ( iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal) < ibands(MODE_MAIN,MomentOfTheSignal) || iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal+1) > ibands(MODE_MAIN,MomentOfTheSignal+1) //incrocio verso l'alto
         || ibands(MODE_MAIN,MomentOfTheSignal) < ibands(MODE_MAIN,MomentOfTheSignal+1) || ibands(MODE_MAIN,MomentOfTheSignal+1) < ibands(MODE_MAIN,MomentOfTheSignal+2) || ibands(MODE_MAIN,MomentOfTheSignal+2) < ibands(MODE_MAIN,MomentOfTheSignal+3) 
          || ibands(MODE_MAIN,MomentOfTheSignal+3) < ibands(MODE_MAIN,MomentOfTheSignal+4)  || ibands(MODE_MAIN,MomentOfTheSignal+4) < ibands(MODE_MAIN,MomentOfTheSignal+5) 
         )
         return false;
   }
   if ( BollingerBandsStrategies == CrossDownCentralBandInDownTrendBuy )
   {
         if ( iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal) > ibands(MODE_MAIN,MomentOfTheSignal) || iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal+1) < ibands(MODE_MAIN,MomentOfTheSignal+1) //incrocio verso l'alto
         || ibands(MODE_MAIN,MomentOfTheSignal) > ibands(MODE_MAIN,MomentOfTheSignal+1) || ibands(MODE_MAIN,MomentOfTheSignal+1) > ibands(MODE_MAIN,MomentOfTheSignal+2) || ibands(MODE_MAIN,MomentOfTheSignal+2) > ibands(MODE_MAIN,MomentOfTheSignal+3) 
          || ibands(MODE_MAIN,MomentOfTheSignal+3) > ibands(MODE_MAIN,MomentOfTheSignal+4)  || ibands(MODE_MAIN,MomentOfTheSignal+4) > ibands(MODE_MAIN,MomentOfTheSignal+5) 
         )
         return false;
   }
}

if ( EnableMa )
{
   if ( imaFast(1) > imaLow(1) )
   return false;
}

if ( EnableAdx )
{
   if ( (iadx(1) < AdxLimit && !AdxReverseRules)  || ( iadx(1) > AdxLimit && AdxReverseRules ))
   return false;
}

if ( EnableSar )
{
   if ( SarReverseRules )
   {
      if ( SarOnlyOnCrossing )
      {
         if ( isar(1) < iClose(_Symbol,SarTimeframe,1) || isar(2) > iClose(_Symbol,SarTimeframe,2) )
         return false;
      }
      else
      {
         if ( isar(1) < iClose(_Symbol,SarTimeframe,1) )
         return false;
      }
   }
   else
   {
      if ( SarOnlyOnCrossing )
      {
         if ( isar(1) > iClose(_Symbol,SarTimeframe,1) || isar(2) < iClose(_Symbol,SarTimeframe,2) )
         return false;
      }
      else
      {
         if ( isar(1) > iClose(_Symbol,SarTimeframe,1) )
         return false;
      }
   }
}

if ( EnableStochastic )
{ 
   if ( StochasticReverseRules )
   {
      if ( istoc(StochasticMode,1) < UpperLevel )
      return false;    
   }
   else
   {
      if ( istoc(StochasticMode,1) > LowerLevel )
      return false;      
   }
}

if ( EnableCCI )
{ 
   if ( CCIReverseRules )
   {
      if ( icci(1) < CCIUpperLevel )
      return false;    
   }
   else
   {
      if ( icci(1) > CCILowerLevel )
      return false;      
   }
}

return true;
}



bool extraindicatorssell()
{

int MODE_MAIN = BASE_LINE;
int MODE_UPPER = UPPER_BAND;
int MODE_LOWER = LOWER_BAND;


if ( EnableBollingerBands )
{
   if ( BollingerBandsStrategies == SellAboveAndBuyBelow )
   {
      if ( ibands(MODE_UPPER,MomentOfTheSignal) >  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal)  || ibands(MODE_UPPER,MomentOfTheSignal+1) <  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal+1)  ) //MODE_MAIN per la centrale
      return false;
   }
   if ( BollingerBandsStrategies == BuyAboveAndSellBelow )
   {
      if ( ibands(MODE_LOWER,MomentOfTheSignal) <  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal) ||  ibands(MODE_LOWER,MomentOfTheSignal+1) >  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal+1) ) //MODE_MAIN per la centrale
      return false;
   }
   if ( BollingerBandsStrategies == UpTrendBuyAndDownTrendSell )
   {
         if ( ibands(MODE_MAIN,MomentOfTheSignal) > ibands(MODE_MAIN,MomentOfTheSignal+1) || ibands(MODE_MAIN,MomentOfTheSignal+1) > ibands(MODE_MAIN,MomentOfTheSignal+2) || ibands(MODE_MAIN,MomentOfTheSignal+2) > ibands(MODE_MAIN,MomentOfTheSignal+3)  || ibands(MODE_MAIN,MomentOfTheSignal+3) > ibands(MODE_MAIN,MomentOfTheSignal+4) 
          || ibands(MODE_MAIN,MomentOfTheSignal+4) > ibands(MODE_MAIN,MomentOfTheSignal+5)  || ibands(MODE_MAIN,MomentOfTheSignal+5) > ibands(MODE_MAIN,MomentOfTheSignal+6)  || ibands(MODE_MAIN,MomentOfTheSignal+6) > ibands(MODE_MAIN,MomentOfTheSignal+7) 
           || ibands(MODE_MAIN,MomentOfTheSignal+7) > ibands(MODE_MAIN,MomentOfTheSignal+8)  || ibands(MODE_MAIN,MomentOfTheSignal+8) < ibands(MODE_MAIN,MomentOfTheSignal+9)  ) //MODE_MAIN per la centrale
         return false;
   }
   if ( BollingerBandsStrategies == DownTrendBuyAndUpTrendSell )
   {
         if ( ibands(MODE_MAIN,MomentOfTheSignal) < ibands(MODE_MAIN,MomentOfTheSignal+1) || ibands(MODE_MAIN,MomentOfTheSignal+1) < ibands(MODE_MAIN,MomentOfTheSignal+2) || ibands(MODE_MAIN,MomentOfTheSignal+2) < ibands(MODE_MAIN,MomentOfTheSignal+3)  
         ||  ibands(MODE_MAIN,MomentOfTheSignal+3) < ibands(MODE_MAIN,MomentOfTheSignal+4)  ||  ibands(MODE_MAIN,MomentOfTheSignal+4) < ibands(MODE_MAIN,MomentOfTheSignal+5)  ||  ibands(MODE_MAIN,MomentOfTheSignal+5) < ibands(MODE_MAIN,MomentOfTheSignal+6)
          ||  ibands(MODE_MAIN,MomentOfTheSignal+6) < ibands(MODE_MAIN,MomentOfTheSignal+7)  ||  ibands(MODE_MAIN,MomentOfTheSignal+7) < ibands(MODE_MAIN,MomentOfTheSignal+8)  ||  ibands(MODE_MAIN,MomentOfTheSignal+8) > ibands(MODE_MAIN,MomentOfTheSignal+9)  ) //MODE_MAIN per la centrale
         return false;
   }
   if ( BollingerBandsStrategies == CrossUpCentralBandInUpTrendBuy )
   {
         if ( iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal) > ibands(MODE_MAIN,MomentOfTheSignal) || iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal+1) < ibands(MODE_MAIN,MomentOfTheSignal+1) //incrocio verso l'alto
         || ibands(MODE_MAIN,MomentOfTheSignal) > ibands(MODE_MAIN,MomentOfTheSignal+1) || ibands(MODE_MAIN,MomentOfTheSignal+1) > ibands(MODE_MAIN,MomentOfTheSignal+2) || ibands(MODE_MAIN,MomentOfTheSignal+2) > ibands(MODE_MAIN,MomentOfTheSignal+3) 
          || ibands(MODE_MAIN,MomentOfTheSignal+3) > ibands(MODE_MAIN,MomentOfTheSignal+4)  || ibands(MODE_MAIN,MomentOfTheSignal+4) > ibands(MODE_MAIN,MomentOfTheSignal+5) 
         )
         return false;
   }
   if ( BollingerBandsStrategies == CrossDownCentralBandInDownTrendBuy )
   {
         if ( iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal) < ibands(MODE_MAIN,MomentOfTheSignal) || iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal+1) > ibands(MODE_MAIN,MomentOfTheSignal+1) //incrocio verso l'alto
         || ibands(MODE_MAIN,MomentOfTheSignal) < ibands(MODE_MAIN,MomentOfTheSignal+1) || ibands(MODE_MAIN,MomentOfTheSignal+1) < ibands(MODE_MAIN,MomentOfTheSignal+2) || ibands(MODE_MAIN,MomentOfTheSignal+2) < ibands(MODE_MAIN,MomentOfTheSignal+3) 
          || ibands(MODE_MAIN,MomentOfTheSignal+3) < ibands(MODE_MAIN,MomentOfTheSignal+4)  || ibands(MODE_MAIN,MomentOfTheSignal+4) < ibands(MODE_MAIN,MomentOfTheSignal+5) 
         )
         return false;
   }
}

if ( EnableMa )
{
   if ( imaFast(1)  < imaLow(1) )
   return false;
}

if ( EnableAdx )
{
   if ( (iadx(1) < AdxLimit && !AdxReverseRules)  || ( iadx(1) > AdxLimit && AdxReverseRules ) )
   return false;
}

if ( EnableSar )
{
   if ( SarReverseRules )
   {
      if ( SarOnlyOnCrossing )
      {
         if ( isar(1) > iClose(_Symbol,SarTimeframe,1) || isar(2) < iClose(_Symbol,SarTimeframe,2) )
         return false;
      }
      else
      {
         if ( isar(1) > iClose(_Symbol,SarTimeframe,1) )
         return false;
      }
   }
   else
   {
      if ( SarOnlyOnCrossing )
      {
         if ( isar(1) < iClose(_Symbol,SarTimeframe,1) || isar(2) > iClose(_Symbol,SarTimeframe,2) )
         return false;
      }
      else
      {
         if ( isar(1) < iClose(_Symbol,SarTimeframe,1) )
         return false;
      }
   }
}


if ( EnableStochastic )
{ 
   if ( StochasticReverseRules )
   {
      if ( istoc(StochasticMode,1) > LowerLevel )
      return false;    
   }
   else
   {
      if ( istoc(StochasticMode,1) < UpperLevel  )
      return false;      
   }
}

if ( EnableCCI )
{ 
   if ( CCIReverseRules )
   {
      if ( icci(1) > CCILowerLevel )
      return false;    
   }
   else
   {
      if ( icci(1) < CCIUpperLevel  )
      return false;      
   }
}


return true;
}








void CloseOnIndicatorSignal()
{


if ( RespectSpreadAllowedWhileClosingOnIndicator )
{
bool Spread = MaxSpread*_Point >= Ask_-Bid_;
if (!Spread)
return;
}


int MODE_MAIN = BASE_LINE;
int MODE_UPPER = UPPER_BAND;
int MODE_LOWER = LOWER_BAND;



if ( ClosureType == CloseOnOppositeSignal )
{
   if ( BollingerBandsStrategies == SellAboveAndBuyBelow )
   {
      if ( ibands(MODE_LOWER,MomentOfTheSignal) >  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal)  ) //MODE_MAIN per la centrale
      EliminaOrdiniFifo(MagicNumber,OP_SELL);
   }
   if ( BollingerBandsStrategies == BuyAboveAndSellBelow )
   {
      if ( ibands(MODE_UPPER,MomentOfTheSignal) <  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal)  ) //MODE_MAIN per la centrale
      EliminaOrdiniFifo(MagicNumber,OP_SELL);
   }
   if ( BollingerBandsStrategies == UpTrendBuyAndDownTrendSell || BollingerBandsStrategies == CrossUpCentralBandInUpTrendBuy )
   {
         if ( ibands(MODE_MAIN,MomentOfTheSignal) > ibands(MODE_MAIN,MomentOfTheSignal+1) && ibands(MODE_MAIN,MomentOfTheSignal+1) > ibands(MODE_MAIN,MomentOfTheSignal+2) && ibands(MODE_MAIN,MomentOfTheSignal+2) > ibands(MODE_MAIN,MomentOfTheSignal+3)  
         &&  ibands(MODE_MAIN,MomentOfTheSignal+3) > ibands(MODE_MAIN,MomentOfTheSignal+4)  &&  ibands(MODE_MAIN,MomentOfTheSignal+4) > ibands(MODE_MAIN,MomentOfTheSignal+5)  &&  ibands(MODE_MAIN,MomentOfTheSignal+5) > ibands(MODE_MAIN,MomentOfTheSignal+6)
          &&  ibands(MODE_MAIN,MomentOfTheSignal+6) > ibands(MODE_MAIN,MomentOfTheSignal+7)  &&  ibands(MODE_MAIN,MomentOfTheSignal+7) > ibands(MODE_MAIN,MomentOfTheSignal+8)    ) //MODE_MAIN per la centrale
         EliminaOrdiniFifo(MagicNumber,OP_SELL);
   }
   if ( BollingerBandsStrategies == DownTrendBuyAndUpTrendSell || BollingerBandsStrategies == CrossDownCentralBandInDownTrendBuy  )
   {
         if ( ibands(MODE_MAIN,MomentOfTheSignal) < ibands(MODE_MAIN,MomentOfTheSignal+1) && ibands(MODE_MAIN,MomentOfTheSignal+1) < ibands(MODE_MAIN,MomentOfTheSignal+2) && ibands(MODE_MAIN,MomentOfTheSignal+2) < ibands(MODE_MAIN,MomentOfTheSignal+3)  && ibands(MODE_MAIN,MomentOfTheSignal+3) < ibands(MODE_MAIN,MomentOfTheSignal+4) 
          && ibands(MODE_MAIN,MomentOfTheSignal+4) < ibands(MODE_MAIN,MomentOfTheSignal+5)  && ibands(MODE_MAIN,MomentOfTheSignal+5) < ibands(MODE_MAIN,MomentOfTheSignal+6)  && ibands(MODE_MAIN,MomentOfTheSignal+6) < ibands(MODE_MAIN,MomentOfTheSignal+7) 
           && ibands(MODE_MAIN,MomentOfTheSignal+7) < ibands(MODE_MAIN,MomentOfTheSignal+8)    ) //MODE_MAIN per la centrale
         EliminaOrdiniFifo(MagicNumber,OP_SELL);
   }



   if ( BollingerBandsStrategies == SellAboveAndBuyBelow )
   {
      if ( ibands(MODE_UPPER,MomentOfTheSignal) <  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal) ) //MODE_MAIN per la centrale
      EliminaOrdiniFifo(MagicNumber,OP_BUY);
   }
   if ( BollingerBandsStrategies == BuyAboveAndSellBelow )
   {
      if ( ibands(MODE_LOWER,MomentOfTheSignal) >  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal)  ) //MODE_MAIN per la centrale
      EliminaOrdiniFifo(MagicNumber,OP_BUY);
   }
   if ( BollingerBandsStrategies == UpTrendBuyAndDownTrendSell || BollingerBandsStrategies == CrossUpCentralBandInUpTrendBuy  )
   {
         if ( ibands(MODE_MAIN,MomentOfTheSignal) < ibands(MODE_MAIN,MomentOfTheSignal+1) && ibands(MODE_MAIN,MomentOfTheSignal+1) < ibands(MODE_MAIN,MomentOfTheSignal+2) && ibands(MODE_MAIN,MomentOfTheSignal+2) < ibands(MODE_MAIN,MomentOfTheSignal+3)  && ibands(MODE_MAIN,MomentOfTheSignal+3) < ibands(MODE_MAIN,MomentOfTheSignal+4) 
          && ibands(MODE_MAIN,MomentOfTheSignal+4) < ibands(MODE_MAIN,MomentOfTheSignal+5)  && ibands(MODE_MAIN,MomentOfTheSignal+5) < ibands(MODE_MAIN,MomentOfTheSignal+6)  && ibands(MODE_MAIN,MomentOfTheSignal+6) < ibands(MODE_MAIN,MomentOfTheSignal+7) 
           && ibands(MODE_MAIN,MomentOfTheSignal+7) < ibands(MODE_MAIN,MomentOfTheSignal+8)    ) //MODE_MAIN per la centrale
         EliminaOrdiniFifo(MagicNumber,OP_BUY);
   }
   if ( BollingerBandsStrategies == DownTrendBuyAndUpTrendSell  || BollingerBandsStrategies == CrossDownCentralBandInDownTrendBuy  )
   {
         if ( ibands(MODE_MAIN,MomentOfTheSignal) > ibands(MODE_MAIN,MomentOfTheSignal+1) && ibands(MODE_MAIN,MomentOfTheSignal+1) > ibands(MODE_MAIN,MomentOfTheSignal+2) && ibands(MODE_MAIN,MomentOfTheSignal+2) > ibands(MODE_MAIN,MomentOfTheSignal+3)  
         &&  ibands(MODE_MAIN,MomentOfTheSignal+3) > ibands(MODE_MAIN,MomentOfTheSignal+4)  &&  ibands(MODE_MAIN,MomentOfTheSignal+4) > ibands(MODE_MAIN,MomentOfTheSignal+5)  &&  ibands(MODE_MAIN,MomentOfTheSignal+5) > ibands(MODE_MAIN,MomentOfTheSignal+6)
          &&  ibands(MODE_MAIN,MomentOfTheSignal+6) > ibands(MODE_MAIN,MomentOfTheSignal+7)  &&  ibands(MODE_MAIN,MomentOfTheSignal+7) > ibands(MODE_MAIN,MomentOfTheSignal+8)    ) //MODE_MAIN per la centrale
         EliminaOrdiniFifo(MagicNumber,OP_BUY);
   }
}




if ( ClosureType == CloseOnTheCentralBand )
{
   if ( BollingerBandsStrategies == SellAboveAndBuyBelow )
   {
      if ( ibands(MODE_MAIN,MomentOfTheSignal) >  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal)  ) //MODE_MAIN per la centrale
      EliminaOrdiniFifo(MagicNumber,OP_SELL);
   }
   if ( BollingerBandsStrategies == BuyAboveAndSellBelow )
   {
      if ( ibands(MODE_MAIN,MomentOfTheSignal) <  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal)  ) //MODE_MAIN per la centrale
      EliminaOrdiniFifo(MagicNumber,OP_SELL);
   }

   if ( BollingerBandsStrategies == SellAboveAndBuyBelow )
   {
      if ( ibands(MODE_MAIN,MomentOfTheSignal) <  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal)  ) //MODE_MAIN per la centrale
      EliminaOrdiniFifo(MagicNumber,OP_BUY);
   }
   if ( BollingerBandsStrategies == BuyAboveAndSellBelow )
   {
      if ( ibands(MODE_MAIN,MomentOfTheSignal) >  iClose(_Symbol,BollingerBandsTimeframe,MomentOfTheSignal)  ) //MODE_MAIN per la centrale
      EliminaOrdiniFifo(MagicNumber,OP_BUY);
   }
}
}







int Hour_trade_Calculator(int hour, int minute)
{
return ((hour*60)+minute);
}



bool Hour_trade_allowed(int CoefPartenza, int CoefFine)
{

int CoefOrario = (Hour()*60)+Minute();
   bool trade = false;
   if(CoefPartenza > CoefFine){
     if (CoefOrario >= CoefPartenza || CoefOrario < CoefFine) trade = true;
   } else
     if (CoefOrario >= CoefPartenza && CoefOrario < CoefFine) trade = true;

   return (trade);
}


bool FifoModality(ENUM_ORDER_TYPE siamoin,int buyorder,int sellorder)
{

if (AllowBuyAndSellAtSameTime)
return true;

if ( siamoin == OP_BUY)
{
   if (sellorder > 0)
   return false;
   else
   return true;
}

if ( siamoin == OP_SELL)
{
   if (buyorder > 0)
   return false;
   else
   return true;
}

return true;
}


bool DayCheck(int today)
{

if ( today == 0)
return Sunday;
if ( today == 1)
return Monday;
if ( today == 2)
return Tuesday;
if ( today == 3)
return Wednesday;
if ( today == 4)
return Thursday;
if ( today == 5)
return Friday;
if ( today == 6)
return Saturday;

return true;
}



bool OrdineInPerdita(int cmd, int NumOrdini)
{

double prezzoapertura = 0;

   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
   if(OrderMagicNumber()== MagicNumber && OrderSymbol() == Symbol() && OrderType() == OP_BUY && OrderType() == cmd)
   {
      if (prezzoapertura == 0)
      prezzoapertura = 100000000;
      if (prezzoapertura > OrderOpenPrice())
      prezzoapertura = OrderOpenPrice();
   }
   if(OrderMagicNumber()== MagicNumber && OrderSymbol() == Symbol() && OrderType() == OP_SELL && OrderType() == cmd)
   {
      if (prezzoapertura < OrderOpenPrice())
      prezzoapertura = OrderOpenPrice();
   }
}
}

if (MathAbs(prezzoapertura -0) < _Point)
return false;

   for(int e = PositionsTotal()-1; e >= 0; e--)
   {
      if(PositionGetTicket(e)>0)
      {
   if(OrderMagicNumber()== MagicNumber && OrderSymbol() == Symbol() && OrderType() == cmd)
   {
   break;
   }
if (e == 0)
return false;
}
}

double MinimalDistance = 0;
if ( MinDistanceOnAtr )
MinimalDistance = AtrMultiplier*iatr(_Symbol,DistanceAtrTimeframe,DistanceAtrPeriod,1);
else
MinimalDistance = GridStepPoints*_Point;

   for(int i=1;i<NumOrdini;i++)
     {
      MinimalDistance = MinDistanceMultiplier*MinimalDistance;
     }

      if ( cmd == OP_BUY && !ordiniapertichiusisubarragrid(MagicNumber,OP_BUY) && !OrdiniApertiSuBarraGrid(MagicNumber,OP_BUY) &&  ((OneTradeBarGrid)? iOpen(_Symbol,NewOpenPeriod,0) < prezzoapertura -  (MinimalDistance+(Ask_-Bid_))  : prezzoapertura >Ask_ + MinimalDistance)   )
      {
      return true;
      }
      if ( cmd == OP_SELL && !ordiniapertichiusisubarragrid(MagicNumber,OP_SELL) && !OrdiniApertiSuBarraGrid(MagicNumber,OP_SELL) &&   ((OneTradeBarGrid)? iOpen(_Symbol,NewOpenPeriod,0) > prezzoapertura + MinimalDistance : prezzoapertura < Bid_ - MinimalDistance ) )
      {
      return true;
      }


return false;
}




void OrdinoUn(int cmd)
{
double sendlot = 0.01;
if (MoneyManagement)
LottoDaTradare = MoneySize();

if (cmd == OP_BUY)
{
sendlot = GestioneOrdini(LottoDaTradare,OP_BUY);// NormalizeDouble( LottoDaTradare+ (LottoDaTradare *OrdiniAperti(MagicNumber,OP_BUY)*CoefficientePyramide),2);
//Print(Lots," *",OrdiniAperti(MagicNumber,OP_BUY),"*",CoefficientePyramide);
if (CheckVolumeValue(sendlot) && EnableGrid && KiaXAMSpreadAllowed() && ( !GridOrdersComplyMaxSpreadConditions ||  MaxSpread*_Point >= Ask_-Bid_ ) && ( !GridOrdersComplyIndicatorsConditions || extraindicatorsbuy()) && ( !GridOrdersComplyHoursConditions || Hour_trade_allowed(coefstart,coefstop)) && ( !GridOrdersComplyWeekDaysConditions || DayCheck(DayOfWeek())) )
{
Ordine(OP_BUY,sendlot,Ask_,0,0,MagicNumber,0); 
}
}
if (cmd == OP_SELL)
{
sendlot = GestioneOrdini(LottoDaTradare,OP_SELL);//NormalizeDouble( LottoDaTradare+ (LottoDaTradare *OrdiniAperti(MagicNumber,OP_SELL)*CoefficientePyramide),2);
//Print(Lots ,"*",OrdiniAperti(MagicNumber,OP_SELL),"*",CoefficientePyramide);
if (CheckVolumeValue(sendlot) && EnableGrid && KiaXAMSpreadAllowed() && ( !GridOrdersComplyMaxSpreadConditions ||  MaxSpread*_Point >= Ask_-Bid_ ) && ( !GridOrdersComplyIndicatorsConditions || extraindicatorssell()) && ( !GridOrdersComplyHoursConditions || Hour_trade_allowed(coefstart,coefstop)) && ( !GridOrdersComplyWeekDaysConditions || DayCheck(DayOfWeek()))  )
Ordine(OP_SELL,sendlot,Bid_,0,0,MagicNumber,0); 
}
}


double GestioneOrdini(double lottaggio,int cmd)
{
   if (GridManagement == LotsSum)
   {
      if (cmd == OP_BUY)
      return NormalizeDouble( lottaggio+ (lottaggio *OrdiniAperti(MagicNumber,OP_BUY)*CoefficientGridManagement),2);
      if (cmd == OP_SELL)
      return NormalizeDouble( lottaggio+ (lottaggio *OrdiniAperti(MagicNumber,OP_SELL)*CoefficientGridManagement),2);
   }

   if(GridManagement == Martingale)
     {
         if (cmd == OP_BUY)
         {
            for(int i=(int)OrdiniAperti(MagicNumber,OP_BUY);i>0;i--)
              {
               lottaggio *= CoefficientGridManagement;
              }
         return NormalizeDouble( lottaggio ,2);
         
         }
         if (cmd == OP_SELL)
         {
         for(int i=(int)OrdiniAperti(MagicNumber,OP_SELL);i>0;i--)
              {
               lottaggio *= CoefficientGridManagement;
              }
         return NormalizeDouble( lottaggio ,2);
         }
     }


   if (GridManagement == AllLotsSum)
   {
      return NormalizeDouble( lottaggio+ (lottaggio *OrdiniAperti(MagicNumber)*CoefficientGridManagement),2);
   }

return lottaggio;
}





double CalcolaProfitto(int Magic)
{

double Profitto = 0;

   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
if (OrderMagicNumber() == Magic && OrderSymbol() == Symbol())
   {
   Profitto += OrderSwap()+OrderCommission()+OrderProfit();
   }
}
}
return Profitto;
}





void PrezzoMedioPonderatoMonetario()
{

double TotLottiBuy = 0;
double ProfittoBuy = 0;
double TotLottiSell = 0;
double ProfittoSell = 0;

   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
if (OrderMagicNumber() == MagicNumber && OrderSymbol() == Symbol())
   {
      if(OrderType() == OP_BUY)
      {
         ProfittoBuy += OrderSwap()+OrderCommission()+OrderProfit();
         TotLottiBuy += OrderLots();
      }
      else if(OrderType() == OP_SELL)
      {
         ProfittoSell += OrderSwap()+OrderCommission()+OrderProfit();
         TotLottiSell += OrderLots();
      }
   }
}
}


   //CHIUSURA ORDINI PIRAMIDALI IN PROFITTO
      if (ProfittoBuy > /*Lots*/TakeTargetBuy*(TotLottiBuy)*MonetaAccount() )
      {
      EliminaOrdiniFifo(MagicNumber,OP_BUY);
      }
      if (ProfittoSell > /*Lots*/TakeTargetSell*(TotLottiSell)*MonetaAccount() )
      {
      EliminaOrdiniFifo(MagicNumber,OP_SELL);
      }

}



/*
void BreakevenMoney()
{

double ProfittoBuy = 0;
double ProfittoSell = 0;
int contaordinibuy = 0;
int contaordinisell = 0;
double lottobuy = 0;
double lottosell = 0;


for(int i = OrdersTotal()-1; i >= 0; i--)
{
if(OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
{
if (OrderMagicNumber() == MagicNumber && OrderSymbol() == Symbol())
   {
      if(OrderType() == OP_BUY)
      {
         ProfittoBuy += OrderSwap()+OrderCommission()+OrderProfit();
         contaordinibuy ++;
         lottobuy = OrderLots();
      }
      else if(OrderType() == OP_SELL)
      {
         ProfittoSell += OrderSwap()+OrderCommission()+OrderProfit();
         contaordinisell++;
         lottosell = OrderLots();
      }
   }
}
}


   //CHIUSURA ORDINI PIRAMIDALI IN PROFITTO
   if ( contaordinibuy > 1 )
   {
      if (ProfittoBuy > 0)
      {
      EliminaOrdiniFifo(MagicNumber,OP_BUY);
      }
   }
   else
   {
      if (ProfittoBuy > TakeTarget*(lottobuy)*MonetaAccount() )
      {
      EliminaOrdiniFifo(MagicNumber,OP_BUY);
      }
   }


   if ( contaordinisell > 1 )
   {
      if (ProfittoSell > 0 )
      {
      EliminaOrdiniFifo(MagicNumber,OP_SELL);
      }
   }
   else
   {
      if (ProfittoSell > TakeTarget*(lottosell)*MonetaAccount() )
      {
      EliminaOrdiniFifo(MagicNumber,OP_SELL);
      }
   }


}
*/


void PuntiFissiMonetari()
{

double ProfittoBuy = 0;
double ProfittoSell = 0;
double lottobuy = 100000000000000;
double lottosell = 100000000000000;


   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
if (OrderMagicNumber() == MagicNumber && OrderSymbol() == Symbol())
   {
      if(OrderType() == OP_BUY)
      {
         ProfittoBuy += OrderSwap()+OrderCommission()+OrderProfit();
         if ( lottobuy > OrderLots() )
         lottobuy = OrderLots();
      }
      else if(OrderType() == OP_SELL)
      {
         ProfittoSell += OrderSwap()+OrderCommission()+OrderProfit();
         if ( lottosell > OrderLots() )
         lottosell = OrderLots();
      }
   }
}
}


   //CHIUSURA ORDINI PIRAMIDALI IN PROFITTO

      if (ProfittoBuy > TakeTargetBuy*(lottobuy)*MonetaAccount() )
      {
      EliminaOrdiniFifo(MagicNumber,OP_BUY);
      }

      if (ProfittoSell > TakeTargetSell*(lottosell)*MonetaAccount() )
      {
      EliminaOrdiniFifo(MagicNumber,OP_SELL);
      }


}



double MonetaAccount()
{
double Risultato=1;
string moneta = AccountCurrency();

if (moneta == "RUB")
Risultato = 68;
if (moneta == "JPY")
Risultato = 113;
if (moneta == "AUD")
Risultato = 1.38;
if (moneta == "HUF")
Risultato = 286;
if (moneta == "PLN")
Risultato = 3.8;
if (moneta == "CNH")
Risultato = 7;
if (moneta == "CNY")
Risultato = 7;
if (moneta == "EUR")
Risultato = 0.87;
if (moneta == "GBP")
Risultato = 0.77;

if(Risultato < 0.5)
Risultato = 1;
return Risultato;
}







double isar(int Posizione)
{

double SarArray[];

//proprieta
int SarProprietis = iSAR(_Symbol,SarTimeframe,SarStep,SarMaxStep);
// Numero Di Posizione
if (CopyBuffer(SarProprietis,0,Posizione,1,SarArray) < 1)
{
   Sleep(5000);
   if (CopyBuffer(SarProprietis,0,Posizione,1,SarArray) < 1)
   return -1;
}

return SarArray[0];

}






double istoc(int mode, int shift)
{

double StocArray[];

//proprieta
int StocProprietis = iStochastic(_Symbol,StochasticTimeframe,K_Period,D_Period,Slowing,StochasticMethod,StochasticPrice);
// Numero Di Posizione
if (CopyBuffer(StocProprietis,mode,shift,1,StocArray) < 1)
{
   Sleep(5000);
   if (CopyBuffer(StocProprietis,mode,shift,1,StocArray) < 1)
   return -1;
}

return StocArray[0];
}




double icci( int shift)
{

double CCIArray[];

//proprieta
int CCIProprietis = iCCI(_Symbol,CCITimeframe,CCIPeriods,CCIPrice);
// Numero Di Posizione
if (CopyBuffer(CCIProprietis,0,shift,1,CCIArray) < 1)
{
   Sleep(5000);
   if (CopyBuffer(CCIProprietis,0,shift,1,CCIArray) < 1)
   return -1;
}

return CCIArray[0];
}



bool HLineCreate(const long            chart_ID=0,        // chart's ID
                 const string          name="HLine",      // line name
                 const int             sub_window=0,      // subwindow index
                 double                price=0,           // line price
                 const color           clr=clrRed,        // line color
                 const ENUM_LINE_STYLE style=STYLE_SOLID, // line style
                 const int             width=1,           // line width
                 const bool            back=false,        // in the background
                 const bool            selection=true,    // highlight to move
                 const bool            hidden=true,       // hidden in the object list
                 const long            z_order=0)         // priority for mouse click
  {
//--- if the price is not set, set it at the current Bid price level
   if(!price)
      price=SymbolInfoDouble(Symbol(),SYMBOL_BID);
//--- reset the error value
   ResetLastError();
//--- create a horizontal line
   if(!ObjectCreate(chart_ID,name,OBJ_HLINE,sub_window,0,price))
     {
     
      return(false);
     }
//--- set line color
   ObjectSetInteger(chart_ID,name,OBJPROP_COLOR,clr);
//--- set line display style
   ObjectSetInteger(chart_ID,name,OBJPROP_STYLE,style);
//--- set line width
   ObjectSetInteger(chart_ID,name,OBJPROP_WIDTH,width);
//--- display in the foreground (false) or background (true)
   ObjectSetInteger(chart_ID,name,OBJPROP_BACK,back);
//--- enable (true) or disable (false) the mode of moving the line by mouse
//--- when creating a graphical object using ObjectCreate function, the object cannot be
//--- highlighted and moved by default. Inside this method, selection parameter
//--- is true by default making it possible to highlight and move the object
   ObjectSetInteger(chart_ID,name,OBJPROP_SELECTABLE,selection);
   ObjectSetInteger(chart_ID,name,OBJPROP_SELECTED,selection);
//--- hide (true) or display (false) graphical object name in the object list
   ObjectSetInteger(chart_ID,name,OBJPROP_HIDDEN,hidden);
//--- set the priority for receiving the event of a mouse click in the chart
   ObjectSetInteger(chart_ID,name,OBJPROP_ZORDER,z_order);
//--- successful execution
   return(true);
  }

bool HLineMove(const long   chart_ID=0,   // chart's ID
               const string name="HLine", // line name
               double       price=0)      // line price
  {
//--- if the line price is not set, move it to the current Bid price level
   if(!price)
      price=SymbolInfoDouble(Symbol(),SYMBOL_BID);
//--- reset the error value
   ResetLastError();
//--- move a horizontal line
   if(!ObjectMove(chart_ID,name,0,0,price))
     {
     
      return(false);
     }
//--- successful execution
   return(true);
  }




void NQCloseAllAccountBulk()
{
   // Account-wide bulk operation: dispatch all close/delete requests asynchronously.
   // This uses its own CTrade instance and does not use the EA trading object's settings.
   ulong positionTickets[];
   string positionSymbols[];
   ulong pendingOrderTickets[];
   string pendingOrderSymbols[];

   int positionCount=PositionsTotal();
   ArrayResize(positionTickets,positionCount);
   ArrayResize(positionSymbols,positionCount);
   int positionsCaptured=0;

   for(int i=0;i<positionCount;i++)
   {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0) continue;

      positionTickets[positionsCaptured]=ticket;
      positionSymbols[positionsCaptured]=PositionGetString(POSITION_SYMBOL);
      positionsCaptured++;
   }
   ArrayResize(positionTickets,positionsCaptured);
   ArrayResize(positionSymbols,positionsCaptured);

   int orderCount=OrdersTotal();
   ArrayResize(pendingOrderTickets,orderCount);
   ArrayResize(pendingOrderSymbols,orderCount);
   int ordersCaptured=0;

   for(int i=0;i<orderCount;i++)
   {
      ulong ticket=OrderGetTicket(i);
      if(ticket==0) continue;

      pendingOrderTickets[ordersCaptured]=ticket;
      pendingOrderSymbols[ordersCaptured]=OrderGetString(ORDER_SYMBOL);
      ordersCaptured++;
   }
   ArrayResize(pendingOrderTickets,ordersCaptured);
   ArrayResize(pendingOrderSymbols,ordersCaptured);

   CTrade closeAllTrade;
   closeAllTrade.SetAsyncMode(true);

   int closeRequestsSent=0;
   int deleteRequestsSent=0;
   int requestFailures=0;

   // Dispatch position-close requests without waiting for each server response.
   for(int i=0;i<positionsCaptured;i++)
   {
      closeAllTrade.SetTypeFillingBySymbol(positionSymbols[i]);
      ResetLastError();
      bool sent=closeAllTrade.PositionClose(positionTickets[i]);
      uint retcode=closeAllTrade.ResultRetcode();

      if(sent && retcode==TRADE_RETCODE_PLACED)
         closeRequestsSent++;
      else
      {
         requestFailures++;
         Print("NQ REX BULK CLOSE: position request failed. Ticket=",
               positionTickets[i]," Symbol=",positionSymbols[i],
               " Retcode=",retcode," ",
               closeAllTrade.ResultRetcodeDescription(),
               " LastError=",GetLastError());
      }
   }

   // Dispatch deletion requests for every pending order on the account.
   for(int i=0;i<ordersCaptured;i++)
   {
      ResetLastError();
      bool sent=closeAllTrade.OrderDelete(pendingOrderTickets[i]);
      uint retcode=closeAllTrade.ResultRetcode();

      if(sent && retcode==TRADE_RETCODE_PLACED)
         deleteRequestsSent++;
      else
      {
         requestFailures++;
         Print("NQ REX BULK CLOSE: pending-order delete request failed. Ticket=",
               pendingOrderTickets[i]," Symbol=",pendingOrderSymbols[i],
               " Retcode=",retcode," ",
               closeAllTrade.ResultRetcodeDescription(),
               " LastError=",GetLastError());
      }
   }

   Print("NQ REX BULK CLOSE: requests dispatched. Positions=",
         closeRequestsSent," PendingOrders=",deleteRequestsSent,
         " DispatchFailures=",requestFailures,
         ". Final execution is subject to broker-server confirmation.");
}

void CommentoInit()
{
   SiamoInTestOscuro = (!IsVisualMode() && IsTesting());

   HLineCreate(0,"TargetLineBuy",0,EMPTY_VALUE,clrGreenYellow,0,1,false,false,false);
   HLineCreate(0,"TargetLineSell",0,EMPTY_VALUE,clrGreenYellow,0,1,false,false,false);
   HLineCreate(0,"StopLineBuy",0,EMPTY_VALUE,clrRed,0,1,false,false,false);

   HLineCreate(0,"StopLineSell",0,EMPTY_VALUE,clrRed,0,1,false,false,false);
   if(EnableAverageTrailingStop)
   {
      HLineCreate(0,"AverageTrailingBuy",0,EMPTY_VALUE,clrYellow,0,1,false,false,false);
      HLineCreate(0,"AverageTrailingSell",0,EMPTY_VALUE,clrYellow,0,1,false,false,false);
   }

   if(ShowPanel && !SiamoInTestOscuro)
   {
      NQCreatePanel();
      NQUpdatePanel();
   }
}




void Commento()
{
   if(!SiamoInTestOscuro && ShowPanel)
      NQUpdatePanel();
}



void CalcolaDati(double &ProfitSimbol,double &ProfitMagic,double &ProfitChart)
{

ProfitSimbol = 0;
ProfitMagic = 0;
ProfitChart = 0;


   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
         if (OrderMagicNumber() == MagicNumber && OrderSymbol() == Symbol())
         {
         ProfitChart += OrderSwap()+OrderCommission()+OrderProfit();
         }
         if ( OrderMagicNumber() == MagicNumber )
         {
         ProfitMagic += OrderSwap()+OrderCommission()+OrderProfit();
         }
         if ( OrderSymbol() == Symbol() )
         {
         ProfitSimbol += OrderSwap()+OrderCommission()+OrderProfit();
         }
      }
   }

}







bool ButtonCreate(const long              chart_ID=0,               // chart's ID
                  const string            name="Button",            // button name
                  const int               sub_window=0,             // subwindow index
                  const int               x=0,                      // X coordinate
                  const int               y=0,                      // Y coordinate
                  const int               width=50,                 // button width
                  const int               height=18,                // button height
                  const ENUM_BASE_CORNER  corner=CORNER_LEFT_UPPER, // chart corner for anchoring
                  const string            text="Button",            // text
                  const string            font="Arial",             // font
                  const int               font_size=10,             // font size
                  const color             clr=clrBlack,             // text color
                  const color             back_clr=C'236,233,216',  // background color
                  const color             border_clr=clrNONE,       // border color
                  const bool              state=false,              // pressed/released
                  const bool              back=false,               // in the background
                  const bool              selection=false,          // highlight to move
                  const bool              hidden=true,              // hidden in the object list
                  const long              z_order=0)                // priority for mouse click
  {
//--- reset the error value
   ResetLastError();
//--- create the button
   if(!ObjectCreate(chart_ID,name,OBJ_BUTTON,sub_window,0,0))
     {
      return(false);
     }
//--- set button coordinates
   ObjectSetInteger(chart_ID,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(chart_ID,name,OBJPROP_YDISTANCE,y);
//--- set button size
   ObjectSetInteger(chart_ID,name,OBJPROP_XSIZE,width);
   ObjectSetInteger(chart_ID,name,OBJPROP_YSIZE,height);
//--- set the chart's corner, relative to which point coordinates are defined
   ObjectSetInteger(chart_ID,name,OBJPROP_CORNER,corner);
//--- set the text
   ObjectSetString(chart_ID,name,OBJPROP_TEXT,text);
//--- set text font
   ObjectSetString(chart_ID,name,OBJPROP_FONT,font);
//--- set font size
   ObjectSetInteger(chart_ID,name,OBJPROP_FONTSIZE,font_size);
//--- set text color
   ObjectSetInteger(chart_ID,name,OBJPROP_COLOR,clr);
//--- set background color
   ObjectSetInteger(chart_ID,name,OBJPROP_BGCOLOR,back_clr);
//--- set border color
   ObjectSetInteger(chart_ID,name,OBJPROP_BORDER_COLOR,border_clr);
//--- display in the foreground (false) or background (true)
   ObjectSetInteger(chart_ID,name,OBJPROP_BACK,back);
//--- set button state
   ObjectSetInteger(chart_ID,name,OBJPROP_STATE,state);
//--- enable (true) or disable (false) the mode of moving the button by mouse
   ObjectSetInteger(chart_ID,name,OBJPROP_SELECTABLE,selection);
   ObjectSetInteger(chart_ID,name,OBJPROP_SELECTED,selection);
//--- hide (true) or display (false) graphical object name in the object list
   ObjectSetInteger(chart_ID,name,OBJPROP_HIDDEN,hidden);
//--- set the priority for receiving the event of a mouse click in the chart
   ObjectSetInteger(chart_ID,name,OBJPROP_ZORDER,z_order);
//--- successful execution
   return(true);
  }


double PrezzoPrimoOrdineBuy()
{

double PrezzoPrimoOrdine = 0;

   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
               if (OrderMagicNumber() == MagicNumber && OrderSymbol() == Symbol() && OrderType() == OP_BUY )
               {
                     if ( OrderOpenPrice() > PrezzoPrimoOrdine )
                     PrezzoPrimoOrdine = OrderOpenPrice();
               }
         }
   }
   
return PrezzoPrimoOrdine;
}


double PrezzoPrimoOrdineSell()
{

double PrezzoPrimoOrdine = 1000000000000;

   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
               if (OrderMagicNumber() == MagicNumber && OrderSymbol() == Symbol() && OrderType() == OP_SELL )
               {
                     if ( OrderOpenPrice() < PrezzoPrimoOrdine )
                     PrezzoPrimoOrdine = OrderOpenPrice();
               }
         }
   }
   
return PrezzoPrimoOrdine;
}








//+------------------------------------------------------------------+
//| expert start function                                            |
//+------------------------------------------------------------------+
  void AverageTrailingStopFunction()
  {

double PrezziOrdiniApertiBuy = 0;
int NumeroOrdiniApertiBuy = 0;

double PrezziOrdiniApertiSell = 0;
int NumeroOrdiniApertiSell = 0;


   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      if(PositionGetTicket(i)>0)
      {
           if (OrderSymbol()== _Symbol && OrderMagicNumber() == MagicNumber && OrderType() == OP_BUY) 
           {
           PrezziOrdiniApertiBuy += OrderOpenPrice();
           NumeroOrdiniApertiBuy++;
           }
           else if (OrderSymbol()== _Symbol && OrderMagicNumber() == MagicNumber && OrderType() == OP_SELL) 
             {
              PrezziOrdiniApertiSell += OrderOpenPrice();
              NumeroOrdiniApertiSell++;
             }
        }
     }

//Comment("Prezzo Buy: ",PrezziOrdiniApertiBuy," Numero Buy: ",NumeroOrdiniApertiBuy," Prezzo sell: ",PrezziOrdiniApertiSell," Numero Sell: ",NumeroOrdiniApertiSell);


  if ( NumeroOrdiniApertiBuy > 0 )
  {
  double PrezzoMedio = PrezziOrdiniApertiBuy / NumeroOrdiniApertiBuy;
  AverageTrailingPositions(PrezzoMedio, OP_BUY);
  }
  else
  {
  HLineMove(0,"AverageTrailingBuy",EMPTY_VALUE);
  }
  
  if ( NumeroOrdiniApertiSell > 0 )
  {
  double PrezzoMedio = PrezziOrdiniApertiSell / NumeroOrdiniApertiSell;
  AverageTrailingPositions(PrezzoMedio, OP_SELL);
  }
  else
  {
  HLineMove(0,"AverageTrailingSell",EMPTY_VALUE);
  }
  
  }
//+------------------------------------------------------------------+
//| Ñîïðîâîæäåíèå ïîçèöèè ïðîñòûì òðàëîì                             |
//+------------------------------------------------------------------+
  void AverageTrailingPositions(double PrezzoMedio, int tipo) 
  {
   double pBid, pAsk, pp;
   
   ControlloChiusuraAverageTrailing(tipo);
//----
   pp= SymbolInfoDouble(_Symbol,SYMBOL_POINT);
     if (tipo==OP_BUY) 
     {
      pBid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
        if (!AverageOnlyInProfit || (pBid-PrezzoMedio)>(AverageTrailingStop+AverageBrokerCommission)*pp) 
        {
           if (ObjectGetDouble(0,"AverageTrailingBuy",OBJPROP_PRICE) <pBid-(AverageTrailingStop+AverageTrailingStep-1)*pp || ObjectGetDouble(0,"AverageTrailingBuy",OBJPROP_PRICE) == EMPTY_VALUE) 
           {
            AverageModifyStopLoss(pBid-AverageTrailingStop*pp, OP_BUY);
            return;
           }
        }
     }
     if (tipo==OP_SELL) 
     {
      pAsk=SymbolInfoDouble(_Symbol,SYMBOL_ASK);
        if (!AverageOnlyInProfit || PrezzoMedio-pAsk>(AverageTrailingStop+AverageBrokerCommission)*pp) 
        {
           if ( ObjectGetDouble(0,"AverageTrailingSell",OBJPROP_PRICE) >pAsk+(AverageTrailingStop+AverageTrailingStep-1)*pp || ObjectGetDouble(0,"AverageTrailingSell",OBJPROP_PRICE) == EMPTY_VALUE) 
           {
            AverageModifyStopLoss(pAsk+AverageTrailingStop*pp, OP_SELL);
            return;
           }
        }
     }
  }
//+------------------------------------------------------------------+
//| Ïåðåíîñ óðîâíÿ StopLoss                                          |
//| Ïàðàìåòðû:                                                       |
//|   ldStopLoss - óðîâåíü StopLoss                                  |
//+------------------------------------------------------------------+
  void AverageModifyStopLoss(double ldStopLoss,int tipo) 
  {
   bool fm;
   fm= HLineMove(0,((tipo == OP_BUY)?"AverageTrailingBuy":"AverageTrailingSell"),ldStopLoss);

  }

   void ControlloChiusuraAverageTrailing(int tipo)
   {
      if ( tipo == OP_BUY && Bid_ < ObjectGetDouble(0,"AverageTrailingBuy",OBJPROP_PRICE) && ObjectGetDouble(0,"AverageTrailingBuy",OBJPROP_PRICE) != EMPTY_VALUE )
      {
      EliminaOrdiniFifo(MagicNumber,tipo);
      }
      if ( tipo == OP_SELL && Ask_ > ObjectGetDouble(0,"AverageTrailingSell",OBJPROP_PRICE) && ObjectGetDouble(0,"AverageTrailingSell",OBJPROP_PRICE) != EMPTY_VALUE  )
      {
      EliminaOrdiniFifo(MagicNumber,tipo);
      }
   }









bool LabelCreate(const long              chart_ID=0,               // chart's ID
                 const string            name="Label",             // label name
                 const int               sub_window=0,             // subwindow index
                 const int               x=0,                      // X coordinate
                 const int               y=0,                      // Y coordinate
                 const ENUM_BASE_CORNER  corner=CORNER_LEFT_UPPER, // chart corner for anchoring
                 const string            text="Label",             // text
                 const string            font="Arial",             // font
                 const int               font_size=10,             // font size
                 const color             clr=clrRed,               // color
                 const double            angle=0.0,                // text slope
                 const ENUM_ANCHOR_POINT anchor=ANCHOR_LEFT_UPPER, // anchor type
                 const bool              back=false,               // in the background
                 const bool              selection=false,          // highlight to move
                 const bool              hidden=true,              // hidden in the object list
                 const long              z_order=0)                // priority for mouse click
  {
//--- reset the error value
   ResetLastError();
//--- create a text label
   if(!ObjectCreate(chart_ID,name,OBJ_LABEL,sub_window,0,0))
     {
      return(false);
     }
//--- set label coordinates
   ObjectSetInteger(chart_ID,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(chart_ID,name,OBJPROP_YDISTANCE,y);
//--- set the chart's corner, relative to which point coordinates are defined
   ObjectSetInteger(chart_ID,name,OBJPROP_CORNER,corner);
//--- set the text
   ObjectSetString(chart_ID,name,OBJPROP_TEXT,text);
//--- set text font
   ObjectSetString(chart_ID,name,OBJPROP_FONT,font);
//--- set font size
   ObjectSetInteger(chart_ID,name,OBJPROP_FONTSIZE,font_size);
//--- set the slope angle of the text
   ObjectSetDouble(chart_ID,name,OBJPROP_ANGLE,angle);
//--- set anchor type
   ObjectSetInteger(chart_ID,name,OBJPROP_ANCHOR,anchor);
//--- set color
   ObjectSetInteger(chart_ID,name,OBJPROP_COLOR,clr);
//--- display in the foreground (false) or background (true)
   ObjectSetInteger(chart_ID,name,OBJPROP_BACK,back);
//--- enable (true) or disable (false) the mode of moving the label by mouse
   ObjectSetInteger(chart_ID,name,OBJPROP_SELECTABLE,selection);
   ObjectSetInteger(chart_ID,name,OBJPROP_SELECTED,selection);
//--- hide (true) or display (false) graphical object name in the object list
   ObjectSetInteger(chart_ID,name,OBJPROP_HIDDEN,hidden);
//--- set the priority for receiving the event of a mouse click in the chart
   ObjectSetInteger(chart_ID,name,OBJPROP_ZORDER,z_order);
//--- successful execution
   return(true);
  }
//+------------------------------------------------------------------+
//| Move the text label                                              |
//+------------------------------------------------------------------+
bool LabelMove(const long   chart_ID=0,   // chart's ID
               const string name="Label", // label name
               const int    x=0,          // X coordinate
               const int    y=0)          // Y coordinate
  {
//--- reset the error value
   ResetLastError();
//--- move the text label
   if(!ObjectSetInteger(chart_ID,name,OBJPROP_XDISTANCE,x))
     {
      return(false);
     }
   if(!ObjectSetInteger(chart_ID,name,OBJPROP_YDISTANCE,y))
     {
      return(false);
     }
//--- successful execution
   return(true);
  }
//+------------------------------------------------------------------+
//| Change corner of the chart for binding the label                 |
//+------------------------------------------------------------------+
bool LabelChangeCorner(const long             chart_ID=0,               // chart's ID
                       const string           name="Label",             // label name
                       const ENUM_BASE_CORNER corner=CORNER_LEFT_UPPER) // chart corner for anchoring
  {
//--- reset the error value
   ResetLastError();
//--- change anchor corner
   if(!ObjectSetInteger(chart_ID,name,OBJPROP_CORNER,corner))
     {
      return(false);
     }
//--- successful execution
   return(true);
  }
//+------------------------------------------------------------------+
//| Change the object text                                           |
//+------------------------------------------------------------------+
bool LabelTextChange(const long   chart_ID=0,   // chart's ID
                     const string name="Label", // object name
                     const string text="Text")  // text
  {
//--- reset the error value
   ResetLastError();
//--- change object text
   if(!ObjectSetString(chart_ID,name,OBJPROP_TEXT,text))
     {
      return(false);
     }
//--- successful execution
   return(true);
  }
//+------------------------------------------------------------------+
//| Delete a text label                                              |
//+------------------------------------------------------------------+
bool LabelDelete(const long   chart_ID=0,   // chart's ID
                 const string name="Label") // label name
  {
//--- reset the error value
   ResetLastError();
//--- delete the label
   if(!ObjectDelete(chart_ID,name))
     {
      return(false);
     }
//--- successful execution
   return(true);
  }



bool ButtonDelete(const long   chart_ID=0,    // chart's ID
                  const string name="Button") // button name
  {
//--- reset the error value
   ResetLastError();
//--- delete the button
   if(!ObjectDelete(chart_ID,name))
     {
      return(false);
     }
//--- successful execution
   return(true);
  }




bool EditCreate(const long             chart_ID=0,               // chart's ID
                const string           name="Edit",              // object name
                const int              sub_window=0,             // subwindow index
                const int              x=0,                      // X coordinate
                const int              y=0,                      // Y coordinate
                const int              width=50,                 // width
                const int              height=18,                // height
                const string           text="Text",              // text
                const string           font="Arial",             // font
                const int              font_size=10,             // font size
                const ENUM_ALIGN_MODE  align=ALIGN_CENTER,       // alignment type
                const bool             read_only=false,          // ability to edit
                const ENUM_BASE_CORNER corner=CORNER_LEFT_UPPER, // chart corner for anchoring
                const color            clr=clrBlack,             // text color
                const color            back_clr=clrWhite,        // background color
                const color            border_clr=clrNONE,       // border color
                const bool             back=false,               // in the background
                const bool             selection=false,          // highlight to move
                const bool             hidden=true,              // hidden in the object list
                const long             z_order=0)                // priority for mouse click
  {
//--- reset the error value
   ResetLastError();
//--- create edit field
   if(!ObjectCreate(chart_ID,name,OBJ_EDIT,sub_window,0,0))
     {
      return(false);
     }
//--- set object coordinates
   ObjectSetInteger(chart_ID,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(chart_ID,name,OBJPROP_YDISTANCE,y);
//--- set object size
   ObjectSetInteger(chart_ID,name,OBJPROP_XSIZE,width);
   ObjectSetInteger(chart_ID,name,OBJPROP_YSIZE,height);
//--- set the text
   ObjectSetString(chart_ID,name,OBJPROP_TEXT,text);
//--- set text font
   ObjectSetString(chart_ID,name,OBJPROP_FONT,font);
//--- set font size
   ObjectSetInteger(chart_ID,name,OBJPROP_FONTSIZE,font_size);
//--- set the type of text alignment in the object
   ObjectSetInteger(chart_ID,name,OBJPROP_ALIGN,align);
//--- enable (true) or cancel (false) read-only mode
   ObjectSetInteger(chart_ID,name,OBJPROP_READONLY,read_only);
//--- set the chart's corner, relative to which object coordinates are defined
   ObjectSetInteger(chart_ID,name,OBJPROP_CORNER,corner);
//--- set text color
   ObjectSetInteger(chart_ID,name,OBJPROP_COLOR,clr);
//--- set background color
   ObjectSetInteger(chart_ID,name,OBJPROP_BGCOLOR,back_clr);
//--- set border color
   ObjectSetInteger(chart_ID,name,OBJPROP_BORDER_COLOR,border_clr);
//--- display in the foreground (false) or background (true)
   ObjectSetInteger(chart_ID,name,OBJPROP_BACK,back);
//--- enable (true) or disable (false) the mode of moving the label by mouse
   ObjectSetInteger(chart_ID,name,OBJPROP_SELECTABLE,selection);
   ObjectSetInteger(chart_ID,name,OBJPROP_SELECTED,selection);
//--- hide (true) or display (false) graphical object name in the object list
   ObjectSetInteger(chart_ID,name,OBJPROP_HIDDEN,hidden);
//--- set the priority for receiving the event of a mouse click in the chart
   ObjectSetInteger(chart_ID,name,OBJPROP_ZORDER,z_order);
//--- successful execution
   return(true);
  }
//+------------------------------------------------------------------+
//| Move Edit object                                                 |
//+------------------------------------------------------------------+
bool EditMove(const long   chart_ID=0,  // chart's ID
              const string name="Edit", // object name
              const int    x=0,         // X coordinate
              const int    y=0)         // Y coordinate
  {
//--- reset the error value
   ResetLastError();
//--- move the object
   if(!ObjectSetInteger(chart_ID,name,OBJPROP_XDISTANCE,x))
     {
      return(false);
     }
   if(!ObjectSetInteger(chart_ID,name,OBJPROP_YDISTANCE,y))
     {
      return(false);
     }
//--- successful execution
   return(true);
  }
//+------------------------------------------------------------------+
//| Resize Edit object                                               |
//+------------------------------------------------------------------+
bool EditChangeSize(const long   chart_ID=0,  // chart's ID
                    const string name="Edit", // object name
                    const int    width=0,     // width
                    const int    height=0)    // height
  {
//--- reset the error value
   ResetLastError();
//--- change the object size
   if(!ObjectSetInteger(chart_ID,name,OBJPROP_XSIZE,width))
     {
      return(false);
     }
   if(!ObjectSetInteger(chart_ID,name,OBJPROP_YSIZE,height))
     {
      return(false);
     }
//--- successful execution
   return(true);
  }
//+------------------------------------------------------------------+
//| Change Edit object's text                                        |
//+------------------------------------------------------------------+
bool EditTextChange(const long   chart_ID=0,  // chart's ID
                    const string name="Edit", // object name
                    const string text="Text") // text
  {
//--- reset the error value
   ResetLastError();
//--- change object text
   if(!ObjectSetString(chart_ID,name,OBJPROP_TEXT,text))
     {
      return(false);
     }
//--- successful execution
   return(true);
  }
//+------------------------------------------------------------------+
//| Return Edit object text                                          |
//+------------------------------------------------------------------+
bool EditTextGet(string      &text,        // text
                 const long   chart_ID=0,  // chart's ID
                 const string name="Edit") // object name
  {
//--- reset the error value
   ResetLastError();
//--- get object text
   if(!ObjectGetString(chart_ID,name,OBJPROP_TEXT,0,text))
     {
      return(false);
     }
//--- successful execution
   return(true);
  }
//+------------------------------------------------------------------+
//| Delete Edit object                                               |
//+------------------------------------------------------------------+
bool EditDelete(const long   chart_ID=0,  // chart's ID
                const string name="Edit") // object name
  {
//--- reset the error value
   ResetLastError();
//--- delete the label
   if(!ObjectDelete(chart_ID,name))
     {
      return(false);
     }
//--- successful execution
   return(true);
  }



bool RectLabelCreate(const long             chart_ID=0,               // chart's ID
                     const string           name="RectLabel",         // label name
                     const int              sub_window=0,             // subwindow index
                     const int              x=0,                      // X coordinate
                     const int              y=0,                      // Y coordinate
                     const int              width=50,                 // width
                     const int              height=18,                // height
                     const color            back_clr=C'236,233,216',  // background color
                     const ENUM_BORDER_TYPE border=BORDER_SUNKEN,     // border type
                     const ENUM_BASE_CORNER corner=CORNER_LEFT_UPPER, // chart corner for anchoring
                     const color            clr=clrRed,               // flat border color (Flat)
                     const ENUM_LINE_STYLE  style=STYLE_SOLID,        // flat border style
                     const int              line_width=1,             // flat border width
                     const bool             back=false,               // in the background
                     const bool             selection=false,          // highlight to move
                     const bool             hidden=true,              // hidden in the object list
                     const long             z_order=0)                // priority for mouse click
  {
//--- reset the error value
   ResetLastError();
//--- create a rectangle label
   if(!ObjectCreate(chart_ID,name,OBJ_RECTANGLE_LABEL,sub_window,0,0))
     {
      return(false);
     }
//--- set label coordinates
   ObjectSetInteger(chart_ID,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(chart_ID,name,OBJPROP_YDISTANCE,y);
//--- set label size
   ObjectSetInteger(chart_ID,name,OBJPROP_XSIZE,width);
   ObjectSetInteger(chart_ID,name,OBJPROP_YSIZE,height);
//--- set background color
   ObjectSetInteger(chart_ID,name,OBJPROP_BGCOLOR,back_clr);
//--- set border type
   ObjectSetInteger(chart_ID,name,OBJPROP_BORDER_TYPE,border);
//--- set the chart's corner, relative to which point coordinates are defined
   ObjectSetInteger(chart_ID,name,OBJPROP_CORNER,corner);
//--- set flat border color (in Flat mode)
   ObjectSetInteger(chart_ID,name,OBJPROP_COLOR,clr);
//--- set flat border line style
   ObjectSetInteger(chart_ID,name,OBJPROP_STYLE,style);
//--- set flat border width
   ObjectSetInteger(chart_ID,name,OBJPROP_WIDTH,line_width);
//--- display in the foreground (false) or background (true)
   ObjectSetInteger(chart_ID,name,OBJPROP_BACK,back);
//--- enable (true) or disable (false) the mode of moving the label by mouse
   ObjectSetInteger(chart_ID,name,OBJPROP_SELECTABLE,selection);
   ObjectSetInteger(chart_ID,name,OBJPROP_SELECTED,selection);
//--- hide (true) or display (false) graphical object name in the object list
   ObjectSetInteger(chart_ID,name,OBJPROP_HIDDEN,hidden);
//--- set the priority for receiving the event of a mouse click in the chart
   ObjectSetInteger(chart_ID,name,OBJPROP_ZORDER,z_order);
//--- successful execution
   return(true);
  }
//+------------------------------------------------------------------+
//| Move rectangle label                                             |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Delete the rectangle label                                       |
//+------------------------------------------------------------------+
bool RectLabelDelete(const long   chart_ID=0,       // chart's ID
                     const string name="RectLabel") // label name
  {
//--- reset the error value
   ResetLastError();
//--- delete the label
   if(!ObjectDelete(chart_ID,name))
     {
      return(false);
     }
//--- successful execution
   return(true);
  }










bool IsTesting()
{
return MQLInfoInteger(MQL_TESTER);
}


bool IsDemo()
{
return AccountInfoInteger(ACCOUNT_TRADE_MODE) == ACCOUNT_TRADE_MODE_DEMO ;
}



double Bid()
{
return SymbolInfoDouble(_Symbol,SYMBOL_BID);
}
double Ask()
{
return SymbolInfoDouble(_Symbol,SYMBOL_ASK);
}





double OrderStopLoss()
{
return PositionGetDouble(POSITION_SL);
}
double OrderTakeProfit()
{
return PositionGetDouble(POSITION_TP);
}
string OrderSymbol()
{
return PositionGetString(POSITION_SYMBOL);
}
ulong OrderMagicNumber()
{
return PositionGetInteger(POSITION_MAGIC);
}

datetime OrderOpenTime()
{
return PositionGetInteger(POSITION_TIME);
}

double OrderLots()
{
return PositionGetDouble(POSITION_VOLUME); 
}

double OrderProfit()
{
return PositionGetDouble(POSITION_PROFIT); 
}


double OrderOpenPrice()
{
return PositionGetDouble(POSITION_PRICE_OPEN); 
}

int OrderType()
{
return PositionGetInteger(POSITION_TYPE);
}

ulong OrderTicket()
{
return PositionGetInteger(POSITION_TICKET);
}


double OrderSwap()
{
return PositionGetDouble(POSITION_SWAP); 
}
double OrderCommission()
{
return PositionGetDouble(POSITION_COMMISSION); 
}


int Hour()
{
MqlDateTime StrutturaTemporale;
TimeLocal(StrutturaTemporale);
return (StrutturaTemporale.hour);
}

int Minute()
{
MqlDateTime StrutturaTemporale;
TimeLocal(StrutturaTemporale);
return (StrutturaTemporale.min);
}


int DayOfWeek()
{
MqlDateTime StrutturaTemporale;
TimeLocal(StrutturaTemporale);
return (StrutturaTemporale.day_of_week);
}





bool IsTradeAllowed()
{
return MQLInfoInteger(MQL_TRADE_ALLOWED);
}

bool IsVisualMode()
{
return MQLInfoInteger(MQL_VISUAL_MODE);
}



double AccountEquity()
{
return AccountInfoDouble(ACCOUNT_EQUITY);
}

double AccountBalance()
{
return AccountInfoDouble(ACCOUNT_BALANCE);
}



string AccountName()
{
return AccountInfoString(ACCOUNT_NAME);
}


string AccountCurrency()
{
return AccountInfoString(ACCOUNT_CURRENCY);
}

string AccountServer()
{
return AccountInfoString(ACCOUNT_SERVER);
}


string WindowExpertName()
{
return MQLInfoString(MQL_PROGRAM_NAME);
}





double iatr(string Simbolo, ENUM_TIMEFRAMES AtrTimeframeInt,int AtrPeriodsInt, int Posizione)
{

double AtrArray[];

//proprieta
int AtrProprietis = iATR(_Symbol,AtrTimeframeInt,AtrPeriodsInt);
// Numero Di Posizione
if (CopyBuffer(AtrProprietis,0,Posizione,1,AtrArray) < 1)
{
   Sleep(5000);
   if (CopyBuffer(AtrProprietis,0,Posizione,1,AtrArray) < 1)
   return -1;
}

return AtrArray[0];
}



double ibands(int QualeBanda, int MomentoSegnale)
{
double BBArray[];

//proprieta
int BBProprietis = iBands(_Symbol,BollingerBandsTimeframe,BollingerBandsPeriod,0,BollingerBandsDeviations,BollingerBandsPrice);
// Numero Di Posizione
if (CopyBuffer(BBProprietis,QualeBanda,MomentoSegnale,1,BBArray) < 1)
{
   Sleep(5000);
   if (CopyBuffer(BBProprietis,QualeBanda,MomentoSegnale,1,BBArray) < 1)
   return -1;
}

return BBArray[0];
}




double iadx(int Posizione)
{
double adxArray[];

//proprieta
int AdxProprietis = iADX(_Symbol,AdxTimeframe,AdxPeriod);
// Numero Di Posizione
if (CopyBuffer(AdxProprietis,0,Posizione,1,adxArray) < 1)
{
   Sleep(5000);
   if (CopyBuffer(AdxProprietis,0,Posizione,1,adxArray) < 1)
   return -1;
}

return adxArray[0];
}




double imaFast(int Posizione)
{
double imaArray[];

//proprieta
int ImaProprietis = iMA(_Symbol,MaTimeframe,FastMaPeriod,0,MaMethod,MaPrice);
// Numero Di Posizione
if (CopyBuffer(ImaProprietis,0,Posizione,1,imaArray) < 1)
{
   Sleep(5000);
   if (CopyBuffer(ImaProprietis,0,Posizione,1,imaArray) < 1)
   return -1;
}
return imaArray[0];
}


double imaLow(int Posizione)
{
double imaArray[];

//proprieta
int ImaProprietis = iMA(_Symbol,MaTimeframe,SlowMaPeriod,0,MaMethod,MaPrice);
// Numero Di Posizione
if (CopyBuffer(ImaProprietis,0,Posizione,1,imaArray) < 1)
{
   Sleep(5000);
   if (CopyBuffer(ImaProprietis,0,Posizione,1,imaArray) < 1)
   return -1;
}

return imaArray[0];
}






void ObjectSetText(string nome, string valoretesto,color colore = clrNONE)
{
ObjectSetString(0,nome,OBJPROP_TEXT,valoretesto);
if (colore != clrNONE)
{
ObjectSetInteger(0,nome,OBJPROP_COLOR,colore);
}
}




double AccountFreeMarginCheck(string simbol,int tipoordine,double lotsizet)
{
ENUM_ORDER_TYPE tipor = (ENUM_ORDER_TYPE) tipoordine;

   double margin=EMPTY_VALUE;
//---
   if(!OrderCalcMargin(tipor,simbol,lotsizet, (tipor == ORDER_TYPE_BUY)?Ask():Bid(),margin))
      return(EMPTY_VALUE);
//---
   return(margin);
}

//+------------------------------------------------------------------+
//|         tabe marboot be EXPIRATION                               |
//+------------------------------------------------------------------+
bool CheckExpiration()
{
   datetime expiration = StringToTime(EXPIRATION_DATE); // تبدیل تاریخ به datetime
   datetime current = TimeCurrent(); // زمان فعلی
   return current > expiration; // اگر زمان فعلی از تاریخ انقضا گذشته باشد، true برمی‌گرداند
}








//+------------------------------------------------------------------+
//| NQ REX native MT5 dashboard                                      |
//+------------------------------------------------------------------+
color NQ_PURPLE = C'187,131,245';
color NQ_BLUE   = C'82,118,185';
color NQ_BG     = C'16,13,24';
color NQ_CARD   = C'10,8,16';
color NQ_BORDER = C'48,38,63';
color NQ_TEXT   = C'200,197,208';
color NQ_MUTED  = C'110,104,125';
color NQ_GREEN  = C'66,201,138';
color NQ_RED    = C'227,107,125';
color NQ_ORANGE = C'240,160,75';

#define NQ_PANEL_X 10
#define NQ_PANEL_Y 10
#define NQ_PANEL_W 400
#define NQ_PANEL_H 420
#define NQ_PAD 14
#define NQ_ROW_H 24
#define NQ_SECTION_GAP 10

void NQDeletePanelObjects()
{
   for(int i=ObjectsTotal(0,0,-1)-1; i>=0; i--)
   {
      string name=ObjectName(0,i,0,-1);
      if(StringFind(name,"NQ_")==0)
         ObjectDelete(0,name);
   }
}

bool NQCreateRect(string name,int x,int y,int w,int h,color bg,color border)
{
   if(ObjectFind(0,name)>=0) ObjectDelete(0,name);
   if(!ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,0,0,0)) return false;
   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,name,OBJPROP_COLOR,border);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,1);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,1);
   return true;
}

bool NQDrawRoundRect(string name,int x,int y,int w,int h,color bg,color border)
{
   if(!NQCreateRect(name,x,y,w,h,bg,border)) return false;
   NQCreateRect(name+"_CornerTL",x,y,2,2,bg,bg);
   NQCreateRect(name+"_CornerTR",x+w-2,y,2,2,bg,bg);
   NQCreateRect(name+"_CornerBL",x,y+h-2,2,2,bg,bg);
   NQCreateRect(name+"_CornerBR",x+w-2,y+h-2,2,2,bg,bg);
   return true;
}

bool NQCreateLabel(string name,int x,int y,string value,int size,color clr,bool bold=false)
{
   if(ObjectFind(0,name)>=0) ObjectDelete(0,name);
   if(!ObjectCreate(0,name,OBJ_LABEL,0,0,0)) return false;
   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,name,OBJPROP_TEXT,value);
   bool numericValueLabel =
      (StringFind(name,"NQ_Value")==0 ||
       StringFind(name,"NQ_PerfValue")==0 ||
       StringFind(name,"NQ_RiskMoneyValue")==0 ||
       StringFind(name,"NQ_RiskPercentValue")==0 ||
       StringFind(name,"NQ_AccountTradesValue")==0 ||
       StringFind(name,"NQ_AccountNetValue")==0 ||
       StringFind(name,"NQ_AccountWinRateValue")==0 ||
       StringFind(name,"NQ_AccountFactorValue")==0 ||
       StringFind(name,"NQ_AccountWinsValue")==0 ||
       StringFind(name,"NQ_AccountLossesValue")==0 ||
       StringFind(name,"NQ_ProfitBarValue")==0);
   string labelFont=(numericValueLabel && bold) ? "Consolas" : "Tahoma";
   int readableFontSize=size;
   if(numericValueLabel)
      readableFontSize+=(StringFind(name,"NQ_Account")==0 ? 1 : 2);
   ObjectSetString(0,name,OBJPROP_FONT,labelFont);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,readableFontSize);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   return true;
}

bool NQCreateRightLabel(string name,int x,int y,string value,int size,color clr,bool bold=false)
{
   if(!NQCreateLabel(name,x,y,value,size,clr,bold)) return false;
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_RIGHT_UPPER);
   return true;
}

// Measure each object's actual text with its assigned font and fit it inside
// the available box. The baseline is recalculated on every refresh so labels can
// grow again after a chart resize or zoom change.
void NQFitLabelToBox(string name,int preferredSize,int minimumSize,
                     int maximumWidth,int maximumHeight)
{
   if(ObjectFind(0,name)<0 || maximumWidth<=0 || maximumHeight<=0) return;

   string value=ObjectGetString(0,name,OBJPROP_TEXT);
   string font=ObjectGetString(0,name,OBJPROP_FONT);
   if(StringLen(value)==0 || font=="") return;

   minimumSize=MathMax(5,minimumSize);
   int selectedSize=MathMax(minimumSize,preferredSize);
   bool measured=false;
   for(int candidate=selectedSize;candidate>=minimumSize;candidate--)
   {
      if(!TextSetFont(font,candidate,FW_BOLD)) continue;
      uint measuredWidth=0,measuredHeight=0;
      if(!TextGetSize(value,measuredWidth,measuredHeight)) break;
      measured=true;
      if((int)measuredWidth<=maximumWidth && (int)measuredHeight<=maximumHeight)
      {
         selectedSize=candidate;
         break;
      }
      selectedSize=candidate-1;
   }
   if(!measured) selectedSize=minimumSize;
   selectedSize=MathMax(minimumSize,selectedSize);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,selectedSize);
}

bool NQCreateCenterTopLabel(string name,int centerX,int topY,string value,
                             int size,color clr,bool bold=false)
{
   if(!NQCreateLabel(name,centerX,topY,value,size,clr,bold)) return false;
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_UPPER);
   return true;
}

// Fit all dashboard text to the actual card dimensions, including dynamic values.
void NQFitPanelText()
{
   if(ObjectFind(0,"NQ_Main")<0) return;
   int panelW=(int)ObjectGetInteger(0,"NQ_Main",OBJPROP_XSIZE);
   int shortH=MathMax(8,NQScaleY(14));

   NQFitLabelToBox("NQ_Brand",NQScaleFont(10),5,NQScaleX(105),NQScaleY(22));
   NQFitLabelToBox("NQ_Active",NQScaleFont(8),5,NQScaleX(92),NQScaleY(20));
   NQFitLabelToBox("NQ_Subtitle",NQScaleFont(7),5,panelW-NQScaleX(40),shortH);
   NQFitLabelToBox("NQ_SymbolLabel",NQScaleFont(5),5,NQScaleX(90),shortH);
   NQFitLabelToBox("NQ_Symbol",NQScaleFont(6),5,panelW-NQScaleX(135),shortH);

   int cardW=(int)ObjectGetInteger(0,"NQ_CardBalance",OBJPROP_XSIZE);
   int cardH=(int)ObjectGetInteger(0,"NQ_CardBalance",OBJPROP_YSIZE);
   int cardTextW=MathMax(1,cardW-NQScaleX(10));
   string cardValues[4]={"NQ_ValueBalance","NQ_ValueEquity","NQ_ValueSpread","NQ_ValueLots"};
   for(int i=0;i<4;i++)
   {
      NQFitLabelToBox("NQ_Title"+IntegerToString(i),NQScaleFont(6),5,cardTextW,shortH);
      NQFitLabelToBox(cardValues[i],NQScaleFont(9),5,cardTextW,
                      MathMax(8,cardH-NQScaleY(28)));
   }

   int perfW=(int)ObjectGetInteger(0,"NQ_PerformanceCard",OBJPROP_XSIZE);
   int monitorW=(int)ObjectGetInteger(0,"NQ_MonitorCard",OBJPROP_XSIZE);
   int rowTextW=MathMax(1,(perfW-NQScaleX(34))/2);
   int monitorTextW=MathMax(1,(monitorW-NQScaleX(34))/2);
   NQFitLabelToBox("NQ_PerformanceTitle",NQScaleFont(6),5,perfW-NQScaleX(20),shortH);
   NQFitLabelToBox("NQ_MonitorTitle",NQScaleFont(6),5,monitorW-NQScaleX(20),shortH);

   string perfLabels[7]={"NQ_PerfLabel1","NQ_PerfLabel2","NQ_PerfLabel3","NQ_PerfLabel4",
                         "NQ_PerfLabel5","NQ_PerfLabel6","NQ_PerfLabel7"};
   string perfValues[7]={"NQ_PerfValue1","NQ_PerfValue2","NQ_PerfValue3","NQ_PerfValue4",
                         "NQ_PerfValue5","NQ_PerfValue6","NQ_PerfValue7"};
   for(int i=0;i<7;i++)
   {
      NQFitLabelToBox(perfLabels[i],NQScaleFont(5),5,rowTextW,shortH);
      NQFitLabelToBox(perfValues[i],NQScaleFont(7),5,rowTextW,shortH);
   }

   string monitorLabels[4]={"NQ_MonitorLabel1","NQ_MonitorLabel2","NQ_MonitorLabel3","NQ_MonitorLabel4"};
   string monitorValues[4]={"NQ_MonitorValue1","NQ_MonitorValue2","NQ_MonitorValue3","NQ_MonitorValue4"};
   for(int i=0;i<4;i++)
   {
      NQFitLabelToBox(monitorLabels[i],NQScaleFont(5),5,monitorTextW,shortH);
      NQFitLabelToBox(monitorValues[i],NQScaleFont(6),5,monitorTextW,shortH);
   }

   NQFitLabelToBox("NQ_ProfitBarLabel",NQScaleFont(5),5,perfW/2,shortH);
   NQFitLabelToBox("NQ_ProfitBarValue",NQScaleFont(6),5,perfW/2,shortH);
   NQFitLabelToBox("NQ_RiskMoneyLabel",NQScaleFont(5),5,monitorTextW,shortH);
   NQFitLabelToBox("NQ_RiskMoneyValue",NQScaleFont(7),5,monitorTextW,shortH);
   NQFitLabelToBox("NQ_RiskPercentLabel",NQScaleFont(5),5,monitorTextW,shortH);
   NQFitLabelToBox("NQ_RiskPercentValue",NQScaleFont(7),5,monitorTextW,shortH);
   NQFitLabelToBox("NQ_RiskBarLabel",NQScaleFont(5),5,monitorW/2,shortH);

   int accountW=(int)ObjectGetInteger(0,"NQ_AccountPerformanceCard",OBJPROP_XSIZE);
   int accountColW=MathMax(1,accountW/3-NQScaleX(8));
   NQFitLabelToBox("NQ_AccountPerformanceTitle",NQScaleFont(6),5,accountW-NQScaleX(20),shortH);
   string accountLabels[6]={"NQ_AccountTradesLabel","NQ_AccountNetLabel","NQ_AccountWinRateLabel",
                            "NQ_AccountFactorLabel","NQ_AccountWinsLabel","NQ_AccountLossesLabel"};
   string accountValues[6]={"NQ_AccountTradesValue","NQ_AccountNetValue","NQ_AccountWinRateValue",
                            "NQ_AccountFactorValue","NQ_AccountWinsValue","NQ_AccountLossesValue"};
   for(int i=0;i<6;i++)
   {
      NQFitLabelToBox(accountLabels[i],NQScaleFont(5),5,accountColW,shortH);
      NQFitLabelToBox(accountValues[i],NQScaleFont(7),5,accountColW,MathMax(8,NQScaleY(16)));
   }

   NQFitLabelToBox("MG_CARD_TITLE",NQScaleFont(6),5,NQScaleX(180),shortH);
   NQFitLabelToBox("MG_INCREMENT_LABEL",NQScaleFont(5),5,NQScaleX(190),shortH);
    NQFitLabelToBox("MG_STARTLOT_LABEL",NQScaleFont(5),5,NQScaleX(100),shortH);
   string buttons[6]={"NQ_Play","NQ_Pause","NQ_CloseAll",
                      "MG_START_BUY","MG_START_SELL","MG_CLOSE_GRID"};
   for(int i=0;i<6;i++)
   {
      if(ObjectFind(0,buttons[i])<0) continue;
      int buttonW=(int)ObjectGetInteger(0,buttons[i],OBJPROP_XSIZE);
      int buttonH=(int)ObjectGetInteger(0,buttons[i],OBJPROP_YSIZE);
      int preferred=(StringFind(buttons[i],"MG_")==0 ? NQScaleFont(6) : NQScaleFont(7));
      NQFitLabelToBox(buttons[i],preferred,5,
                      MathMax(1,buttonW-NQScaleX(10)),MathMax(1,buttonH-NQScaleY(6)));
   }
   NQFitLabelToBox("NQ_FooterCaption",NQScaleFont(6),5,panelW*2/3,shortH);
   NQFitLabelToBox("NQ_Version",NQScaleFont(6),5,panelW/3,shortH);
}

bool NQCreateButton(string name,int x,int y,int w,int h,string caption,
                     color textColor,color backColor,color borderColor,int size)
{
   if(ObjectFind(0,name)>=0) ObjectDelete(0,name);
   if(ObjectFind(0,name+"_Caption")>=0)
      ObjectDelete(0,name+"_Caption");

   // One native button remains the full-width clickable surface.
   if(!ObjectCreate(0,name,OBJ_BUTTON,0,0,0))
      return false;

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetString(0,name,OBJPROP_TEXT,caption);
   ObjectSetString(0,name,OBJPROP_FONT,"Tahoma");
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,name,OBJPROP_COLOR,textColor);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,backColor);
   ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,borderColor);
   ObjectSetInteger(0,name,OBJPROP_STATE,false);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,true);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   // Keep every native control above decorative panel objects so its entire
   // rectangle receives clicks, not only the unobstructed edge.
   ObjectSetInteger(0,name,OBJPROP_ZORDER,1000);
   return true;
}

// Responsive dashboard scaling. NQREX layout canvas: 420 x 516, mapped to Open's 320 x 424 base.
double NQPanelScaleX=1.0;
double NQPanelScaleY=1.0;
double NQPanelEffectiveScale=1.0;
double NQPanelFontScale=1.0;

int NQScaleX(int value)
{
   // Panel width already includes NQPanelZoom; do not apply zoom twice.
   return (int)MathRound((double)value*NQPanelScaleX);
}

int NQScaleY(int value)
{
   // Panel height already includes the shared effective scale.
   return (int)MathRound((double)value*NQPanelScaleY);
}

int NQScaleFont(int value)
{
   // 6 is the dashboard's default/base font size. Other text roles retain
   // their proportional size relative to this baseline during DPI and zoom scaling.
   int readableBase=MathMax(5,value);
   double roleScale=(double)readableBase/(double)NQ_BASE_FONT_SIZE;
   return (int)MathMax(5,MathRound((double)NQ_BASE_FONT_SIZE*roleScale*NQPanelFontScale));
}

double NQCalculateAutoScale()
{
   // MT5 exposes the terminal display DPI. Convert the 96-DPI design baseline
   // to physical pixels once, then fit that DPI-scaled panel into the chart.
   int dpi=(int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi<=0) dpi=96;

   NQPanelDpiScale=(double)dpi/96.0;
   NQPanelDpiScale=MathMax(0.75,MathMin(2.0,NQPanelDpiScale));

   long chartWidth=0,chartHeight=0;
   if(!ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0,chartWidth) || chartWidth<=0)
      chartWidth=440;
   if(!ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0,chartHeight) || chartHeight<=0)
      chartHeight=840;

   // Keep fit independent of the current zoom so zooming out is never cancelled.
   const double referenceZoom=0.95;
   // Fit the expanded 320 x 504 dashboard canvas while retaining DPI detection.
   double referenceWidth=320.0*referenceZoom*NQPanelDpiScale;
   double referenceHeight=504.0*referenceZoom*NQPanelDpiScale;
   double widthFit=(double)MathMax(1,(int)chartWidth-20)/referenceWidth;
   double heightFit=(double)MathMax(1,(int)chartHeight-20)/referenceHeight;
   double scale=MathMin(1.0,MathMin(widthFit,heightFit));
   scale=MathMax(0.35,scale);

   NQPanelLastDPI=dpi;
   NQPanelLastChartWidth=(int)chartWidth;
   NQPanelLastChartHeight=(int)chartHeight;
   return scale;
}

void NQRefreshAutoLayout()
{
   if(!ShowPanel || SiamoInTestOscuro) return;

   int dpi=(int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   long chartWidth=0,chartHeight=0;
   ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0,chartWidth);
   ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0,chartHeight);
   if(dpi<=0) dpi=96;

   bool environmentChanged=(dpi!=NQPanelLastDPI ||
      (int)chartWidth!=NQPanelLastChartWidth ||
      (int)chartHeight!=NQPanelLastChartHeight);
   if(!environmentChanged) return;

   double previousDpiScale=NQPanelDpiScale;
   double nextScale=NQCalculateAutoScale();
   if(ObjectFind(0,"NQ_Main")<0 ||
      MathAbs(nextScale-NQPanelAutoScale)>0.005 ||
      MathAbs(NQPanelDpiScale-previousDpiScale)>0.005)
   {
      NQPanelAutoScale=nextScale;
      NQPanelForceRefresh=true;
      NQCreatePanel();
      NQUpdatePanel();
      ChartRedraw(0);
   }
}

// Match Kia64v4's native Unicode pause indicator instead of drawing two rectangles.
void NQUpdatePauseStatusGlyph(bool visible,int rightEdge,int textWidth,
                              int y,color glyphColor)
{
   ObjectDelete(0,"NQ_StatusPauseGlyph_Bar1");
   ObjectDelete(0,"NQ_StatusPauseGlyph_Bar2");

   if(!visible)
   {
      ObjectDelete(0,"NQ_StatusPauseGlyph");
      return;
   }

   int textGap=MathMax(3,NQScaleX(3));

   // Measure the exact PAUSED caption with the same font and size used by NQ_Active.
   // A fixed character-width estimate can place the glyph over the word on some DPI settings.
   int measuredTextWidth=textWidth;
   int statusFontSize=NQScaleFont(8);
   if(TextSetFont("Tahoma",statusFontSize,0))
   {
      uint actualTextWidth=0,actualTextHeight=0;
      if(TextGetSize("PAUSED",actualTextWidth,actualTextHeight) && actualTextWidth>0)
         measuredTextWidth=(int)actualTextWidth;
   }

   // Measure the pause glyph in its own font instead of assuming a fixed width.
   int glyphFontSize=NQScaleFont(9);
   int glyphWidth=MathMax(6,NQScaleX(8));
   if(TextSetFont("Segoe UI Symbol",glyphFontSize,0))
   {
      uint actualGlyphWidth=0,actualGlyphHeight=0;
      if(TextGetSize("Ⅱ",actualGlyphWidth,actualGlyphHeight) && actualGlyphWidth>0)
         glyphWidth=(int)actualGlyphWidth;
   }

   int glyphLeft=rightEdge-measuredTextWidth-textGap-glyphWidth;
   if(ObjectFind(0,"NQ_StatusPauseGlyph")<0)
      NQCreateLabel("NQ_StatusPauseGlyph",glyphLeft,y,"Ⅱ",
                    NQScaleFont(9),glyphColor,true);
   else
   {
      ObjectSetInteger(0,"NQ_StatusPauseGlyph",OBJPROP_XDISTANCE,glyphLeft);
      ObjectSetInteger(0,"NQ_StatusPauseGlyph",OBJPROP_YDISTANCE,y);
      ObjectSetString(0,"NQ_StatusPauseGlyph",OBJPROP_TEXT,"Ⅱ");
      ObjectSetInteger(0,"NQ_StatusPauseGlyph",OBJPROP_COLOR,glyphColor);
      ObjectSetInteger(0,"NQ_StatusPauseGlyph",OBJPROP_FONTSIZE,NQScaleFont(9));
   }
   ObjectSetString(0,"NQ_StatusPauseGlyph",OBJPROP_FONT,"Segoe UI Symbol");
   ObjectSetInteger(0,"NQ_StatusPauseGlyph",OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
}

// Aggregate all closed account positions from the available MT5 deal history.
// Partial closes are grouped by DEAL_POSITION_ID and counted as one trade.
struct NQAccountPositionStat
{
   ulong positionId;
   double netResult;
   bool isClosed;
};

void NQGetAccountHistoryStats(int &trades,double &netPL,double &winRate,
                              double &profitFactor,int &wins,int &losses)
{
   trades=0;
   netPL=0.0;
   winRate=0.0;
   profitFactor=0.0;
   wins=0;
   losses=0;

   if(!HistorySelect(0,TimeCurrent()))
      return;

   static int cachedHistoryDeals=-1;
   static int cachedTrades=0, cachedWins=0, cachedLosses=0;
   static double cachedNetPL=0.0, cachedWinRate=0.0, cachedProfitFactor=0.0;
   int totalDeals=HistoryDealsTotal();
   if(totalDeals==cachedHistoryDeals)
   {
      trades=cachedTrades;
      netPL=cachedNetPL;
      winRate=cachedWinRate;
      profitFactor=cachedProfitFactor;
      wins=cachedWins;
      losses=cachedLosses;
      return;
   }

   NQAccountPositionStat positions[];
   int positionCount=0;

   for(int d=0;d<HistoryDealsTotal();d++)
   {
      ulong deal=HistoryDealGetTicket(d);
      if(deal==0) continue;

      long dealType=HistoryDealGetInteger(deal,DEAL_TYPE);
      if(dealType!=DEAL_TYPE_BUY && dealType!=DEAL_TYPE_SELL)
         continue;

      ulong positionId=(ulong)HistoryDealGetInteger(deal,DEAL_POSITION_ID);
      if(positionId==0) continue;

      int index=-1;
      for(int p=0;p<positionCount;p++)
      {
         if(positions[p].positionId==positionId)
         {
            index=p;
            break;
         }
      }

      if(index<0)
      {
         index=positionCount;
         positionCount++;
         ArrayResize(positions,positionCount);
         positions[index].positionId=positionId;
         positions[index].netResult=0.0;
         positions[index].isClosed=false;
      }

      positions[index].netResult+=HistoryDealGetDouble(deal,DEAL_PROFIT)
                                 +HistoryDealGetDouble(deal,DEAL_SWAP)
                                 +HistoryDealGetDouble(deal,DEAL_COMMISSION)
                                 +HistoryDealGetDouble(deal,DEAL_FEE);

      long entry=HistoryDealGetInteger(deal,DEAL_ENTRY);
      if(entry==DEAL_ENTRY_OUT || entry==DEAL_ENTRY_OUT_BY || entry==DEAL_ENTRY_INOUT)
         positions[index].isClosed=true;
   }

   // A partial close is not a completed trade while the position remains open.
   for(int p=0;p<positionCount;p++)
   {
      for(int pos=0;pos<PositionsTotal();pos++)
      {
         ulong ticket=PositionGetTicket(pos);
         if(ticket==0) continue;
         if((ulong)PositionGetInteger(POSITION_IDENTIFIER)==positions[p].positionId)
         {
            positions[p].isClosed=false;
            break;
         }
      }
   }

   double grossProfit=0.0;
   double grossLoss=0.0;

   for(int p=0;p<positionCount;p++)
   {
      if(!positions[p].isClosed) continue;

      double result=positions[p].netResult;
      trades++;
      netPL+=result;

      if(result>0.0)
      {
         wins++;
         grossProfit+=result;
      }
      else if(result<0.0)
      {
         losses++;
         grossLoss+=MathAbs(result);
      }
   }

   if(trades>0)
      winRate=100.0*(double)wins/(double)trades;

   if(grossLoss>0.0)
      profitFactor=grossProfit/grossLoss;
   else if(grossProfit>0.0)
      profitFactor=-1.0; // Displayed as infinity when there are no losing trades.

   cachedHistoryDeals=totalDeals;
   cachedTrades=trades;
   cachedNetPL=netPL;
   cachedWinRate=winRate;
   cachedProfitFactor=profitFactor;
   cachedWins=wins;
   cachedLosses=losses;
}

void NQGetEAHistoryStats(int &trades,double &winRate,double &profitFactor,
                           int &wins,int &losses)
{
   trades=0;
   winRate=0.0;
   profitFactor=0.0;
   wins=0;
   losses=0;

   if(!HistorySelect(0,TimeCurrent()))
      return;

   static int cachedHistoryDeals=-1;
   static int cachedTrades=0, cachedWins=0, cachedLosses=0;
   static double cachedWinRate=0.0, cachedProfitFactor=0.0;
   int totalDeals=HistoryDealsTotal();
   if(totalDeals==cachedHistoryDeals)
   {
      trades=cachedTrades;
      winRate=cachedWinRate;
      profitFactor=cachedProfitFactor;
      wins=cachedWins;
      losses=cachedLosses;
      return;
   }

   NQAccountPositionStat positions[];
   int positionCount=0;

   for(int d=0;d<totalDeals;d++)
   {
      ulong deal=HistoryDealGetTicket(d);
      if(deal==0) continue;
      if(HistoryDealGetInteger(deal,DEAL_MAGIC)!=MagicNumber) continue;
      if(HistoryDealGetString(deal,DEAL_SYMBOL)!=_Symbol) continue;

      long dealType=HistoryDealGetInteger(deal,DEAL_TYPE);
      if(dealType!=DEAL_TYPE_BUY && dealType!=DEAL_TYPE_SELL)
         continue;

      ulong positionId=(ulong)HistoryDealGetInteger(deal,DEAL_POSITION_ID);
      if(positionId==0) continue;

      int index=-1;
      for(int p=0;p<positionCount;p++)
      {
         if(positions[p].positionId==positionId)
         {
            index=p;
            break;
         }
      }

      if(index<0)
      {
         index=positionCount;
         positionCount++;
         ArrayResize(positions,positionCount);
         positions[index].positionId=positionId;
         positions[index].netResult=0.0;
         positions[index].isClosed=false;
      }

      positions[index].netResult+=HistoryDealGetDouble(deal,DEAL_PROFIT)
                                 +HistoryDealGetDouble(deal,DEAL_SWAP)
                                 +HistoryDealGetDouble(deal,DEAL_COMMISSION)
                                 +HistoryDealGetDouble(deal,DEAL_FEE);

      long entry=HistoryDealGetInteger(deal,DEAL_ENTRY);
      if(entry==DEAL_ENTRY_OUT || entry==DEAL_ENTRY_OUT_BY || entry==DEAL_ENTRY_INOUT)
         positions[index].isClosed=true;
   }

   // Exclude any position that still has an open remainder.
   for(int p=0;p<positionCount;p++)
   {
      for(int pos=0;pos<PositionsTotal();pos++)
      {
         ulong ticket=PositionGetTicket(pos);
         if(ticket==0) continue;
         if((ulong)PositionGetInteger(POSITION_IDENTIFIER)==positions[p].positionId)
         {
            positions[p].isClosed=false;
            break;
         }
      }
   }

   double grossProfit=0.0;
   double grossLoss=0.0;
   for(int p=0;p<positionCount;p++)
   {
      if(!positions[p].isClosed) continue;
      double result=positions[p].netResult;
      trades++;
      if(result>0.0)
      {
         wins++;
         grossProfit+=result;
      }
      else if(result<0.0)
      {
         losses++;
         grossLoss+=MathAbs(result);
      }
   }

   if(trades>0)
      winRate=100.0*(double)wins/(double)trades;
   if(grossLoss>0.0)
      profitFactor=grossProfit/grossLoss;
   else if(grossProfit>0.0)
      profitFactor=-1.0;

   cachedHistoryDeals=totalDeals;
   cachedTrades=trades;
   cachedWinRate=winRate;
   cachedProfitFactor=profitFactor;
   cachedWins=wins;
   cachedLosses=losses;
}

// Keep the three header controls centered in the free space between the brand and status.
// Recalculate both axes so status-width changes never push buttons into neighboring elements.
void NQREXPositionHeaderZoomControls()
{
   if(ObjectFind(0,"NQ_Brand")<0 || ObjectFind(0,"NQ_Active")<0 ||
      ObjectFind(0,"NQ_ZoomIn")<0 || ObjectFind(0,"NQ_ZoomOut")<0 ||
      ObjectFind(0,"NQ_Minimize")<0)
      return;

   int brandLeft=(int)ObjectGetInteger(0,"NQ_Brand",OBJPROP_XDISTANCE);
   int brandWidth=(int)ObjectGetInteger(0,"NQ_Brand",OBJPROP_XSIZE);
   int activeRight=(int)ObjectGetInteger(0,"NQ_Active",OBJPROP_XDISTANCE);
   int activeWidth=(int)ObjectGetInteger(0,"NQ_Active",OBJPROP_XSIZE);

   int sideGap=MathMax(1,NQScaleX(6));
   int gapLeft=brandLeft+brandWidth+sideGap;
   int gapRight=activeRight-activeWidth-sideGap;
   int gapWidth=gapRight-gapLeft;
   int buttonGap=MathMax(1,NQScaleX(4));
   if(gapWidth<=2*buttonGap) return;

   int maxButtonWidth=(gapWidth-2*buttonGap)/3;
   if(maxButtonWidth<1) return;

   int buttonWidth=(int)MathMin(NQScaleX(36),maxButtonWidth);
   int minimizeWidth=(int)MathMin(NQScaleX(28),maxButtonWidth);
   int controlsWidth=(2*buttonWidth)+minimizeWidth+(2*buttonGap);
   int controlsLeft=gapLeft+(gapWidth-controlsWidth)/2;

   ObjectSetInteger(0,"NQ_ZoomOut",OBJPROP_XSIZE,buttonWidth);
   ObjectSetInteger(0,"NQ_ZoomIn",OBJPROP_XSIZE,buttonWidth);
   ObjectSetInteger(0,"NQ_Minimize",OBJPROP_XSIZE,minimizeWidth);
   ObjectSetInteger(0,"NQ_ZoomOut",OBJPROP_XDISTANCE,controlsLeft);
   ObjectSetInteger(0,"NQ_ZoomIn",OBJPROP_XDISTANCE,controlsLeft+buttonWidth+buttonGap);
   ObjectSetInteger(0,"NQ_Minimize",OBJPROP_XDISTANCE,
                    controlsLeft+2*buttonWidth+2*buttonGap);

   int brandY=(int)ObjectGetInteger(0,"NQ_Brand",OBJPROP_YDISTANCE);
   int activeY=(int)ObjectGetInteger(0,"NQ_Active",OBJPROP_YDISTANCE);
   int buttonHeight=(int)ObjectGetInteger(0,"NQ_ZoomIn",OBJPROP_YSIZE);
   int labelCenterY=(brandY+activeY)/2+NQScaleY(5);
   int controlsY=labelCenterY-buttonHeight/2;
   ObjectSetInteger(0,"NQ_ZoomOut",OBJPROP_YDISTANCE,controlsY);
   ObjectSetInteger(0,"NQ_ZoomIn",OBJPROP_YDISTANCE,controlsY);
   ObjectSetInteger(0,"NQ_Minimize",OBJPROP_YDISTANCE,controlsY);

   if(ObjectFind(0,"NQ_MinimizeGlyph")>=0)
   {
      int minimizeX=(int)ObjectGetInteger(0,"NQ_Minimize",OBJPROP_XDISTANCE);
      int minimizeY=(int)ObjectGetInteger(0,"NQ_Minimize",OBJPROP_YDISTANCE);
      int minimizeW=(int)ObjectGetInteger(0,"NQ_Minimize",OBJPROP_XSIZE);
      int minimizeH=(int)ObjectGetInteger(0,"NQ_Minimize",OBJPROP_YSIZE);
      ObjectSetInteger(0,"NQ_MinimizeGlyph",OBJPROP_XDISTANCE,minimizeX+minimizeW/2);
      ObjectSetInteger(0,"NQ_MinimizeGlyph",OBJPROP_YDISTANCE,minimizeY+minimizeH/2);
      ObjectSetString(0,"NQ_MinimizeGlyph",OBJPROP_TEXT,NQPanelMinimized?"□":"−");
   }
}

void NQREXUpdateControlHeader()
{
   if(ObjectFind(0,"NQ_Active")<0) return;
   NQREX_RUN_STATE state=NQREXGetRunState();
   bool outsideTradingHours=(EnableOrari && !Hour_trade_allowed(coefstart,coefstop));
   string status="● ACTIVE";
   color statusColor=NQ_GREEN;
   if(state==NQREX_MONEY_LOCK || state==NQREX_PERCENT_LOCK)
   {
      status="● LOCKED";
      statusColor=NQ_RED;
   }
   bool paused=(state==NQREX_MANUAL_PAUSE || state==NQREX_DAILY_PROFIT_PAUSE || outsideTradingHours);
   if(paused)
   {
      status="PAUSED";
      statusColor=NQ_ORANGE;
   }
   // Keep the pause mark and status in one right-aligned header label.
   // This avoids a separately positioned glyph drifting away from PAUSED.
   if(paused)
      status="||  PAUSED";
   ObjectSetString(0,"NQ_Active",OBJPROP_TEXT,status);
   ObjectSetString(0,"NQ_Active",OBJPROP_FONT,"Tahoma");
   ObjectSetInteger(0,"NQ_Active",OBJPROP_COLOR,statusColor);
   NQREXPositionHeaderZoomControls();
}

void NQCreatePanel()
{
   // Match Open's base canvas and use one shared effective scale for both dimensions.
   double requestedScale=NQPanelZoom*NQPanelDpiScale*NQPanelAutoScale;
   NQPanelEffectiveScale=MathMax(0.90,MathMin(2.40,requestedScale));
   // Position offsets follow the same DPI, AutoScale and Zoom factor as the panel.
   // At the default 0.95 scale, both defaults preserve the original 10 px origin.
   int px=(int)MathRound(LeftDistance*(NQPanelEffectiveScale/0.95));
   int py=(int)MathRound(TopDistance*(NQPanelEffectiveScale/0.95));
   int panelW=(int)MathRound(320.0*NQPanelEffectiveScale);
   int panelH=(int)MathRound(504.0*NQPanelEffectiveScale);

   // Preserve the original layout scale exactly; only the panel background grows.
   // Existing labels/cards retain their prior coordinates and vertical sizing.
   NQPanelScaleX=(double)panelW/420.0;
   NQPanelScaleY=(double)MathRound(424.0*NQPanelEffectiveScale)/516.0;
   // Match font scaling to the tighter of the two mapped layout axes.
   // This keeps text proportional to the actual available card/row dimensions.
   NQPanelFontScale=MathMin(NQPanelScaleX,NQPanelScaleY);

   NQCreateRect("NQ_Main",px,py,panelW,panelH,NQ_BG,NQ_BORDER);

   // Header: Open-inspired accent, brand, centered zoom controls and run status.
   NQCreateRect("NQ_HeaderAccent",px+NQScaleX(20),py+NQScaleY(17),
                NQScaleX(3),NQScaleY(16),NQ_PURPLE,NQ_PURPLE);
   ObjectSetInteger(0,"NQ_HeaderAccent",OBJPROP_ZORDER,2);
   NQCreateLabel("NQ_Brand",px+NQScaleX(28),py+NQScaleY(20),
                 "NQ REX",NQScaleFont(10),NQ_PURPLE,true);
   ObjectSetString(0,"NQ_Brand",OBJPROP_FONT,"Tahoma Bold");

   // Equal vertical alignment; the positioning helper applies the final horizontal spacing.
   int headerButtonW=NQScaleX(36);
   int headerMinimizeW=NQScaleX(28);
   int headerButtonH=NQScaleY(18);
   int headerButtonY=py+NQScaleY(16);
   NQCreateButton("NQ_ZoomOut",px+NQScaleX(180),headerButtonY,
                  headerButtonW,headerButtonH,"🔍−",
                  NQ_TEXT,C'48,43,62',C'104,88,133',NQScaleFont(8));
   ObjectSetString(0,"NQ_ZoomOut",OBJPROP_FONT,"Segoe UI Symbol");
   NQCreateButton("NQ_ZoomIn",px+NQScaleX(210),headerButtonY,
                  headerButtonW,headerButtonH,"🔍+",
                  NQ_TEXT,C'48,43,62',C'104,88,133',NQScaleFont(8));
   ObjectSetString(0,"NQ_ZoomIn",OBJPROP_FONT,"Segoe UI Symbol");
   NQCreateButton("NQ_Minimize",px+NQScaleX(240),headerButtonY,
                  headerMinimizeW,headerButtonH,"",
                  NQ_TEXT,C'48,43,62',C'104,88,133',NQScaleFont(8));
   if(NQCreateLabel("NQ_MinimizeGlyph",0,0,NQPanelMinimized?"□":"−",
                    NQScaleFont(8),NQ_TEXT,false))
   {
      ObjectSetString(0,"NQ_MinimizeGlyph",OBJPROP_FONT,"Segoe UI Symbol");
      ObjectSetInteger(0,"NQ_MinimizeGlyph",OBJPROP_ANCHOR,ANCHOR_CENTER);
      ObjectSetInteger(0,"NQ_MinimizeGlyph",OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,"NQ_MinimizeGlyph",OBJPROP_BACK,false);
      ObjectSetInteger(0,"NQ_MinimizeGlyph",OBJPROP_ZORDER,999);
   }
   NQCreateRightLabel("NQ_Active",px+NQScaleX(420),py+NQScaleY(20),
                      "● ACTIVE",NQScaleFont(8),NQ_GREEN,true);
   NQREXUpdateControlHeader();
   NQCreateRect("NQ_Div1",px+NQScaleX(20),py+NQScaleY(58),NQScaleX(400),MathMax(1,NQScaleY(1)),NQ_BORDER,NQ_BORDER);

   // Symbol / timeframe row
   NQCreateLabel("NQ_SymbolLabel",px+NQScaleX(20),py+NQScaleY(68),"SYMBOL / TF",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("NQ_Symbol",px+NQScaleX(420),py+NQScaleY(68),_Symbol+"  |  "+EnumToString(_Period),NQScaleFont(6),NQ_TEXT,true);
   NQCreateRect("NQ_Div2",px+NQScaleX(20),py+NQScaleY(88),NQScaleX(400),MathMax(1,NQScaleY(1)),NQ_BORDER,NQ_BORDER);

   if(NQPanelMinimized)
   {
#ifdef NQREX_MANUAL_GRID_ENABLED
      MG_DeletePanelControls();
#endif
      // Preserve the complete header and symbol/timeframe row when collapsed.
      ObjectSetInteger(0,"NQ_Main",OBJPROP_YSIZE,NQScaleY(98));
      ObjectSetString(0,"NQ_MinimizeGlyph",OBJPROP_TEXT,"□");
      return;
   }

   // Four equal statistic cards; Today P/L remains in EA Performance below.
   int cardY = py+NQScaleY(98);
   int cardW = NQScaleX(94);
   int cardH = NQScaleY(52);
   int cardGap = NQScaleX(8);
   int startX = px + NQScaleX(20);

   string cardTitles[4] = {"BALANCE","EQUITY","SPREAD","LOT SIZE"};
   string cardBase[4]   = {"NQ_CardBalance","NQ_CardEquity","NQ_CardSpread","NQ_CardLots"};
   string cardValue[4]  = {"NQ_ValueBalance","NQ_ValueEquity","NQ_ValueSpread","NQ_ValueLots"};
   color cardAccent[4] = {NQ_PURPLE,NQ_BLUE,NQ_GREEN,NQ_ORANGE};

   for(int i=0;i<4;i++)
   {
      int cx = startX + i*(cardW+cardGap);
      NQCreateRect(cardBase[i],cx,cardY,cardW,cardH,NQ_CARD,NQ_BORDER);
      NQCreateRect("NQ_CardAccent"+IntegerToString(i),cx,cardY,cardW,MathMax(1,NQScaleY(2)),cardAccent[i],cardAccent[i]);
      ObjectSetInteger(0,"NQ_CardAccent"+IntegerToString(i),OBJPROP_ZORDER,2);
      NQCreateLabel("NQ_Title"+IntegerToString(i),cx+NQScaleX(5),cardY+NQScaleY(9),cardTitles[i],NQScaleFont(6),NQ_MUTED,false);
      // Center Balance and Equity values horizontally without changing card geometry.
      if(i<2)
         NQCreateCenterTopLabel(cardValue[i],cx+cardW/2,cardY+NQScaleY(27),"--",NQScaleFont(9),NQ_TEXT,true);
      else
         NQCreateLabel(cardValue[i],cx+NQScaleX(5),cardY+NQScaleY(27),"--",NQScaleFont(9),NQ_TEXT,true);
   }

   int colY = cardY + cardH + NQScaleY(10);
   NQCreateRect("NQ_Div3",px+NQScaleX(20),colY,NQScaleX(400),MathMax(1,NQScaleY(1)),NQ_BORDER,NQ_BORDER);

   // Balanced two-column information area
   int sectionY = colY + NQScaleY(10);
   int colW = NQScaleX(194);
   int leftX = px+NQScaleX(20);
   int rx = px+NQScaleX(226);
   int sectionH = NQScaleY(190);
   int monitorH = NQScaleY(190);

   NQCreateRect("NQ_PerformanceCard",leftX,sectionY,colW,sectionH,NQ_CARD,NQ_BORDER);
   NQCreateRect("NQ_PerfAccent",leftX,sectionY,colW,MathMax(1,NQScaleY(2)),NQ_PURPLE,NQ_PURPLE);
   ObjectSetInteger(0,"NQ_PerfAccent",OBJPROP_ZORDER,2);
   NQCreateLabel("NQ_PerformanceTitle",leftX+NQScaleX(12),sectionY+NQScaleY(10),"EA PERFORMANCE",NQScaleFont(6),NQ_PURPLE,true);

   int rowStart = sectionY + NQScaleY(34);
   int rowPitch = NQScaleY(18);

   NQCreateLabel("NQ_PerfLabel1",leftX+NQScaleX(12),rowStart+0*rowPitch,"Today's Trades",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("NQ_PerfValue1",leftX+colW-NQScaleX(12),rowStart+0*rowPitch,"--",NQScaleFont(7),NQ_TEXT,true);
   NQCreateLabel("NQ_PerfLabel2",leftX+NQScaleX(12),rowStart+1*rowPitch,"Today P/L",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("NQ_PerfValue2",leftX+colW-NQScaleX(12),rowStart+1*rowPitch,"--",NQScaleFont(7),NQ_TEXT,true);
   NQCreateLabel("NQ_PerfLabel3",leftX+NQScaleX(12),rowStart+2*rowPitch,"Floating P/L",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("NQ_PerfValue3",leftX+colW-NQScaleX(12),rowStart+2*rowPitch,"--",NQScaleFont(7),NQ_TEXT,true);
   NQCreateLabel("NQ_PerfLabel4",leftX+NQScaleX(12),rowStart+3*rowPitch,"Symbol P/L",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("NQ_PerfValue4",leftX+colW-NQScaleX(12),rowStart+3*rowPitch,"--",NQScaleFont(7),NQ_TEXT,true);
   NQCreateLabel("NQ_PerfLabel5",leftX+NQScaleX(12),rowStart+4*rowPitch,"Win Rate",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("NQ_PerfValue5",leftX+colW-NQScaleX(12),rowStart+4*rowPitch,"--",NQScaleFont(7),NQ_TEXT,true);
   NQCreateLabel("NQ_PerfLabel6",leftX+NQScaleX(12),rowStart+5*rowPitch,"Profit Factor",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("NQ_PerfValue6",leftX+colW-NQScaleX(12),rowStart+5*rowPitch,"--",NQScaleFont(7),NQ_TEXT,true);
   NQCreateLabel("NQ_PerfLabel7",leftX+NQScaleX(12),rowStart+6*rowPitch,"TP MODE",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("NQ_PerfValue7",leftX+colW-NQScaleX(12),rowStart+6*rowPitch,"--",NQScaleFont(7),NQ_TEXT,true);

   // Daily profit usage is placed at the bottom of EA PERFORMANCE only.
   int profitBarLabelY=sectionY+NQScaleY(160);
   int profitBarY=sectionY+NQScaleY(178);
   int profitBarH=MathMax(5,NQScaleY(6));
   int profitBarX=leftX+NQScaleX(12);
   int profitBarW=colW-NQScaleX(24);
   NQCreateLabel("NQ_ProfitBarLabel",profitBarX,profitBarLabelY,"PROFIT USAGE",NQScaleFont(5),NQ_MUTED,true);
   NQCreateRightLabel("NQ_ProfitBarValue",leftX+colW-NQScaleX(12),profitBarLabelY,"--",NQScaleFont(6),NQ_GREEN,true);
   NQCreateRect("NQ_ProfitTrack",profitBarX,profitBarY,profitBarW,profitBarH,C'72,60,88',C'72,60,88');
   NQCreateRect("NQ_ProfitFill",profitBarX,profitBarY,1,profitBarH,NQ_GREEN,NQ_GREEN);

   NQCreateRect("NQ_MonitorCard",rx,sectionY,colW,monitorH,NQ_CARD,NQ_BORDER);
   NQCreateRect("NQ_MonitorAccent",rx,sectionY,colW,MathMax(1,NQScaleY(2)),NQ_BLUE,NQ_BLUE);
   ObjectSetInteger(0,"NQ_MonitorAccent",OBJPROP_ZORDER,2);
   NQCreateLabel("NQ_MonitorTitle",rx+NQScaleX(12),sectionY+NQScaleY(10),"SYSTEM MONITOR",NQScaleFont(6),NQ_PURPLE,true);

   int monitorRowStart = sectionY + NQScaleY(34);
   int monitorRowPitch = NQScaleY(22);
   NQCreateLabel("NQ_MonitorLabel1",rx+NQScaleX(12),monitorRowStart+0*monitorRowPitch,"Connection",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("NQ_MonitorValue1",rx+colW-NQScaleX(12),monitorRowStart+0*monitorRowPitch,"--",NQScaleFont(4),NQ_GREEN,true);
   NQCreateLabel("NQ_MonitorLabel2",rx+NQScaleX(12),monitorRowStart+1*monitorRowPitch,"License",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("NQ_MonitorValue2",rx+colW-NQScaleX(12),monitorRowStart+1*monitorRowPitch,"--",NQScaleFont(4),NQ_GREEN,true);
   NQCreateLabel("NQ_MonitorLabel3",rx+NQScaleX(12),monitorRowStart+2*monitorRowPitch,"Indicator",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("NQ_MonitorValue3",rx+colW-NQScaleX(12),monitorRowStart+2*monitorRowPitch,"--",NQScaleFont(4),NQ_GREEN,true);
   NQCreateLabel("NQ_MonitorLabel4",rx+NQScaleX(12),monitorRowStart+3*monitorRowPitch,"Risk Protection",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("NQ_MonitorValue4",rx+colW-NQScaleX(12),monitorRowStart+3*monitorRowPitch,"--",NQScaleFont(4),NQ_ORANGE,true);

   // Loss labels follow the same vertical rhythm as the system monitor rows.
   int moneyY = sectionY + NQScaleY(122);
   int percentY = sectionY + NQScaleY(144);
   NQCreateLabel("NQ_RiskMoneyLabel",rx+NQScaleX(12),moneyY,"Money Limit",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("NQ_RiskMoneyValue",rx+colW-NQScaleX(12),moneyY,"--",NQScaleFont(7),NQ_TEXT,true);
   NQCreateLabel("NQ_RiskPercentLabel",rx+NQScaleX(12),percentY,"Percentage Limit",NQScaleFont(5),NQ_MUTED,false);
   NQCreateRightLabel("NQ_RiskPercentValue",rx+colW-NQScaleX(12),percentY,"--",NQScaleFont(7),NQ_TEXT,true);

   int barLabelY = sectionY + NQScaleY(160);
   NQCreateLabel("NQ_RiskBarLabel",rx+NQScaleX(12),barLabelY,"LOSS USAGE",NQScaleFont(5),NQ_MUTED,true);
   int barY = sectionY + NQScaleY(178);
   int barH = MathMax(5,NQScaleY(6));
   int barX = rx+NQScaleX(12);
   int barW = colW-NQScaleX(24);
   NQCreateRect("NQ_RiskTrack",barX,barY,barW,barH,C'72,60,88',C'72,60,88');
   NQCreateRect("NQ_RiskFill",barX,barY,1,barH,NQ_PURPLE,NQ_PURPLE);

   // Full-width account history section, aligned beneath both upper columns.
   int accountX=px+NQScaleX(20);
   int accountY=sectionY+monitorH+NQScaleY(10);
   int accountW=NQScaleX(400);
   int accountH=NQScaleY(92);
   NQCreateRect("NQ_AccountPerformanceCard",accountX,accountY,accountW,accountH,NQ_CARD,NQ_BORDER);
   NQCreateRect("NQ_AccountAccent",accountX,accountY,accountW,MathMax(1,NQScaleY(2)),NQ_PURPLE,NQ_PURPLE);
   ObjectSetInteger(0,"NQ_AccountAccent",OBJPROP_ZORDER,2);
   NQCreateLabel("NQ_AccountPerformanceTitle",accountX+NQScaleX(12),accountY+NQScaleY(7),
                 "ACCOUNT PERFORMANCE",NQScaleFont(6),NQ_PURPLE,true);

   int accountLabelY1=accountY+NQScaleY(27);
   int accountValueY1=accountY+NQScaleY(39);
   int accountLabelY2=accountY+NQScaleY(59);
   int accountValueY2=accountY+NQScaleY(71);
   int accountColW=accountW/3;
   int accountCenter1=accountX+accountColW/2;
   int accountCenter2=accountX+accountColW+accountColW/2;
   int accountCenter3=accountX+2*accountColW+accountColW/2;

   // Center each account label/value pair in its own equal-width column.
   NQCreateCenterTopLabel("NQ_AccountTradesLabel",accountCenter1,accountLabelY1,"Closed Trades",NQScaleFont(5),NQ_MUTED,false);
   NQCreateCenterTopLabel("NQ_AccountTradesValue",accountCenter1,accountValueY1,"--",NQScaleFont(7),NQ_TEXT,true);
   NQCreateCenterTopLabel("NQ_AccountNetLabel",accountCenter2,accountLabelY1,"Net P/L",NQScaleFont(5),NQ_MUTED,false);
   NQCreateCenterTopLabel("NQ_AccountNetValue",accountCenter2,accountValueY1,"--",NQScaleFont(7),NQ_TEXT,true);
   NQCreateCenterTopLabel("NQ_AccountWinRateLabel",accountCenter3,accountLabelY1,"Win Rate",NQScaleFont(5),NQ_MUTED,false);
   NQCreateCenterTopLabel("NQ_AccountWinRateValue",accountCenter3,accountValueY1,"--",NQScaleFont(7),NQ_TEXT,true);

   NQCreateCenterTopLabel("NQ_AccountFactorLabel",accountCenter1,accountLabelY2,"Profit Factor",NQScaleFont(5),NQ_MUTED,false);
   NQCreateCenterTopLabel("NQ_AccountFactorValue",accountCenter1,accountValueY2,"--",NQScaleFont(7),NQ_TEXT,true);
   NQCreateCenterTopLabel("NQ_AccountWinsLabel",accountCenter2,accountLabelY2,"Wins",NQScaleFont(5),NQ_MUTED,false);
   NQCreateCenterTopLabel("NQ_AccountWinsValue",accountCenter2,accountValueY2,"--",NQScaleFont(7),NQ_GREEN,true);
   NQCreateCenterTopLabel("NQ_AccountLossesLabel",accountCenter3,accountLabelY2,"Losses",NQScaleFont(5),NQ_MUTED,false);
   NQCreateCenterTopLabel("NQ_AccountLossesValue",accountCenter3,accountValueY2,"--",NQScaleFont(7),NQ_RED,true);

#ifdef NQREX_MANUAL_GRID_ENABLED
   int manualGridY=accountY+accountH+NQScaleY(10);
   int manualGridH=NQScaleY(82);
   MG_CreatePanelCard(accountX,manualGridY,accountW,manualGridH);
   int btnY=manualGridY+manualGridH+NQScaleY(10);
#else
   int btnY=accountY+accountH+NQScaleY(10);
#endif
   int buttonGap=NQScaleX(6), buttonH=NQScaleY(28);
   int buttonW=(panelW-2*buttonGap)/3;
   NQCreateButton("NQ_Play",px,btnY,buttonW,buttonH,"▶ PLAY",C'226,255,239',C'34,112,78',C'34,112,78',NQScaleFont(7));
   int pauseButtonX=px+buttonW+buttonGap;
   // One native button keeps its full hitbox and centers the complete caption.
   NQCreateButton("NQ_Pause",pauseButtonX,btnY,buttonW,buttonH,"||  PAUSE",
                  C'255,246,224',C'151,105,35',C'151,105,35',NQScaleFont(7));
   ObjectDelete(0,"NQ_PauseButtonGlyph");
   ObjectDelete(0,"NQ_PauseButtonCaption");
   ObjectDelete(0,"NQ_PauseButtonGlyph_Bar1");
   ObjectDelete(0,"NQ_PauseButtonGlyph_Bar2");
   ObjectDelete(0,"NQ_PauseCaption");
   NQCreateButton("NQ_CloseAll",px+2*(buttonW+buttonGap),btnY,panelW-2*(buttonW+buttonGap),buttonH,"CLOSE ALL",C'255,232,236',C'142,47,62',C'142,47,62',NQScaleFont(7));

   int captionY = btnY + NQScaleY(34);
   // Close All affects every open position on this chart symbol.
   NQCreateCenterTopLabel("NQ_FooterCaption",px+panelW/2,captionY,"© 2026 NQREX | All Rights Reserved.",NQScaleFont(6),NQ_MUTED,false);
   NQFitPanelText();
}

void NQUpdatePanel()
{
   static datetime lastPanelRefresh=0;
   datetime panelNow=TimeCurrent();
   if(panelNow<=0 || (panelNow==lastPanelRefresh && !NQPanelForceRefresh)) return;
   lastPanelRefresh=panelNow;
   NQPanelForceRefresh=false;
   if(!ShowPanel || SiamoInTestOscuro) return;
   if(ObjectFind(0,"NQ_Main")<0) NQCreatePanel();
   NQREXUpdateControlHeader();
   if(NQPanelMinimized)
   {
      if(ObjectFind(0,"NQ_Symbol")>=0)
         ObjectSetString(0,"NQ_Symbol",OBJPROP_TEXT,_Symbol+"  |  "+EnumToString(_Period));
      return;
   }

   double profitSymbol=0.0, profitMagic=0.0, profitChart=0.0;
   CalcolaDati(profitSymbol,profitMagic,profitChart);

   MqlDateTime dt;
   TimeToStruct(TimeCurrent(),dt);
   dt.hour=0; dt.min=0; dt.sec=0;
   datetime dayStart=StructToTime(dt);
   int todayTrades=0;
   double todayPL=0.0;
   if(HistorySelect(dayStart,TimeCurrent()))
   {
      for(int d=0;d<HistoryDealsTotal();d++)
      {
         ulong deal=HistoryDealGetTicket(d);
         if(deal==0) continue;
         if(HistoryDealGetInteger(deal,DEAL_MAGIC)!=MagicNumber) continue;
         if(HistoryDealGetString(deal,DEAL_SYMBOL)!=_Symbol) continue;
         long entry=HistoryDealGetInteger(deal,DEAL_ENTRY);
         double net=HistoryDealGetDouble(deal,DEAL_PROFIT)
                   +HistoryDealGetDouble(deal,DEAL_SWAP)
                   +HistoryDealGetDouble(deal,DEAL_COMMISSION);
         todayPL+=net;
         if(entry==DEAL_ENTRY_OUT || entry==DEAL_ENTRY_OUT_BY) todayTrades++;
      }
   }

   int accountTrades=0, accountWins=0, accountLosses=0;
   double accountNetPL=0.0, accountWinRate=0.0, accountProfitFactor=0.0;
   NQGetAccountHistoryStats(accountTrades,accountNetPL,accountWinRate,
                            accountProfitFactor,accountWins,accountLosses);

   int eaClosedTrades=0, eaWins=0, eaLosses=0;
   double eaWinRate=0.0, eaProfitFactor=0.0;
   NQGetEAHistoryStats(eaClosedTrades,eaWinRate,eaProfitFactor,eaWins,eaLosses);

   double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double ask=SymbolInfoDouble(_Symbol,SYMBOL_ASK);
   double spreadPoints=(_Point>0.0)?(ask-bid)/_Point:0.0;

   ObjectSetString(0,"NQ_Symbol",OBJPROP_TEXT,_Symbol+"  |  "+EnumToString(_Period));
   ObjectSetString(0,"NQ_ValueBalance",OBJPROP_TEXT,DoubleToString(AccountInfoDouble(ACCOUNT_BALANCE),2));
   ObjectSetString(0,"NQ_ValueEquity",OBJPROP_TEXT,DoubleToString(AccountInfoDouble(ACCOUNT_EQUITY),2));
   ObjectSetString(0,"NQ_ValueSpread",OBJPROP_TEXT,DoubleToString(spreadPoints,0));
   ObjectSetString(0,"NQ_ValueLots",OBJPROP_TEXT,DoubleToString(LottoDaTradare,2));

   int topCardValueWidth=MathMax(1,NQScaleX(94)-NQScaleX(10));
   int topCardValueHeight=MathMax(1,NQScaleY(22));
   NQFitLabelToBox("NQ_ValueBalance",NQScaleFont(9),7,topCardValueWidth,topCardValueHeight);
   NQFitLabelToBox("NQ_ValueEquity",NQScaleFont(9),7,topCardValueWidth,topCardValueHeight);
   NQFitLabelToBox("NQ_ValueSpread",NQScaleFont(9),7,topCardValueWidth,topCardValueHeight);
   NQFitLabelToBox("NQ_ValueLots",NQScaleFont(9),7,topCardValueWidth,topCardValueHeight);

   ObjectSetString(0,"NQ_PerfValue1",OBJPROP_TEXT,IntegerToString(todayTrades));
   ObjectSetString(0,"NQ_PerfValue2",OBJPROP_TEXT,DoubleToString(todayPL,2));
   ObjectSetString(0,"NQ_PerfValue3",OBJPROP_TEXT,DoubleToString(profitChart,2));
   ObjectSetString(0,"NQ_PerfValue4",OBJPROP_TEXT,DoubleToString(profitSymbol,2));
   ObjectSetString(0,"NQ_PerfValue5",OBJPROP_TEXT,DoubleToString(eaWinRate,1)+"%");
   string eaFactorText="--";
   if(eaProfitFactor<0.0)
      eaFactorText="INF";
   else if(eaClosedTrades>0)
      eaFactorText=DoubleToString(eaProfitFactor,2);
   ObjectSetString(0,"NQ_PerfValue6",OBJPROP_TEXT,eaFactorText);
   ObjectSetString(0,"NQ_PerfValue7",OBJPROP_TEXT,NQREXSelectedTargetName());

   ObjectSetString(0,"NQ_AccountTradesValue",OBJPROP_TEXT,IntegerToString(accountTrades));
   ObjectSetString(0,"NQ_AccountNetValue",OBJPROP_TEXT,DoubleToString(accountNetPL,2));
   ObjectSetString(0,"NQ_AccountWinRateValue",OBJPROP_TEXT,DoubleToString(accountWinRate,1)+"%");
   string accountFactorText="--";
   if(accountProfitFactor<0.0)
      accountFactorText="INF";
   else if(accountTrades>0)
      accountFactorText=DoubleToString(accountProfitFactor,2);
   ObjectSetString(0,"NQ_AccountFactorValue",OBJPROP_TEXT,accountFactorText);
   ObjectSetString(0,"NQ_AccountWinsValue",OBJPROP_TEXT,IntegerToString(accountWins));
   ObjectSetString(0,"NQ_AccountLossesValue",OBJPROP_TEXT,IntegerToString(accountLosses));
   ObjectSetInteger(0,"NQ_AccountNetValue",OBJPROP_COLOR,accountNetPL>=0.0?NQ_GREEN:NQ_RED);

   bool connected=(bool)TerminalInfoInteger(TERMINAL_CONNECTED);
   bool licenseOk=NQLicenseOK && !CheckExpiration();
   bool protection=(CloseInPercentageLoss || MonetaryStopLoss);
   ObjectSetString(0,"NQ_MonitorValue1",OBJPROP_TEXT,connected?"ONLINE":"OFFLINE");
   ObjectSetInteger(0,"NQ_MonitorValue1",OBJPROP_COLOR,connected?NQ_GREEN:NQ_RED);
   ObjectSetString(0,"NQ_MonitorValue2",OBJPROP_TEXT,licenseOk?"OK":"CHECK");
   ObjectSetInteger(0,"NQ_MonitorValue2",OBJPROP_COLOR,licenseOk?NQ_GREEN:NQ_RED);
   ObjectSetString(0,"NQ_MonitorValue3",OBJPROP_TEXT,"BUILT-IN");
   ObjectSetInteger(0,"NQ_MonitorValue3",OBJPROP_COLOR,NQ_GREEN);
   ObjectSetString(0,"NQ_MonitorValue4",OBJPROP_TEXT,protection?"ACTIVE":"OFF");
   ObjectSetInteger(0,"NQ_MonitorValue4",OBJPROP_COLOR,protection?NQ_GREEN:NQ_ORANGE);

   string moneyLimitText=MonetaryStopLoss?"$"+IntegerToString(MaximumMonetaryLoss):"OFF";
   string percentLimitText=CloseInPercentageLoss?IntegerToString(LossPercentage)+"%":"OFF";
   ObjectSetString(0,"NQ_RiskMoneyValue",OBJPROP_TEXT,moneyLimitText);
   ObjectSetInteger(0,"NQ_RiskMoneyValue",OBJPROP_COLOR,MonetaryStopLoss?NQ_TEXT:NQ_MUTED);
   ObjectSetString(0,"NQ_RiskPercentValue",OBJPROP_TEXT,percentLimitText);
   ObjectSetInteger(0,"NQ_RiskPercentValue",OBJPROP_COLOR,CloseInPercentageLoss?NQ_TEXT:NQ_MUTED);
   double riskRatio=0.0;
   if(MonetaryStopLoss && MaximumMonetaryLoss>0 && profitChart<0.0)
      riskRatio=MathMin(1.0,MathAbs(profitChart)/(double)MaximumMonetaryLoss);
   int fillWidth=(int)MathRound(NQScaleX(170)*riskRatio);
   ObjectSetInteger(0,"NQ_RiskFill",OBJPROP_XSIZE,MathMax(1,fillWidth));
   ObjectSetInteger(0,"NQ_RiskFill",OBJPROP_YSIZE,MathMax(5,NQScaleY(6)));
   ObjectSetInteger(0,"NQ_RiskTrack",OBJPROP_YSIZE,MathMax(5,NQScaleY(6)));

   if(DailyProfitProtection && DailyProfitTargetPercent>0.0)
   {
      double profitUsage=NQREXDailyProfitUsagePercent();
      int profitFillWidth=(int)MathRound(NQScaleX(170)*(profitUsage/100.0));
      ObjectSetString(0,"NQ_ProfitBarValue",OBJPROP_TEXT,DoubleToString(profitUsage,0)+"%");
      ObjectSetInteger(0,"NQ_ProfitBarValue",OBJPROP_COLOR,NQREXDailyProfitPercent()>=0.0?NQ_GREEN:NQ_RED);
      ObjectSetInteger(0,"NQ_ProfitFill",OBJPROP_XSIZE,MathMax(1,profitFillWidth));
      ObjectSetInteger(0,"NQ_ProfitFill",OBJPROP_YSIZE,MathMax(5,NQScaleY(6)));
      ObjectSetInteger(0,"NQ_ProfitTrack",OBJPROP_YSIZE,MathMax(5,NQScaleY(6)));
   }
   else
   {
      ObjectSetString(0,"NQ_ProfitBarValue",OBJPROP_TEXT,"OFF");
      ObjectSetInteger(0,"NQ_ProfitFill",OBJPROP_XSIZE,1);
   }

   color todayColor=(todayPL>=0.0)?NQ_GREEN:NQ_RED;
   color floatingColor=(profitChart>=0.0)?NQ_GREEN:NQ_RED;
   color symbolColor=(profitSymbol>=0.0)?NQ_GREEN:NQ_RED;
   ObjectSetInteger(0,"NQ_ValueToday",OBJPROP_COLOR,todayColor);
   ObjectSetInteger(0,"NQ_PerfValue2",OBJPROP_COLOR,todayColor);
   ObjectSetInteger(0,"NQ_PerfValue3",OBJPROP_COLOR,floatingColor);
   ObjectSetInteger(0,"NQ_PerfValue4",OBJPROP_COLOR,symbolColor);
   ObjectSetInteger(0,"NQ_PerfValue5",OBJPROP_COLOR,eaWinRate>=50.0?NQ_GREEN:NQ_ORANGE);
   ObjectSetInteger(0,"NQ_PerfValue6",OBJPROP_COLOR,eaProfitFactor>=1.0?NQ_GREEN:NQ_ORANGE);
   ObjectSetInteger(0,"NQ_PerfValue7",OBJPROP_COLOR,NQ_TEXT);

   // Refit live and static text after every value update, including account stats.
   NQFitPanelText();
}


