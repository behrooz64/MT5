//+------------------------------------------------------------------+
//|                                      NQREX_FontDiagnostics.mq5   |
//| Read-only diagnostics for NQREX panel font/layout differences.   |
//| Run on the chart where NQREX is attached, locally and on server.  |
//| This script does not modify chart objects or trading settings.   |
//+------------------------------------------------------------------+
#property strict
#property script_show_inputs

input int InpDefaultPanelZoomPercent = 110;
input int InpMaxObjectsToReport = 150;

void PrintFontMeasurement(const string font,const int logicalSize)
{
   uint width=0,height=0;
   bool negativeOk=TextSetFont(font,-logicalSize*10,0);
   bool negativeMeasured=negativeOk && TextGetSize("Ag09.88",width,height);
   PrintFormat("FONT_TEST mode=negative font=%s logical_size=%d set=%s measured=%s width=%u height=%u",
               font,logicalSize,negativeOk?"true":"false",
               negativeMeasured?"true":"false",width,height);

   width=0;
   height=0;
   bool positiveOk=TextSetFont(font,logicalSize,0);
   bool positiveMeasured=positiveOk && TextGetSize("Ag09.88",width,height);
   PrintFormat("FONT_TEST mode=positive font=%s logical_size=%d set=%s measured=%s width=%u height=%u",
               font,logicalSize,positiveOk?"true":"false",
               positiveMeasured?"true":"false",width,height);
}

void OnStart()
{
   long build=TerminalInfoInteger(TERMINAL_BUILD);
   long dpi=TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   long chartWidth=0,chartHeight=0;
   bool widthOk=ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0,chartWidth);
   bool heightOk=ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0,chartHeight);
   if(dpi<=0) dpi=96;

   double dpiScale=(double)dpi/96.0;
   dpiScale=MathMax(0.75,MathMin(2.0,dpiScale));

   double referenceWidth=420.0*1.10*dpiScale;
   double referenceHeight=820.0*1.10*dpiScale;
   double widthFit=(double)MathMax(1,(int)chartWidth-20)/referenceWidth;
   double heightFit=(double)MathMax(1,(int)chartHeight-20)/referenceHeight;
   double autoScale=MathMin(1.0,MathMin(widthFit,heightFit));
   autoScale=MathMax(0.35,autoScale);

   int panelWidth=0;
   if(ObjectFind(0,"NQ_Main")>=0)
      panelWidth=(int)ObjectGetInteger(0,"NQ_Main",OBJPROP_XSIZE);
   double zoom=panelWidth>0
      ? (double)panelWidth/(420.0*dpiScale*autoScale)
      : (double)InpDefaultPanelZoomPercent/100.0;

   Print("========== NQREX FONT DIAGNOSTICS BEGIN ==========");
   PrintFormat("ENV terminal_build=%d screen_dpi=%d chart_width_px=%d chart_height_px=%d width_read_ok=%s height_read_ok=%s",
               (int)build,(int)dpi,(int)chartWidth,(int)chartHeight,
               widthOk?"true":"false",heightOk?"true":"false");
   PrintFormat("CALCULATED dpi_scale=%.4f auto_scale=%.4f panel_zoom=%.4f zoom_source=%s panel_width_px=%d combined_scale=%.4f",
               dpiScale,autoScale,zoom,panelWidth>0?"inferred_from_NQ_Main":"input_fallback",
               panelWidth,dpiScale*autoScale*zoom);

   for(int baseSize=5;baseSize<=9;baseSize++)
   {
      int oldScale=(int)MathMax(7,MathRound((double)MathMax(7,baseSize)*dpiScale*autoScale*zoom));
      PrintFormat("FONT_SCALE_ESTIMATE base=%d current_NQScaleFont_result=%d",
                  baseSize,oldScale);
   }

   int total=ObjectsTotal(0,0,-1);
   int reported=0;
   for(int i=0;i<total && reported<InpMaxObjectsToReport;i++)
   {
      string name=ObjectName(0,i,0,-1);
      if(StringFind(name,"NQ_")!=0)
         continue;

      ENUM_OBJECT type=(ENUM_OBJECT)ObjectGetInteger(0,name,OBJPROP_TYPE);
      if(type!=OBJ_LABEL && type!=OBJ_BUTTON)
         continue;

      string font=ObjectGetString(0,name,OBJPROP_FONT);
      string caption=ObjectGetString(0,name,OBJPROP_TEXT);
      int fontSize=(int)ObjectGetInteger(0,name,OBJPROP_FONTSIZE);
      PrintFormat("OBJECT name=%s type=%s font=%s font_size_px=%d text=%s",
                  name,EnumToString(type),font,fontSize,caption);
      reported++;
   }
   PrintFormat("OBJECT_SUMMARY total_chart_objects=%d nq_label_button_objects_reported=%d",
               total,reported);

   PrintFontMeasurement("Tahoma",7);
   PrintFontMeasurement("Tahoma",8);
   PrintFontMeasurement("Consolas",8);
   PrintFontMeasurement("Segoe UI Symbol",9);

   Print("========== NQREX FONT DIAGNOSTICS END ==========");
}
