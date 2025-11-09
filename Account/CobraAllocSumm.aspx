<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CobraAllocSumm.aspx.vb" Inherits="Account_CobraAllocSumm" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCobAllocSumm" runat="server">
    <asp:ScriptManager ID="smCobAllocSumm" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </asp:ScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCobraAllocSumm" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbCobAllocSumm" runat="server">
        <script type="text/javascript" language="javascript">

            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

            // Redirect to WelcomeScreen.aspx
            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            function rcbGroup_SelectedIndexChanged(sender, args) {
                var rtbGroupName = $find("<%= rtbGroupName.ClientID %>");
                var grpname;
                if (sender.get_text() != "")
                    grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                else
                    grpname = "";
                rtbGroupName.set_value(grpname);
                document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
            }          

            function rcbGroup_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbGroupName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    sender.clearSelection();
                }
            }           

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }

            function PreventBackSpaceTemp(sender, e) {
                if (sender.readOnly) {
                    var evt = e || window.event;
                    if (evt) {
                        var keyCode = evt.charCode || evt.keyCode;
                        if (keyCode === 8) {
                            if (evt.preventDefault) {
                                evt.preventDefault();
                            } else {
                                evt.returnValue = false;
                            }
                        }
                    }
                }
            }

            function rcbStatus_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

            function ibSearchGroup_OnClientClick(sender) {
                ucSearchGroup("g.cobra_admin='T'", 'N');
                return false;
            }

            function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                $find("<%= rtbGroupName.ClientID %>").set_value(grp_name);
                document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>_rcbGroup");
                rcbGroup.set_text(grp_num);
            }

            function rbGenerateReport_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("valCbrAllocSumm")) {
                    return false;
                }
                $find('<%= ralpCobraAllocSumm.ClientID %>').show('<%= tblControls.ClientID %>');

                var p_grp_id = document.getElementById("<%= hfGrpID.ClientID %>").value;
                var p_bil_from_date, p_bil_to_date, p_rec_from_date, p_rec_to_date;
                p_bil_from_date = $find("<%= rdpBillPeriod.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                p_bil_to_date = $find("<%= rdpBillToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpRecFromDate.ClientID %>").get_selectedDate() == null)
                    p_rec_from_date = "";
                else
                    p_rec_from_date = $find("<%= rdpRecFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");

                if ($find("<%= rdpRecToDate.ClientID %>").get_selectedDate() == null)
                    p_rec_to_date = "";
                else
                    p_rec_to_date = $find("<%= rdpRecToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");

                var p_status = $find("<%= rcbStatus.ClientID %>").get_value();                
                var rdfparam = "+P_grp_id=" + p_grp_id + "+p_Bill_from_date=" + p_bil_from_date + "+p_bill_to_date=" + p_bil_to_date + "+p_rcv_from_date=" + p_rec_from_date + "+p_rcv_to_date=" + p_rec_to_date + "+p_status=" + p_status;                
                var trdxparam = "+P_BILL_FROM_DATE=" + p_bil_from_date + "+P_BILL_TO_DATE=" + p_bil_to_date + "+P_GRP_ID=" + p_grp_id + "+P_RCV_FROM_DATE=" + p_rec_from_date + "+P_RCV_TO_DATE=" + p_rec_to_date + "+P_STATUS=" + p_status;
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.runTelerikReport(trdxparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                // To call new trdx report via webservice call
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                // To Call  rdf report
                                wsBackStage.GetReportFileName("cobra_alloc_summ", "DELIMITEDDATA", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                        }
                    }
                }
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        // To Call  rdf report
                        wsBackStage.GetReportFileName("cobra_alloc_summ", "DELIMITEDDATA", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                    }
                    else {
                        PageMethods.runTelerikReport(trdxparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                        // To call new trdx report via webservice call
                    }
                }
            }

            function GetReportFileNameSuccess(retVal) {
                retVal = retVal.split("|");
                if (retVal[0] == "SUCCESS") {
                    document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal[0]);
                }
                $find('<%= ralpCobraAllocSumm.ClientID %>').hide('<%= tblControls.ClientID %>');
            }

            function GetReportFileNameFailure(result) {
                $find('<%= ralpCobraAllocSumm.ClientID %>').hide('<%= tblControls.ClientID %>');
                alert(result.get_message());
            }

            function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblControls" runat="server" style="white-space:nowrap;">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td colspan="5">
                                <asp:Label ID="lblMand" runat="server" Text="Mandatory Parameters"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td height="30px">
                                <asp:Label ID="lblBillPeriod" runat="server" Text="Bill Period"></asp:Label>
                            </td>
                            <td width="170px" align="left">
                                <telerik:RadDatePicker ID="rdpBillPeriod" runat="server" CssClass="rsAdvDatePicker"
                                    MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                    Width="100px">
                                    <DateInput ID="diBillPeriod" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1">
                                    </DateInput>
                                </telerik:RadDatePicker>       
                                <asp:Label ID="lblFromMand" runat="server" Text="*" ForeColor="Red"></asp:Label>                                                                                
                            </td>
                            <td>
                                <asp:Label ID="lblBillToDate" runat="server" Text="To"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpBillToDate" runat="server" CssClass="rsAdvDatePicker" MinDate="1900-01-01"
                                    DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="100px">
                                    <DateInput ID="diBillToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2">
                                    </DateInput>
                                </telerik:RadDatePicker>                                   
                                <asp:Label ID="lblToMand" runat="server" Text="*" ForeColor="Red"></asp:Label>                                                     
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2"></td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvBillPeriod" runat="server" ControlToValidate="rdpBillPeriod"
                                    ValidationGroup="valCbrAllocSumm" InitialValue="" ErrorMessage="Please Select From Date"
                                    ForeColor="Red" Display="Dynamic">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td></td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvBillToDate" runat="server" ControlToValidate="rdpBillToDate"
                                    ValidationGroup="valCbrAllocSumm" InitialValue="" ErrorMessage="Please Select To Date"
                                    ForeColor="Red" Display="Dynamic">
                                </asp:RequiredFieldValidator>        
                                <asp:CompareValidator ID="cvBillToDate" runat="server" ControlToValidate="rdpBillToDate"
                                    Type="Date" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="valCbrAllocSumm"
                                    ControlToCompare="rdpBillPeriod" ErrorMessage="To Date should be greater than or equal to From Date"></asp:CompareValidator>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="5">
                                <asp:Label ID="lblOptPara" runat="server" Text="Optional Parameters"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td style="width:20px;">
                                <asp:ImageButton ID="ibSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg" ToolTip="Search Group"
                                                                Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                                <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                            </td>
                            <td height="30px">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group"></asp:Label>
                            </td>
                            <td width="170px" align="left">
                                <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td>
                                <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td height="30px">
                                <asp:Label ID="lblRecFromDate" runat="server" Text="Receipt Period"></asp:Label>
                            </td>
                            <td width="170px" align="left">
                                <telerik:RadDatePicker ID="rdpRecFromDate" runat="server" CssClass="rsAdvDatePicker"
                                    MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                    Width="100px">
                                    <DateInput ID="diRecFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4">
                                    </DateInput>
                                </telerik:RadDatePicker>                                
                            </td>
                            <td>
                                <asp:Label ID="lblRecToDate" runat="server" Text="To Date"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpRecToDate" runat="server" CssClass="rsAdvDatePicker" MinDate="1900-01-01"
                                    DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="100px">
                                    <DateInput ID="diRecToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="5">
                                    </DateInput>
                                </telerik:RadDatePicker>                                
                            </td>
                        </tr>
                        <tr>                                                     
                            <td colspan="4"></td>
                            <td>                                
                                <asp:CompareValidator ID="cvRecToDate" runat="server" ControlToValidate="rdpRecToDate"
                                    Type="Date" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="valCbrAllocSumm"
                                    ControlToCompare="rdpRecFromDate" ErrorMessage="To Date should be greater than or equal to From Date"></asp:CompareValidator>
                            </td>
                        </tr>    
                        <tr>
                            <td></td>
                            <td>
                                <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                            </td>
                            <td colspan="3">
                            <telerik:RadComboBox ID="rcbStatus" runat="server" MarkFirstMatch="true" EmptyMessage="Select"
                                    HighlightTemplatedItems="true" Filter="StartsWith"
                                    TabIndex="6" OnClientKeyPressing="rcbStatus_OnClientKeyPressing" Width="150px">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" Selected="true"/>
                                        <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" />
                                        <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                        <telerik:RadComboBoxItem runat="server" Text="CREDITED" Value="CREDITED"/>
                                        <telerik:RadComboBoxItem runat="server" Text="RECONCILED" Value="RECONCILED" />                                        
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                        </tr>                                        
                    </table>                    
                    <table>
                        <tr>
                            <td style="width:215px;"></td>
                            <td>
                                <telerik:RadButton ID="rbGenerateReport" runat="server" Text="Generate Report" ValidationGroup="valCbrAllocSumm" TabIndex="7"
                                    AutoPostBack="false" OnClientClicking="rbGenerateReport_OnClientClicking">
                                </telerik:RadButton>
                                <asp:HiddenField ID="hfGrpID" runat="server" Value=""/>                                
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
                                <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                                 <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
