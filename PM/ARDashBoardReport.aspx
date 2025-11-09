<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ARDashBoardReport.aspx.vb"
    Inherits="PM_ARDashBoardReport" %>

<%@ Register assembly="Telerik.Web.UI" namespace="Telerik.Charting" tagprefix="telerik" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>

    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .rb
        {
            border: 1px solid black;
            width: 210px;
        }
    body, html
        {
            height: 100%;
            width: 100%;
            margin: 0;
            padding: 0;
        }
    .rgCaption 
       {    
          color:White;  
          font:bold 10pt Arial Narrow; 
       } 
       
    div.arDashboard
    {
        width: 100%;
        height: 100%;
        overflow: auto;   
    }    
       
    </style>

</head>
<body>
    <form id="fmARDashPort" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpARDashReport" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptManager ID="rsmARDashBoard" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadScriptBlock ID="rsbARDashboard" runat="server">
  
        <script type="text/javascript" language="javascript">

            var rdtpResolvedFrom;
            var rdtpResolvedUpto;
            var TimeZoneSelect;
          

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function validate(sender, args) {
                if ($find("<%= rdtpResolvedUpto.ClientID%>").get_selectedDate() != null) {
                    rdtpResolvedFrom = new Date($find("<%= rdtpResolvedFrom.ClientID%>").get_selectedDate());
                    rdtpResolvedUpto = new Date($find("<%= rdtpResolvedUpto.ClientID%>").get_selectedDate());
                    if (rdtpResolvedFrom > rdtpResolvedUpto)
                        args.IsValid = false;
                    else
                        args.isvalid = true;
                }
            }

            function rbPrint_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("VgDashBoard")) {
                    args.set_cancel(true);
                    return false;
                }
                else {
                    $find("<%= ralpARDashReport.ClientID%>").show("<%= tblARDashReport.ClientID%>");
                    rdtpResolvedFrom = $find("<%= rdtpResolvedFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy hh:mm:ss tt ");
                    rdtpResolvedUpto = $find("<%= rdtpResolvedUpto.ClientID%>").get_selectedDate().format("MM-dd-yyyy hh:mm:ss tt ");                    
                    if (document.getElementById("<%= rblTimeZoneSelect.ClientID %>").getElementsByTagName("input")[0].checked == true)
                        TimeZoneSelect = "ASIA/CALCUTTA";
                    else
                        TimeZoneSelect = "US/CENTRAL";

                    PageMethods.RunARDashReport(rdtpResolvedFrom, rdtpResolvedUpto, TimeZoneSelect, RunARDashRptSuccess, RunARDashRptFailure);
                    args.set_cancel(true);
                }
            }

            function RunARDashRptSuccess(retVal) {
                if (retVal.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfFileName.ClientID %>").value = retVal.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal.split("|")[0]);
                }
                $find("<%= ralpARDashReport.ClientID%>").hide("<%= tblARDashReport.ClientID%>");
            }

            function RunARDashRptFailure(retVal) {
                $find("<%= ralpARDashReport.ClientID%>").hide("<%= tblARDashReport.ClientID%>");
                alert(retVal.get_message());
            }

            function RequestStart(sender, eventArgs) {
                var eventTarget = eventArgs.get_eventTarget();
                if (eventTarget.indexOf("btnExportNegScores_Day") != -1) {
                    eventArgs.set_enableAjax(false);
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <div class="arDashboard" >
       <asp:SqlDataSource ID="sdsUsers" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>" 
                SelectCommand="SELECT DISTINCT u.username FROM organization_users u JOIN amd_routing_rules arr ON u.org_usr_id = arr.org_usr_id WHERE arr.ar_user_flag = 'Y' ORDER BY 1">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsCategories" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>" 
                SelectCommand="SELECT DISTINCT pac.description, pac.pm_ar_cat_id FROM pm_ar_categories pac ORDER BY 1">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsTotal" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsAge" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsWork" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsColl" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsTotal_Details" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsAge_Details" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsWork_Details" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsColl_Details" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsNegScores" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsAvg_Scores" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsAvg_Max_Ages" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsMax_Cat_Ages" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsCat_Claims" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsUser_Claims" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsLowest_Scores" runat="server" 
                ConnectionString="<%$ ConnectionStrings:myConnStr %>" 
                ProviderName="<%$ ConnectionStrings:myConnStr.ProviderName %>">
        </asp:SqlDataSource>
        <telerik:RadLabel ID="rlErrorText" runat="server" ForeColor="Red" Font-Bold="true">
        </telerik:RadLabel>
        <telerik:RadTabStrip ID="rtsMain" runat="server" SelectedIndex="0" 
            AutoPostBack="True"  Height="100%"
            MultiPageID="mpvMain">
            <Tabs>
                <telerik:RadTab runat="server" Text="Dashboard" Selected="True">
                </telerik:RadTab>
                <telerik:RadTab runat="server" Text="Day">
                </telerik:RadTab>
                <telerik:RadTab runat="server" Text="User">
                </telerik:RadTab>
                <telerik:RadTab runat="server" Text="Original AR Rpt">
                </telerik:RadTab>
            </Tabs>
        </telerik:RadTabStrip>
        <telerik:RadMultiPage ID="mpvMain" Runat="server" SelectedIndex="0" 
            Height="100%">
            <telerik:RadPageView ID="pvDashboard" runat="server" Height="100%" >
                <br />
                 <table id="tableDashboard" runat="server"  style="table-layout: fixed" width="100%" >
                         <tr style="vertical-align:top">
                             <td align="center" >
                                     <asp:Panel ID="pnlPieCategory" runat="server" BackColor="SteelBlue" Height="340px" Width="620px">
                                         <telerik:RadLabel ID="RadLabel1" runat="server" Text="Claim Distribution - By Category" BackColor="Transparent" 
                                              Font-Bold="true" Font-Names="Microsoft Sans Serif" ForeColor="White" Font-Size="12pt">
                                         </telerik:RadLabel>
                                    <br />
                                    <telerik:RadHtmlChart ID="chartPieClaimsByCategory" runat="server"
                                        DataSourceID="sdsCat_Claims" Skin="Office2010Blue" Height="300px" 
                                         Width="570px" BackColor="LightSteelBlue" Font-Bold="True" Font-Size="12pt" 
                                        ForeColor="White">
                                        <PlotArea>
                                            <Appearance FillStyle-BackgroundColor="LightSteelBlue" ></Appearance>
                                            <Series>
                                                <telerik:PieSeries DataFieldY="percentage" Name="PieSeries1" StartAngle="90">
                                                </telerik:PieSeries>
                                            </Series>
                                        </PlotArea>
                                        <Legend>
                                            <Appearance Position="Right" BackgroundColor="LightSteelBlue" />
                                        </Legend>
                                    </telerik:RadHtmlChart>   
                                </asp:Panel>                                                           
                             </td>
                             <td align="center" >
                                     <asp:Panel ID="pnlPieUser" runat="server" BackColor="SteelBlue" Height="340px" Width="620px">
                                         <telerik:RadLabel ID="RadLabel2" runat="server" Text="Claim Distribution - By User" BackColor="Transparent" 
                                              Font-Bold="true" Font-Names="Microsoft Sans Serif" ForeColor="White" Font-Size="12pt">
                                         </telerik:RadLabel>
                                    <br />
                                    <telerik:RadHtmlChart ID="chartPieClaimsByUser" runat="server"
                                        DataSourceID="sdsCat_Claims" Skin="Office2010Blue" Height="300px" 
                                         Width="570px" BackColor="LightSteelBlue" Font-Bold="True" Font-Size="12pt" 
                                        ForeColor="White">
                                        <PlotArea>
                                            <Appearance FillStyle-BackgroundColor="LightSteelBlue" ></Appearance>
                                            <Series>
                                                <telerik:PieSeries DataFieldY="percentage" Name="PieSeries1" StartAngle="90">
                                                </telerik:PieSeries>
                                            </Series>
                                        </PlotArea>
                                        <Legend>
                                            <Appearance Position="Right" BackgroundColor="LightSteelBlue" />
                                        </Legend>
                                    </telerik:RadHtmlChart>   
                                </asp:Panel>                                                           
                             </td>
                         </tr>
                         <tr>
                            <td  align="center">
                                <asp:Chart ID="chartAvg_Max_Ages" runat="server" DataSourceID="sdsAvg_Max_Ages" 
                                    BackColor="SteelBlue" Palette="Bright" Height="340px" Width="620px">
                                    <Series>
                                        <asp:Series ChartType="Line" Name="Total" XValueMember="ar_rpt_date" 
                                            YValueMembers="avg_max_age" IsValueShownAsLabel="True" 
                                            CustomProperties="LabelStyle=Top, ShowMarkerLines=True" 
                                            Font="Microsoft Sans Serif, 9.75pt, style=Bold" LabelAngle="75" 
                                            LabelBackColor="LightSteelBlue" LabelBorderColor="Transparent" 
                                            LabelBorderWidth="3" MarkerSize="10" MarkerStyle="Triangle">
                                        </asp:Series>
                                    </Series>
                                    <ChartAreas>
                                        <asp:ChartArea Name="ChartArea1" BackColor="LightSteelBlue" 
                                            BackImageTransparentColor="Transparent">
                                            <AxisY IsLabelAutoFit="False" IsStartedFromZero="False">
                                                <MajorGrid Enabled="False" />
                                                <LabelStyle Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                            </AxisY>
                                            <AxisX LabelAutoFitStyle="IncreaseFont, DecreaseFont, StaggeredLabels, LabelsAngleStep90, WordWrap" 
                                                Interval="1" IsLabelAutoFit="False">
                                                <MajorGrid Enabled="False" />
                                                <MajorTickMark Enabled="False" />
                                                <LabelStyle Angle="45" Interval="1" 
                                                    Font="Microsoft Sans Serif, 8pt" ForeColor="White" />
                                            </AxisX>
                                            <Position Height="91" Width="94" X="3" Y="7" />
                                            <InnerPlotPosition Height="78.22802" Width="91.995" X="5" Y="4" />
                                            <Area3DStyle Inclination="5" Rotation="5" WallWidth="5" />
                                        </asp:ChartArea>
                                    </ChartAreas>
                                    <Titles>
                                        <asp:Title Font="Microsoft Sans Serif, 12pt, style=Bold" 
                                            Name="Average Max Ages - Last 14 Days" Text="Average Max Ages - Last 14 Days" ForeColor="White">
                                        </asp:Title>
                                    </Titles>
                                </asp:Chart>
                            </td>
                            <td  align="center">                
                                     <asp:Chart ID="chartCat_Ages" runat="server" DataSourceID="sdsMax_Cat_Ages" 
                                    BackColor="SteelBlue" Palette="Bright" Height="340px" Width="620px">
                                    <Series>
                                        <asp:Series Name="Total" XValueMember="category" 
                                            YValueMembers="avg_max_age" IsValueShownAsLabel="True" 
                                            CustomProperties="LabelStyle=Top, ShowMarkerLines=True" 
                                            Font="Microsoft Sans Serif, 9.75pt, style=Bold" LabelAngle="75" 
                                            LabelBackColor="LightSteelBlue" LabelBorderColor="Transparent" 
                                            LabelBorderWidth="3" MarkerSize="10">
                                        </asp:Series>
                                    </Series>
                                    <ChartAreas>
                                        <asp:ChartArea Name="ChartArea1" BackColor="LightSteelBlue" 
                                            BackImageTransparentColor="Transparent">
                                            <AxisY IsLabelAutoFit="False" IsStartedFromZero="False">
                                                <MajorGrid Enabled="False" />
                                                <LabelStyle Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                            </AxisY>
                                            <AxisX LabelAutoFitStyle="IncreaseFont, DecreaseFont, StaggeredLabels, LabelsAngleStep90, WordWrap" 
                                                Interval="1" IsLabelAutoFit="False">
                                                <MajorGrid Enabled="False" />
                                                <MajorTickMark Enabled="False" />
                                                <LabelStyle Angle="45" Interval="1" 
                                                    Font="Microsoft Sans Serif, 8pt" ForeColor="White" />
                                            </AxisX>
                                            <Position Height="91" Width="94" X="3" Y="7" />
                                            <InnerPlotPosition Height="70" Width="92" X="5" Y="4" />
                                            <Area3DStyle Inclination="5" Rotation="5" WallWidth="5" />
                                        </asp:ChartArea>
                                    </ChartAreas>
                                    <Titles>
                                        <asp:Title Font="Microsoft Sans Serif, 12pt, style=Bold" 
                                            Name="Average Max Ages - Top 15 Categories" Text="Average Max Ages - Top 15 Categories" ForeColor="White">
                                        </asp:Title>
                                    </Titles>
                                </asp:Chart>    
                            </td>
                         </tr>
                         <tr>
                            <td  align="center">
                                <asp:Chart ID="chartAvg_Scores" runat="server" DataSourceID="sdsAvg_Scores" 
                                    BackColor="SteelBlue" Palette="Bright" Height="340px" Width="620px">
                                    <Series>
                                        <asp:Series ChartType="Line" Name="Total" XValueMember="ar_rpt_date" 
                                            YValueMembers="score" IsValueShownAsLabel="True" 
                                            CustomProperties="LabelStyle=Top, ShowMarkerLines=True" 
                                            Font="Microsoft Sans Serif, 9.75pt, style=Bold" LabelAngle="75" 
                                            LabelBackColor="LightSteelBlue" LabelBorderColor="Transparent" 
                                            LabelBorderWidth="3" MarkerSize="10" MarkerStyle="Triangle">
                                        </asp:Series>
                                    </Series>
                                    <ChartAreas>
                                        <asp:ChartArea Name="ChartArea1" BackColor="LightSteelBlue" 
                                            BackImageTransparentColor="Transparent">
                                            <AxisY IsLabelAutoFit="False" IsStartedFromZero="False">
                                                <MajorGrid Enabled="False" />
                                                <LabelStyle Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />                                                
                                            </AxisY>
                                            <AxisX LabelAutoFitStyle="IncreaseFont, DecreaseFont, StaggeredLabels, LabelsAngleStep90, WordWrap" 
                                                Interval="1" IsLabelAutoFit="False">
                                                <MajorGrid Enabled="False" />
                                                <MajorTickMark Enabled="False" />
                                                <LabelStyle Angle="45" Interval="1" 
                                                    Font="Microsoft Sans Serif, 8pt" ForeColor="White" />
                                            </AxisX>
                                            <Position Height="91" Width="94" X="3" Y="7" />
                                            <InnerPlotPosition Height="78.22802" Width="91.995" X="5" Y="4" />
                                            <Area3DStyle Inclination="5" Rotation="5" WallWidth="5" />
                                        </asp:ChartArea>
                                    </ChartAreas>
                                    <Titles>
                                        <asp:Title Font="Microsoft Sans Serif, 12pt, style=Bold" 
                                            Name="Median Score - Last 14 Days" Text="Median Score - Last 14 Days" ForeColor="White">
                                        </asp:Title>
                                    </Titles>
                                </asp:Chart>
                             </td>
                                <td  align="center">                
                                     <asp:Chart ID="chartBottomUsers" runat="server" DataSourceID="sdsLowest_Scores" 
                                    BackColor="SteelBlue" Palette="Bright" Height="340px" Width="620px">
                                    <Series>
                                        <asp:Series Name="Total" XValueMember="username" 
                                            YValueMembers="score" IsValueShownAsLabel="True" 
                                            CustomProperties="LabelStyle=Top, ShowMarkerLines=True" 
                                            Font="Microsoft Sans Serif, 9.75pt, style=Bold" LabelAngle="75" 
                                            LabelBackColor="LightSteelBlue" LabelBorderColor="Transparent" 
                                            LabelBorderWidth="3" MarkerSize="10">
                                        </asp:Series>
                                    </Series>
                                    <ChartAreas>
                                        <asp:ChartArea Name="ChartArea1" BackColor="LightSteelBlue" 
                                            BackImageTransparentColor="Transparent">
                                            <AxisY IsLabelAutoFit="False" IsStartedFromZero="False">
                                                <MajorGrid Enabled="False" />
                                                <LabelStyle Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                            </AxisY>
                                            <AxisX LabelAutoFitStyle="IncreaseFont, DecreaseFont, StaggeredLabels, LabelsAngleStep90, WordWrap" 
                                                Interval="1" IsLabelAutoFit="False">
                                                <MajorGrid Enabled="False" />
                                                <MajorTickMark Enabled="False" />
                                                <LabelStyle Angle="45" Interval="1" 
                                                    Font="Microsoft Sans Serif, 8pt" ForeColor="White" />
                                            </AxisX>
                                            <Position Height="91" Width="94" X="3" Y="7" />
                                            <InnerPlotPosition Height="70" Width="92" X="5" Y="4" />
                                            <Area3DStyle Inclination="5" Rotation="5" WallWidth="5" />
                                        </asp:ChartArea>
                                    </ChartAreas>
                                    <Titles>
                                        <asp:Title Font="Microsoft Sans Serif, 12pt, style=Bold" 
                                            Name="Yesterday's Lowest Scores" Text="Yesterday's Lowest Scores" ForeColor="White">
                                        </asp:Title>
                                    </Titles>
                                </asp:Chart>    
                            </td> 
                         </tr>
                 </table>      
            </telerik:RadPageView>
            <telerik:RadPageView ID="pvDay" runat="server">
            <br />
                <asp:Panel ID="panDayHeader" runat="server" BorderStyle="Solid" Width="50%" Height="36px">
                   <table id="tableDay"  runat="server"  style="table-layout: fixed;vertical-align:middle" width="100%">
                        <tr>
                            <td style="width:8%">
                                <asp:Label ID="lblDate" runat="server" Text="Date: " Font-Bold="True"></asp:Label>
                            </td>
                            <td style="width:35%">
                                <telerik:RadDatePicker ID="dpDay" Runat="server" Culture="en-US" 
                                    AutoPostBack="True">
                                    <Calendar ID="calDay" runat="server" EnableWeekends="True" FastNavigationNextText="&amp;lt;&amp;lt;" 
                                        UseColumnHeadersAsSelectors="False" UseRowHeadersAsSelectors="False">
                                    </Calendar>
                                    <DateInput ID="diDay" runat="server" DateFormat="M/d/yyyy" 
                                        DisplayDateFormat="M/d/yyyy" LabelWidth="40%" AutoPostBack="True" >
                                        <EmptyMessageStyle Resize="None" />
                                        <ReadOnlyStyle Resize="None" />
                                        <FocusedStyle Resize="None" />
                                        <DisabledStyle Resize="None" />
                                        <InvalidStyle Resize="None" />
                                        <HoveredStyle Resize="None" />
                                        <EnabledStyle Resize="None" />
                                    </DateInput>
                                    <DatePopupButton HoverImageUrl="" ImageUrl="" />
                                </telerik:RadDatePicker>
                            </td>  
                            <td >
                                <div class="rb">
                                    <asp:RadioButtonList ID="rbDay" runat="server" AutoPostBack="True" 
                                        Height="16px" RepeatDirection="Horizontal">
                                        <asp:ListItem>Top 25</asp:ListItem>
                                        <asp:ListItem Selected="True">Bottom 25</asp:ListItem>
                                    </asp:RadioButtonList>
                                </div>
                            </td> 
                            <td align="right" style="width:15%" >
                                <telerik:RadButton ID="btnExportDayTotal" runat="server" Text="Details"></telerik:RadButton>    
                            </td>
                        </tr>
                    </table>
                </asp:Panel>
                <br />      
                <telerik:RadTabStrip ID="rtsDay" runat="server" MultiPageID="mpvDay" 
                    SelectedIndex="0" AutoPostBack="True" >
                    <Tabs>
                        <telerik:RadTab runat="server" Text="Total">
                        </telerik:RadTab>
                        <telerik:RadTab runat="server" Text="Age" Selected="True">
                        </telerik:RadTab>
                        <telerik:RadTab runat="server" Text="Work" Selected="True">
                        </telerik:RadTab>
                        <telerik:RadTab runat="server" Text="Collection">
                        </telerik:RadTab>
                    </Tabs>
                </telerik:RadTabStrip>
                <telerik:RadMultiPage ID="mpvDay" Runat="server" SelectedIndex="0" >
                    <telerik:RadPageView ID="pvDayTotal" runat="server" > 
                        <asp:Chart ID="chartDayTotal" runat="server" DataSourceID="sdsTotal" 
                            BackColor="SteelBlue" Palette="Bright" Height="450px" Width="1250px">
                            <Series>
                                <asp:Series ChartType="Line" Name="Total" XValueMember="username" 
                                    YValueMembers="score" IsValueShownAsLabel="True" 
                                    CustomProperties="LabelStyle=Top, ShowMarkerLines=True" 
                                    Font="Microsoft Sans Serif, 9.75pt, style=Bold" LabelAngle="75" 
                                    LabelBackColor="LightSteelBlue" LabelBorderColor="Transparent" 
                                    LabelBorderWidth="3" MarkerSize="10" MarkerStyle="Triangle">
                                </asp:Series>
                            </Series>
                            <ChartAreas>
                                <asp:ChartArea Name="ChartArea1" BackColor="LightSteelBlue" 
                                    BackImageTransparentColor="Transparent">
                                    <AxisY IsLabelAutoFit="False" IsStartedFromZero="False">
                                        <MajorGrid Enabled="False" />
                                        <LabelStyle Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                    </AxisY>
                                    <AxisX LabelAutoFitStyle="IncreaseFont, DecreaseFont, StaggeredLabels, LabelsAngleStep90, WordWrap" 
                                        Interval="1" IsLabelAutoFit="False" >
                                        <MajorGrid Enabled="False" />
                                        <MajorTickMark Enabled="False" />
                                        <LabelStyle Angle="45" Interval="1" 
                                            Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                    </AxisX>
                                    <Position Height="91" Width="94" X="3" Y="7" />
                                    <InnerPlotPosition Height="78.22802" Width="91.995" X="5" Y="4" />
                                    <Area3DStyle Inclination="5" Rotation="5" WallWidth="5" />
                                </asp:ChartArea>
                            </ChartAreas>
                            <Titles>
                                <asp:Title Font="Microsoft Sans Serif, 12pt, style=Bold" 
                                    Name="Day Total Scores" Text="Day Total Scores" ForeColor="White">
                                </asp:Title>
                            </Titles>
                        </asp:Chart>
                        <br />
                        <br />                        
                        <telerik:RadAjaxPanel ID="RadAjaxPanel1" runat="server" ClientEvents-OnRequestStart="RequestStart">    
                            <telerik:RadGrid ID="rgNegScores_Day" runat="server" AllowSorting="True" 
                                DataSourceID="sdsNegScores" Height="100%" PageSize="10" RenderMode="Lightweight"
                                Width="700px">
                                <ItemStyle Font-Bold="True" Font-Size="9pt" />
                                <GroupingSettings CollapseAllTooltip="Collapse all groups" />
                                <ClientSettings>
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                </ClientSettings>
                                <AlternatingItemStyle Font-Bold="True" Font-Size="9pt" BackColor="White" />                               
                                <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="False" 
                                    FilterExpression="" TableLayout="Fixed" Font-Bold="True" 
                                    Font-Size="Larger" CommandItemDisplay="Top" >
                                    <NoRecordsTemplate>
                                        <center>
                                            No Records to display.
                                        </center>
                                    </NoRecordsTemplate>
                                    <CommandItemTemplate>
                                        <asp:LinkButton ID="btnExportNegScores_Day" Text="Export Assigned In Error List" runat="server" OnClick="btnExportNegScores_Clicked" Visible="true" BackColor="Transparent" ForeColor="White" />
                                    </CommandItemTemplate>
                                    <RowIndicatorColumn Visible="False">
                                    </RowIndicatorColumn>
                                    <ExpandCollapseColumn Created="True">
                                    </ExpandCollapseColumn>
                                    <Columns>
                                        <telerik:GridBoundColumn AllowSorting="true" AutoPostBackOnFilter="true" 
                                            CurrentFilterFunction="NoFilter" DataField="username" HeaderText="Username" 
                                            SortExpression="username" UniqueName="username">
                                            <HeaderStyle Font-Bold="true" Font-Size="9pt" HorizontalAlign="Center" 
                                                Width="100px" BackColor="Pink" />
                                            <ItemStyle ForeColor="Black" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridDateTimeColumn AllowSorting="true" AutoPostBackOnFilter="true" 
                                            CurrentFilterFunction="NoFilter" DataField="moved_on" 
                                            DataFormatString="{0:MM-dd-yyyy}" HeaderText="Date Worked" PickerType="none" 
                                            SortExpression="moved_on" UniqueName="moved_on">
                                            <HeaderStyle Font-Bold="true" Font-Size="9pt" HorizontalAlign="Center" 
                                                Width="95px" />
                                            <ItemStyle ForeColor="Black" HorizontalAlign="Center" VerticalAlign="top" />
                                        </telerik:GridDateTimeColumn>
                                        <telerik:GridBoundColumn AllowSorting="true" AutoPostBackOnFilter="true" 
                                            CurrentFilterFunction="NoFilter" DataField="moved_from" 
                                            HeaderText="Category From" SortExpression="moved_from" UniqueName="moved_from">
                                            <HeaderStyle Font-Bold="true" Font-Size="9pt" HorizontalAlign="Center" 
                                                Width="105px" />
                                            <ItemStyle ForeColor="Black" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn AllowSorting="true" AutoPostBackOnFilter="true" 
                                            CurrentFilterFunction="NoFilter" DataField="moved_to" HeaderText="Category To" 
                                            SortExpression="moved_to" UniqueName="moved_to">
                                            <HeaderStyle Font-Bold="true" Font-Size="9pt" HorizontalAlign="Center" 
                                                Width="105px" />
                                            <ItemStyle ForeColor="Black" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn AllowSorting="true" AutoPostBackOnFilter="true" 
                                            CurrentFilterFunction="NoFilter" DataField="response" 
                                            HeaderText="Response Used" SortExpression="response" UniqueName="response">
                                            <HeaderStyle Font-Bold="true" Font-Size="9pt" HorizontalAlign="Center" 
                                                Width="180px" />
                                            <ItemStyle ForeColor="Black" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn AllowSorting="true" AutoPostBackOnFilter="true" 
                                            CurrentFilterFunction="NoFilter" DataField="ar_ref_num" 
                                            HeaderText="AR Ref #" SortExpression="response" UniqueName="ar_ref_num">
                                            <HeaderStyle Font-Bold="true" Font-Size="9pt" HorizontalAlign="Center" 
                                                Width="80px"  />
                                            <ItemStyle ForeColor="Black" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                                <FilterMenu RenderMode="Lightweight">
                                </FilterMenu>
                                <HeaderContextMenu RenderMode="Lightweight">
                                </HeaderContextMenu>
                            </telerik:RadGrid>                         
                        </telerik:RadAjaxPanel>
                    </telerik:RadPageView>
                    <telerik:RadPageView ID="pvDayAge" runat="server" >
                        <table>
                            <tr>
                                <td>
                                    <asp:DropDownList ID="ddlCatsDayAge" runat="server" 
                                        Width="300px" AutoPostBack="True">
                                    </asp:DropDownList>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:Chart ID="chartDayAge" runat="server" DataSourceID="sdsAge" 
                                        BackColor="SteelBlue" Palette="Bright" Height="450px" Width="1250px">
                                        <Series>
                                            <asp:Series ChartType="Line" Name="Total" XValueMember="username" 
                                                YValueMembers="score" IsValueShownAsLabel="True" 
                                                CustomProperties="LabelStyle=Top, ShowMarkerLines=True" 
                                                Font="Microsoft Sans Serif, 9.75pt, style=Bold" LabelAngle="75" 
                                                LabelBackColor="LightSteelBlue" LabelBorderColor="Transparent" 
                                                LabelBorderWidth="3" MarkerSize="10" MarkerStyle="Triangle">
                                            </asp:Series>
                                        </Series>
                                        <ChartAreas>
                                            <asp:ChartArea Name="ChartArea1" BackColor="LightSteelBlue" 
                                                BackImageTransparentColor="Transparent">
                                                <AxisY IsStartedFromZero="False">
                                                    <MajorGrid Enabled="False" />
                                                    <LabelStyle Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                                </AxisY>
                                                <AxisX LabelAutoFitStyle="IncreaseFont, DecreaseFont, StaggeredLabels, LabelsAngleStep90, WordWrap" 
                                                    Interval="1" IsLabelAutoFit="False">
                                                    <MajorGrid Enabled="False" />
                                                    <MajorTickMark Enabled="False" />
                                                    <LabelStyle Angle="45" Interval="1" 
                                                        Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                                </AxisX>
                                                <Position Height="91" Width="94" X="3" Y="7" />
                                                <InnerPlotPosition Height="78.22802" Width="91.995" X="5" Y="4" />
                                                <Area3DStyle Inclination="5" Rotation="5" WallWidth="5" />
                                            </asp:ChartArea>
                                        </ChartAreas>
                                        <Titles>
                                            <asp:Title Font="Microsoft Sans Serif, 12pt, style=Bold" 
                                                Name="Day Age Scores" Text="Day Age Scores" ForeColor="White">
                                            </asp:Title>
                                        </Titles>
                                    </asp:Chart>
                                </td>
                            </tr>
                        </table>
                    </telerik:RadPageView>
                    <telerik:RadPageView ID="pvDayWork" runat="server">
                         <table>
                            <tr>
                                <td>
                                    <asp:DropDownList ID="ddlCatsDayWork" runat="server" 
                                        Width="300px" AutoPostBack="True">
                                    </asp:DropDownList>     
                                </td>
                            </tr>
                            <tr>  
                                <td>             
                                    <asp:Chart ID="chart1" runat="server" DataSourceID="sdsWork" 
                                        BackColor="SteelBlue" Palette="Bright" Height="450px" Width="1250px">
                                        <Series>
                                            <asp:Series ChartType="Line" Name="Total" XValueMember="username" 
                                                YValueMembers="score" IsValueShownAsLabel="True" 
                                                CustomProperties="LabelStyle=Top, ShowMarkerLines=True" 
                                                Font="Microsoft Sans Serif, 9.75pt, style=Bold" LabelAngle="75" 
                                                LabelBackColor="LightSteelBlue" LabelBorderColor="Transparent" 
                                                LabelBorderWidth="3" MarkerSize="10" MarkerStyle="Triangle">
                                            </asp:Series>
                                        </Series>
                                        <ChartAreas>
                                            <asp:ChartArea Name="ChartArea1" BackColor="LightSteelBlue" 
                                                BackImageTransparentColor="Transparent">
                                                <AxisY IsStartedFromZero="False">
                                                    <MajorGrid Enabled="False" />
                                                    <LabelStyle Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                                </AxisY>
                                                <AxisX LabelAutoFitStyle="IncreaseFont, DecreaseFont, StaggeredLabels, LabelsAngleStep90, WordWrap" 
                                                    Interval="1" IsLabelAutoFit="False">
                                                    <MajorGrid Enabled="False" />
                                                    <MajorTickMark Enabled="False" />
                                                    <LabelStyle Angle="45" Interval="1" 
                                                        Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                                </AxisX>
                                                <Position Height="91" Width="94" X="3" Y="7" />
                                                <InnerPlotPosition Height="78.22802" Width="91.995" X="5" Y="4" />
                                                <Area3DStyle Inclination="5" Rotation="5" WallWidth="5" />
                                            </asp:ChartArea>
                                        </ChartAreas>
                                        <Titles>
                                            <asp:Title Font="Microsoft Sans Serif, 12pt, style=Bold" 
                                                Name="Day Work Scores" Text="Day Work Scores" ForeColor="White">
                                            </asp:Title>
                                        </Titles>
                                    </asp:Chart>
                                </td>    
                            </tr>
                        </table>
                    </telerik:RadPageView>
                    <telerik:RadPageView ID="pvDayCollection" runat="server" >
                        <asp:Chart ID="chart2" runat="server" DataSourceID="sdsColl" 
                            BackColor="SteelBlue" Palette="Bright" Height="450px" Width="1250px">
                            <Series>
                                <asp:Series ChartType="Line" Name="Total" XValueMember="username" 
                                    YValueMembers="score" IsValueShownAsLabel="True" 
                                    CustomProperties="LabelStyle=Top, ShowMarkerLines=True" 
                                    Font="Microsoft Sans Serif, 9.75pt, style=Bold" LabelAngle="75" 
                                    LabelBackColor="LightSteelBlue" LabelBorderColor="Transparent" 
                                    LabelBorderWidth="3" MarkerSize="10" MarkerStyle="Triangle">
                                </asp:Series>
                            </Series>
                            <ChartAreas>
                                <asp:ChartArea Name="ChartArea1" BackColor="LightSteelBlue" 
                                    BackImageTransparentColor="Transparent">
                                    <AxisY IsStartedFromZero="False">
                                        <MajorGrid Enabled="False" />
                                        <LabelStyle Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                    </AxisY>
                                    <AxisX LabelAutoFitStyle="IncreaseFont, DecreaseFont, StaggeredLabels, LabelsAngleStep90, WordWrap" 
                                        Interval="1" IsLabelAutoFit="False">
                                        <MajorGrid Enabled="False" />
                                        <MajorTickMark Enabled="False" />
                                        <LabelStyle Angle="45" Interval="1" 
                                            Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                    </AxisX>
                                    <Position Height="91" Width="94" X="3" Y="7" />
                                    <InnerPlotPosition Height="78.22802" Width="91.995" X="5" Y="4" />
                                    <Area3DStyle Inclination="5" Rotation="5" WallWidth="5" />
                                </asp:ChartArea>
                            </ChartAreas>
                            <Titles>
                                <asp:Title Font="Microsoft Sans Serif, 12pt, style=Bold" 
                                    Name="Day Collection Scores" Text="Day Collection Scores" ForeColor="White">
                                </asp:Title>
                            </Titles>
                        </asp:Chart>
                    </telerik:RadPageView>
                </telerik:RadMultiPage>
            </telerik:RadPageView>
            <telerik:RadPageView ID="pvUser" runat="server">
                <br />
                <asp:Panel ID="Panel1" runat="server" BorderStyle="Solid" Width="50%" Height="36px">
                    <table id="table2" runat="server"  style="table-layout: fixed;vertical-align:middle" width="100%">
                        <tr>
                            <td style="width:50%">
                                <asp:DropDownList ID="ddlUser" runat="server" 
                                    Width="300px" AutoPostBack="True">
                                </asp:DropDownList>
                            </td>
                            <td align="right">
                                <telerik:RadButton ID="btnExportUserTotal" runat="server" Text="Details" >
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </asp:Panel>
                <br />
                <telerik:RadTabStrip ID="rtsUser" runat="server" MultiPageID="mpvUser" SelectedIndex="0" AutoPostBack="True" >
                    <Tabs>
                        <telerik:RadTab runat="server" Text="Total" Selected="True">
                        </telerik:RadTab>
                        <telerik:RadTab runat="server" Text="Age">
                        </telerik:RadTab>
                        <telerik:RadTab runat="server" Text="Work">
                        </telerik:RadTab>
                        <telerik:RadTab runat="server" Text="Collection">
                        </telerik:RadTab>
                    </Tabs>
                </telerik:RadTabStrip>
                <telerik:RadMultiPage ID="mpvUser" Runat="server" SelectedIndex="0" >
                    <telerik:RadPageView ID="pvUserTotal" runat="server" >
                        <asp:Chart ID="chartUserTotal" runat="server" DataSourceID="sdsTotal" 
                            BackColor="SteelBlue" Palette="Bright" Height="450px" Width="1250px">
                            <Series>
                                <asp:Series ChartType="Line" Name="Total" XValueMember="ar_rpt_date" 
                                    YValueMembers="score" IsValueShownAsLabel="True" 
                                    CustomProperties="LabelStyle=Top, ShowMarkerLines=True" 
                                    Font="Microsoft Sans Serif, 9.75pt, style=Bold" LabelAngle="75" 
                                    LabelBackColor="LightSteelBlue" LabelBorderColor="Transparent" 
                                    LabelBorderWidth="3" MarkerSize="10" MarkerStyle="Triangle">
                                </asp:Series>
                            </Series>
                            <ChartAreas>
                                <asp:ChartArea Name="ChartArea1" BackColor="LightSteelBlue" 
                                    BackImageTransparentColor="Transparent">
                                    <AxisY IsStartedFromZero="False">
                                        <MajorGrid Enabled="False" />
                                        <LabelStyle Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                    </AxisY>
                                    <AxisX LabelAutoFitStyle="IncreaseFont, DecreaseFont, StaggeredLabels, LabelsAngleStep90, WordWrap" 
                                        Interval="1" IsLabelAutoFit="False">
                                        <MajorGrid Enabled="False" />
                                        <MajorTickMark Enabled="False" />
                                        <LabelStyle Angle="45" Interval="1" 
                                            Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                    </AxisX>
                                    <Position Height="91" Width="94" X="3" Y="7" />
                                    <InnerPlotPosition Height="78.22802" Width="91.995" X="5" Y="4" />
                                    <Area3DStyle Inclination="5" Rotation="5" WallWidth="5" />
                                </asp:ChartArea>
                            </ChartAreas>
                            <Titles>
                                <asp:Title Font="Microsoft Sans Serif, 12pt, style=Bold" 
                                    Name="User Total Scores" Text="User Total Scores - Last 25 Days" ForeColor="White">
                                </asp:Title>
                            </Titles>
                        </asp:Chart>
                        <br />
                        <br />
                        <telerik:RadAjaxPanel ID="RadAjaxPanel2" runat="server" ClientEvents-OnRequestStart="RequestStart">    
                            <telerik:RadGrid ID="rgNegScores_User" runat="server" AllowSorting="True" 
                                DataSourceID="sdsNegScores" Height="100%" PageSize="10" RenderMode="Lightweight"
                                Width="700px">
                                <ItemStyle Font-Bold="True" Font-Size="9pt" />
                                <GroupingSettings CollapseAllTooltip="Collapse all groups" />
                                <ClientSettings>
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                </ClientSettings>
                                <AlternatingItemStyle Font-Bold="True" Font-Size="9pt" />
                                <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="False" 
                                    FilterExpression="" TableLayout="Fixed" Font-Bold="True" CommandItemDisplay="Top"
                                    Font-Size="Larger">
                                    <NoRecordsTemplate>
                                        <center>
                                            No Records to display.
                                        </center>
                                    </NoRecordsTemplate>                                    
                                    <CommandItemTemplate>
                                        <asp:LinkButton ID="btnExportNegScores_Day" Text="Export Assigned In Error List" runat="server" OnClick="btnExportNegScores_Clicked" Visible="true" BackColor="Transparent" ForeColor="White" />
                                    </CommandItemTemplate>
                                    <RowIndicatorColumn Visible="False">
                                    </RowIndicatorColumn>
                                    <ExpandCollapseColumn Created="True">
                                    </ExpandCollapseColumn>
                                    <Columns>
                                        <telerik:GridBoundColumn AllowSorting="true" AutoPostBackOnFilter="true" 
                                            CurrentFilterFunction="NoFilter" DataField="username" HeaderText="Username" 
                                            SortExpression="username" UniqueName="username">
                                            <HeaderStyle Font-Bold="true" Font-Size="9pt" HorizontalAlign="Center" 
                                                Width="100px" />
                                            <ItemStyle ForeColor="Black" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridDateTimeColumn AllowSorting="true" AutoPostBackOnFilter="true" 
                                            CurrentFilterFunction="NoFilter" DataField="moved_on" 
                                            DataFormatString="{0:MM-dd-yyyy}" HeaderText="Date Worked" PickerType="none" 
                                            SortExpression="moved_on" UniqueName="moved_on">
                                            <HeaderStyle Font-Bold="true" Font-Size="9pt" HorizontalAlign="Center" 
                                                Width="95px" />
                                            <ItemStyle ForeColor="Black" HorizontalAlign="Center" VerticalAlign="top" />
                                        </telerik:GridDateTimeColumn>
                                        <telerik:GridBoundColumn AllowSorting="true" AutoPostBackOnFilter="true" 
                                            CurrentFilterFunction="NoFilter" DataField="moved_from" 
                                            HeaderText="Category From" SortExpression="moved_from" UniqueName="moved_from">
                                            <HeaderStyle Font-Bold="true" Font-Size="9pt" HorizontalAlign="Center" 
                                                Width="105px" />
                                            <ItemStyle ForeColor="Black" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn AllowSorting="true" AutoPostBackOnFilter="true" 
                                            CurrentFilterFunction="NoFilter" DataField="moved_to" HeaderText="Category To" 
                                            SortExpression="moved_to" UniqueName="moved_to">
                                            <HeaderStyle Font-Bold="true" Font-Size="9pt" HorizontalAlign="Center" 
                                                Width="105px" />
                                            <ItemStyle ForeColor="Black" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn AllowSorting="true" AutoPostBackOnFilter="true" 
                                            CurrentFilterFunction="NoFilter" DataField="response" 
                                            HeaderText="Response Used" SortExpression="response" UniqueName="response">
                                            <HeaderStyle Font-Bold="true" Font-Size="9pt" HorizontalAlign="Center" 
                                                Width="180px" />
                                            <ItemStyle ForeColor="Black" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn AllowSorting="true" AutoPostBackOnFilter="true" 
                                            CurrentFilterFunction="NoFilter" DataField="ar_ref_num" 
                                            HeaderText="AR Ref #" SortExpression="response" UniqueName="ar_ref_num">
                                            <HeaderStyle Font-Bold="true" Font-Size="9pt" HorizontalAlign="Center" 
                                                Width="80px"  />
                                            <ItemStyle ForeColor="Black" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                                <FilterMenu RenderMode="Lightweight">
                                </FilterMenu>
                                <HeaderContextMenu RenderMode="Lightweight">
                                </HeaderContextMenu>
                            </telerik:RadGrid> 
                        </telerik:RadAjaxPanel>
                    </telerik:RadPageView>
                    <telerik:RadPageView ID="pvUserAge" runat="server" >
                        <table>
                            <tr>
                                <td>
                                    <asp:DropDownList ID="ddlCatsUserAge" runat="server" AutoPostBack="True" 
                                        Width="300px">
                                    </asp:DropDownList>
                                </td>
                           </tr>
                           <tr>
                                <td>
                                    <asp:Chart ID="chartUserAge" runat="server" DataSourceID="sdsAge" 
                                        BackColor="SteelBlue" Palette="Bright" Height="450px" Width="1250px">
                                        <Series>
                                            <asp:Series ChartType="Line" Name="Total" XValueMember="ar_rpt_date" 
                                                YValueMembers="score" IsValueShownAsLabel="True" 
                                                CustomProperties="LabelStyle=Top, ShowMarkerLines=True" 
                                                Font="Microsoft Sans Serif, 9.75pt, style=Bold" LabelAngle="75" 
                                                LabelBackColor="LightSteelBlue" LabelBorderColor="Transparent" 
                                                LabelBorderWidth="3" MarkerSize="10" MarkerStyle="Triangle">
                                            </asp:Series>
                                        </Series>
                                        <ChartAreas>
                                            <asp:ChartArea Name="ChartArea1" BackColor="LightSteelBlue" 
                                                BackImageTransparentColor="Transparent">
                                                <AxisY IsStartedFromZero="False">
                                                    <MajorGrid Enabled="False" />
                                                    <LabelStyle Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                                </AxisY>
                                                <AxisX LabelAutoFitStyle="IncreaseFont, DecreaseFont, StaggeredLabels, LabelsAngleStep90, WordWrap" 
                                                    Interval="1" IsLabelAutoFit="False">
                                                    <MajorGrid Enabled="False" />
                                                    <MajorTickMark Enabled="False" />
                                                    <LabelStyle Angle="45" Interval="1" 
                                                        Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                                </AxisX>
                                                <Position Height="91" Width="94" X="3" Y="7" />
                                                <InnerPlotPosition Height="78.22802" Width="91.995" X="5" Y="4" />
                                                <Area3DStyle Inclination="5" Rotation="5" WallWidth="5" />
                                            </asp:ChartArea>
                                        </ChartAreas>
                                        <Titles>
                                            <asp:Title Font="Microsoft Sans Serif, 12pt, style=Bold" 
                                                Name="User Age Scores" Text="User Age Scores - Last 25 Days" ForeColor="White">
                                            </asp:Title>
                                        </Titles>
                                    </asp:Chart>
                                </td>
                            </tr>                                
                        </table>
                    </telerik:RadPageView>
                    <telerik:RadPageView ID="pvUserWork" runat="server">
                        <table>
                            <tr>
                                <td>
                                    <asp:DropDownList ID="ddlCatsUserWork" runat="server" 
                                        Width="300px" AutoPostBack="True">
                                    </asp:DropDownList>
                                </td>
                            </tr>
                            <tr>
                                 <td>
                                    <asp:Chart ID="chartUserWork" runat="server" DataSourceID="sdsWork" 
                                        BackColor="SteelBlue" Palette="Bright" Height="450px" Width="1250px">
                                        <Series>
                                            <asp:Series ChartType="Line" Name="Total" XValueMember="ar_rpt_date" 
                                                YValueMembers="score" IsValueShownAsLabel="True" 
                                                CustomProperties="LabelStyle=Top, ShowMarkerLines=True" 
                                                Font="Microsoft Sans Serif, 9.75pt, style=Bold" LabelAngle="75" 
                                                LabelBackColor="LightSteelBlue" LabelBorderColor="Transparent" 
                                                LabelBorderWidth="3" MarkerSize="10" MarkerStyle="Triangle">
                                            </asp:Series>
                                        </Series>
                                        <ChartAreas>
                                            <asp:ChartArea Name="ChartArea1" BackColor="LightSteelBlue" 
                                                BackImageTransparentColor="Transparent">
                                                <AxisY IsStartedFromZero="False">
                                                    <MajorGrid Enabled="False" />
                                                    <LabelStyle Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                                </AxisY>
                                                <AxisX LabelAutoFitStyle="IncreaseFont, DecreaseFont, StaggeredLabels, LabelsAngleStep90, WordWrap" 
                                                    Interval="1" IsLabelAutoFit="False">
                                                    <MajorGrid Enabled="False" />
                                                    <MajorTickMark Enabled="False" />
                                                    <LabelStyle Angle="45" Interval="1" 
                                                        Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                                </AxisX>
                                                <Position Height="91" Width="94" X="3" Y="7" />
                                                <InnerPlotPosition Height="78.22802" Width="91.995" X="5" Y="4" />
                                                <Area3DStyle Inclination="5" Rotation="5" WallWidth="5" />
                                            </asp:ChartArea>
                                        </ChartAreas>
                                        <Titles>
                                            <asp:Title Font="Microsoft Sans Serif, 12pt, style=Bold" 
                                                Name="User Work Scores" Text="User Work Scores - Last 25 Days" ForeColor="White">
                                            </asp:Title>
                                        </Titles>
                                    </asp:Chart>
                                </td>
                            </tr>
                        </table>                
                    </telerik:RadPageView>
                    <telerik:RadPageView ID="pvUserColl" runat="server" >
                        <asp:Chart ID="chartUserColl" runat="server" DataSourceID="sdsColl" 
                            BackColor="SteelBlue" Palette="Bright" Height="450px" Width="1250px">
                            <Series>
                                <asp:Series ChartType="Line" Name="Total" XValueMember="ar_rpt_date" 
                                    YValueMembers="score" IsValueShownAsLabel="True" 
                                    CustomProperties="LabelStyle=Top, ShowMarkerLines=True" 
                                    Font="Microsoft Sans Serif, 9.75pt, style=Bold" LabelAngle="75" 
                                    LabelBackColor="LightSteelBlue" LabelBorderColor="Transparent" 
                                    LabelBorderWidth="3" MarkerSize="10" MarkerStyle="Triangle">
                                </asp:Series>
                            </Series>
                            <ChartAreas>
                                <asp:ChartArea Name="ChartArea1" BackColor="LightSteelBlue" 
                                    BackImageTransparentColor="Transparent">
                                    <AxisY IsStartedFromZero="False">
                                        <MajorGrid Enabled="False" />
                                        <LabelStyle Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                    </AxisY>
                                    <AxisX LabelAutoFitStyle="IncreaseFont, DecreaseFont, StaggeredLabels, LabelsAngleStep90, WordWrap" 
                                        Interval="1" IsLabelAutoFit="False">
                                        <MajorGrid Enabled="False" />
                                        <MajorTickMark Enabled="False" />
                                        <LabelStyle Angle="45" Interval="1" 
                                            Font="Microsoft Sans Serif, 8pt, style=Bold" ForeColor="White" />
                                    </AxisX>
                                    <Position Height="91" Width="94" X="3" Y="7" />
                                    <InnerPlotPosition Height="78.22802" Width="91.995" X="5" Y="4" />
                                    <Area3DStyle Inclination="5" Rotation="5" WallWidth="5" />
                                </asp:ChartArea>
                            </ChartAreas>
                            <Titles>
                                <asp:Title Font="Microsoft Sans Serif, 12pt, style=Bold" 
                                    Name="User Collection Scores" Text="User Collection Scores - Last 25 Days" ForeColor="White">
                                </asp:Title>
                            </Titles>
                        </asp:Chart>
                    </telerik:RadPageView>
                </telerik:RadMultiPage>
            </telerik:RadPageView>
            <telerik:RadPageView ID="pvOrigRpt" runat="server">
                <table id="tblARDashReport" runat="server">
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblHdrARDate" runat="server" Text="Resolved On From : "></asp:Label>
                        </td>
                        <td valign="top" align="left">
                            <telerik:RadDateTimePicker ID="rdtpResolvedFrom" runat="server" Width="215px" MinDate="1800-01-01"
                                MaxDate="3000-01-01">
                                <DateInput ID="diResolvedFrom" runat="server" DateFormat="MM-dd-yyyy hh:mm:ss tt" TabIndex="1"
                                    DisplayDateFormat="MM-dd-yyyy hh:mm:ss tt" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    ValidationGroup="VgDashBoard">
                                </DateInput>
                            </telerik:RadDateTimePicker>
                            <asp:Label ID="lblManResolvedFrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            <asp:RequiredFieldValidator ID="rfvResolvedFrom" runat="server" ErrorMessage="<br/>Please select Resolved From Date"
                                ForeColor="Red" ControlToValidate="rdtpResolvedFrom" ValidationGroup="VgDashBoard"
                                Display="Dynamic"></asp:RequiredFieldValidator>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top" align="left">
                            <asp:Label ID="lblResolvedOnUpto" runat="server" Text="Resolved On Upto : "></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadDateTimePicker ID="rdtpResolvedUpto" runat="server" Width="215px" MinDate="1800-01-01"
                                MaxDate="3000-01-01">
                                <DateInput ID="diResolvedUpto" runat="server" DateFormat="MM-dd-yyyy hh:mm:ss tt"
                                    DisplayDateFormat="MM-dd-yyyy hh:mm:ss tt" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    TabIndex="2" ValidationGroup="VgDashBoard">
                                </DateInput>
                            </telerik:RadDateTimePicker>
                            <asp:Label ID="lblResolvedUpto" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            <asp:RequiredFieldValidator ID="rfvResolvedUpto" runat="server" ErrorMessage="<br/>Please select Resolved Upto Date"
                                ForeColor="Red" ControlToValidate="rdtpResolvedUpto" ValidationGroup="VgDashBoard"
                                Display="Dynamic"></asp:RequiredFieldValidator>
                            <asp:CustomValidator ID="cvResFromUptoDate" runat="server" ControlToValidate="rdtpResolvedUpto"
                                Display="Dynamic" ValidateEmptyText="true" ErrorMessage="<br/>Resolved Upto Date should be greater than Resolved From Date"
                                ValidationGroup="VgDashBoard" Font-Size="8pt" Font-Names="Verdana" ForeColor="Red"
                                ClientValidationFunction="validate"></asp:CustomValidator>
                        </td>
                    </tr>
                    <tr align="left">
                        <td valign="middle" align="left">
                            <asp:Label ID="lblReport" runat="server" Text="Report Time Zone :"></asp:Label>
                        </td>
                        <td valign="top" align="left">
                            <asp:RadioButtonList ID="rblTimeZoneSelect" runat="server" AutoPostBack="false" RepeatDirection="Horizontal"
                                TabIndex="3" Style="font-family: segoe ui; font-size: 12px; font-weight: normal">
                                <asp:ListItem Value="ASIA/CALCUTTA" Selected="True">INDIA</asp:ListItem>
                                <asp:ListItem Value="US/CENTRAL">DALLAS</asp:ListItem>
                            </asp:RadioButtonList>
                        </td>               
                    </tr>
                    <tr>
                        <td valign="top" align="left">
                            <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ValidationGroup="VgDashBoard"
                                TabIndex="4" OnClientClicking="rbPrint_OnClientClicking" AutoPostBack="false">
                            </telerik:RadButton>
                            <asp:HiddenField ID="hfFileName" runat="server" />
                            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </telerik:RadPageView>
        </telerik:RadMultiPage>
    </div>
    </form>
</body>
</html>
