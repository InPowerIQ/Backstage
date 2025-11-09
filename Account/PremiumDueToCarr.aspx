<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PremiumDueToCarr.aspx.vb"
    Inherits="Account_PremiumDueToCarr" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucParties.ascx" TagName="ucParties" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPremDueToCarr" runat="server">    
    <asp:ScriptManager ID="smPremDueToCarr" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </asp:ScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPremDueToCarr" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbPremDueToCarr" runat="server">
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

            function ibSearchGroup_OnClientClick(sender) {
                ucSearchGroup('', 'N');
                return false;
            }

            function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                $find("<%= rtbGroupName.ClientID %>").set_value(grp_name);
                var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>_rcbGroup");
                rcbGroup.set_text(grp_num);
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

           function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                var rtbGroupName = $find("<%= rtbGroupName.ClientID %>");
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
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    $find("<%= rtbGroupName.ClientID %>").set_value("");
                    sender.clearSelection();
                }
            }

            function rcbParties_OnClientSelectedIndexChanged(sender, args) {
                if (args.get_item() != null) {
                    document.getElementById("<%= hfPtyId.ClientID %>").value = sender.get_value();
                    sender.set_text(args.get_item().get_attributes().getAttribute("name"));                    
                }
            }

            function rcbParties_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    document.getElementById("<%= hfPtyId.ClientID %>").value = "";
                    sender.clearSelection();
                }                
            }

            function rbGenRep_OnClientClicking(sender, args) {
                var hfPtyId = document.getElementById("<%= hfPtyId.ClientID %>").value;
                if (hfPtyId == "") {
                    alert("Please select Carrier!");
                    return false;
                }
                if (!Page_ClientValidate("valPremDueToCarr")) {
                    return false;

                }
                else {
                    $find('<%= ralpPremDueToCarr.ClientID %>').show('<%= tblPremDuetoCarrier.ClientID %>');
                    var result;
                    var reportname;
                    var paramlist;
                    var rntbBillMonth = $find("<%= rntbBillMonth.ClientID %>").get_value();
                    var rntbBillYear = $find("<%= rntbBillYear.ClientID %>").get_value();
                    var p_bill_date = new Date(rntbBillMonth + "-01-" + rntbBillYear).format("MM-dd-yyyy");
                    var hfGrpID = document.getElementById("hfGrpID").value;
                    var hfPtyId = document.getElementById("hfPtyId").value;
                    paramlist = "+p_bill_date=" + p_bill_date + "+P_grp_id=" + hfGrpID + "+p_carrier_pty_id=" + hfPtyId;
                    var trdxparamlist= "+P_BILL_DATE=" + p_bill_date + "+P_GRP_ID=" + hfGrpID + "+P_CARRIER_PTY_ID=" + hfPtyId;
                    //Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunPremiumDueToCarrReport(trdxparamlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("premium_due_to_carrier", "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("premium_due_to_carrier", "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                        else {
                            PageMethods.RunPremiumDueToCarrReport(trdxparamlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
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
                    alert(retVal[1]);
                }
                $find('<%= ralpPremDueToCarr.ClientID %>').hide('<%= tblPremDuetoCarrier.ClientID %>');
            }

            function GetReportFileNameFailure(result) {
                $find('<%= ralpPremDueToCarr.ClientID %>').hide('<%= tblPremDuetoCarrier.ClientID %>');
                alert(result.get_message());
            }

            function rntbBillYear_OnBlur(sender, args) {
                var year = sender.get_value();
                if (parseInt(year) < 1900 || parseInt(year) > 3000) {
                    alert("The year should be in the format 'YYYY'");
                    sender.focus();
                }
            }

            function rntbBillMonth_OnBlur(sender, args) {
                var month = sender.get_value();
                if (parseInt(month) < 1 || parseInt(month) > 12) {
                    alert("The month should be from 1 to 12");
                    sender.focus();
                }
            }

            //search option

            function ibSearchCarrier_OnClientClick(sender, args) {
                var grid = $find("<%= rgCarrier.ClientID %>");
                $find("<%= rtbPartyNum.ClientID %>").set_value("");
                $find("<%= rtbPartyName.ClientID %>").set_value("");               
                BindEmptyGrid();
                $find("<%= rwCarrier.ClientID %>").show();
                return false;
            }

            function BindEmptyGrid() {
                var rgCarrier = $find("<%= rgCarrier.ClientID %>").get_masterTableView();
                rgCarrier.clearSelectedItems();
                rgCarrier.set_dataSource(new Array());
                rgCarrier.dataBind();
                rgCarrier_OnGridCreated($find("<%= rgCarrier.ClientID %>"), '');
            }

            function rbFindButton_OnClientClicking(sender, args) {
                var rtbPartyNum = $find("<%= rtbPartyNum.ClientID %>").get_value();
                var rtbPartyName = $find("<%= rtbPartyName.ClientID %>").get_value();                
                if (rtbPartyNum == "" && rtbPartyName=="") {
                    alert("Please enter Search Condition");
                }
                else
                    BindCarrierGrid();
                args.set_cancel(true);
            }

            function BindCarrierGrid() {
                var rtbPartyNum = $find("<%= rtbPartyNum.ClientID %>").get_value();
                var rtbPartyName = $find("<%= rtbPartyName.ClientID %>").get_value();
                var sortExpressions = $find("<%= rgCarrier.ClientID %>").get_masterTableView().get_sortExpressions();
                var filterExpression = "";
                if (rtbPartyNum != "")
                    filterExpression = "AND p.pty_num like '" + rtbPartyNum + "%'";
                if (rtbPartyName != "") {
                    filterExpression = filterExpression + "AND p.name like '" + rtbPartyName + "%'";
                }
                sortExpressionsAsSQL = sortExpressions.toString();
                $find("<%= ralpPremDueCarr.ClientID %>").show("<%= tblFind.ClientID %>");
                PageMethods.GetParties(sortExpressionsAsSQL, filterExpression, GetPartiesSuccess, GetPartiesFailure);
                return false;
            }

            function GetPartiesSuccess(CarrierList) {
                var rgCarrier = $find("<%= rgCarrier.ClientID %>").get_masterTableView();
                if (CarrierList.length > 0) {
                    if (CarrierList[0].ErrMsg == "SUCCESS") {
                        rgCarrier.clearSelectedItems();
                        rgCarrier.set_virtualItemCount(CarrierList[0].RowCount);
                        rgCarrier.set_dataSource(CarrierList)
                        rgCarrier.dataBind();

                        //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                        var grid = $find("<%= rgCarrier.ClientID %>");
                        var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                        for (var i = 0; i < altRow.length; i++) {
                            altRow[i].style.background = "#E0E0E0";
                        }
                        rgCarrier_OnGridCreated($find('<%= rgCarrier.ClientID %>'), '');
                    }
                    else {
                        alert(CarrierList[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyGrid();
                }

                $find("<%= rwCarrier.ClientID %>").set_height(document.getElementById("<%= tblFind.ClientID %>").clientHeight + 50 + "px");
                $find("<%= rwCarrier.ClientID %>").set_width(document.getElementById("<%= rgCarrier.ClientID %>").clientWidth + 30 + "px");
                $find("<%= ralpPremDueCarr.ClientID %>").hide("<%= tblFind.ClientID %>");
            }

            function GetPartiesFailure(result) {
                alert(result.get_message());
            }

            function rgCarrier_OnGridCreated(sender, args) {
                var browserWinHeight = document.body.clientHeight;
                if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var decideHeight = browserWinHeight / 2;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function rgCarrier_OnCommand(sender, args) {
                args.set_cancel(true);
                var rtbPartyNum = $find("<%= rtbPartyNum.ClientID %>").get_value();
                var rtbPartyName = $find("<%= rtbPartyName.ClientID %>").get_value();
                if (rtbPartyNum == "" && rtbPartyName == "") {
                    BindEmptyGrid();
                }
                else
                    BindCarrierGrid();
            }

            function rgCarrier_OnRowSelected(sender, args) {
                document.getElementById("<%= hfPtyId.ClientID %>").value = $find("<%= rgCarrier.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("pty_id");
                var rcbParties = $find("<%= ucParties.ClientID %>_rcbParties");
                rcbParties.set_text(args.get_item()._dataItem.Name);
                $find("<%= rwCarrier.ClientID %>").close();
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
    <table id="tblPremDuetoCarrier" runat="server" >
    <tr>
    <td>
        <table id="tblPremDueToCarr" runat="server" width="100%" style="white-space: nowrap;">
            <tr>
                <td height="25px" style="width: 20px;">
                </td>
                <td style="width: 60px;">
                    <asp:Label ID="lblBillYear" runat="server" Text="Bill Year"></asp:Label>
                </td>
                <td style="width: 150px;">
                    <telerik:RadNumericTextBox ID="rntbBillYear" runat="server" Width="100px" TabIndex="1">
                        <NumberFormat DecimalDigits="0" GroupSeparator=""/>
                        <ClientEvents OnBlur="rntbBillYear_OnBlur" />
                    </telerik:RadNumericTextBox>
                    <asp:Label ID="lblMandYear" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
                <td style="width: 75px;">
                    <asp:Label ID="lblBillMonth" runat="server" Text="Month"></asp:Label>
                </td>
                <td>
                    <telerik:RadNumericTextBox ID="rntbBillMonth" runat="server" Width="100px" TabIndex="2">
                        <NumberFormat DecimalDigits="0" GroupSeparator=""/>
                        <ClientEvents OnBlur="rntbBillMonth_OnBlur" />
                    </telerik:RadNumericTextBox>
                    <asp:Label ID="lblMandMonth" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="2"></td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvBillYear" runat="server" ControlToValidate="rntbBillYear"
                        ValidationGroup="valPremDueToCarr" InitialValue="" ErrorMessage="Please enter Year"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                </td>
                <td></td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvBillMonth" runat="server" ControlToValidate="rntbBillMonth"
                        ValidationGroup="valPremDueToCarr" InitialValue="" ErrorMessage="Please enter Month"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:ImageButton ID="ibSearchCarrier" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                        ToolTip="Search Carrier" Width="18px" Height="18px" OnClientClick="return ibSearchCarrier_OnClientClick(this);" />
                </td>
                <td>
                    <asp:Label ID="lblCarrier" runat="server" Text="Carrier"></asp:Label>
                </td>
                <td colspan="4">
                    <uc:ucParties ID="ucParties" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <asp:ImageButton ID="ibSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                        ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                    <uc:ucsearchgroup id="ucSearchGroup" runat="server" />
                </td>
                <td height="30px">
                    <asp:Label ID="lblToGroup" runat="server" Text="Group No."></asp:Label>
                </td>
                <td width="160px" align="left">
                    <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                </td>
                <td>
                    <asp:Label ID="lblToGrpName" runat="server" Text="Group Name"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="250px" onkeydown="PreventBackSpaceTemp(this, event);"
                        ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                    </telerik:RadTextBox>
                    <asp:HiddenField ID="hfPtyId" runat="server" Value="" />
                    <asp:HiddenField ID="hfGrpID" runat="server" Value="" />
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td style="width:188px;"></td>
                <td>
                    <telerik:RadButton ID="rbGenRep" Text="Generate Report" runat="server" TabIndex="5" OnClientClicking="rbGenRep_OnClientClicking"
                        ValidationGroup="valPremDueToCarr" AutoPostBack="false" >
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" />
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwCarrier" runat="server" AutoSize="True" Behaviors="Close, Move"
    Modal="True" Title="Carrier" VisibleStatusbar="false" KeepInScreenBounds="true">
    <ContentTemplate>
        <table id="tblFind" runat="server" width="100%" style="white-space: nowrap; table-layout: fixed;">
            <tr>
                <td style="width: 20px;">
                </td>
                <td style="width: 70px;">
                    <asp:Label ID="lblPartyNum" runat="server" Text="Party Num"></asp:Label>
                </td>
                <td style="width: 140px;">
                    <telerik:RadTextBox ID="rtbPartyNum" runat="server" TabIndex="31" Width="100px">
                    </telerik:RadTextBox>
                </td>
                <td style="width: 50px;">
                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                </td>
                <td style="width: 120px;">
                    <telerik:RadTextBox ID="rtbPartyName" runat="server" TabIndex="32">
                    </telerik:RadTextBox>
                </td>         
                <td></td>       
            </tr>
            <tr align="center">
                <td colspan="6">
                    <telerik:RadButton ID="rbFindButton" Text="Find Carrier" runat="server" OnClientClicking="rbFindButton_OnClientClicking" TabIndex="33">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="6">
                    <telerik:RadGrid ID="rgCarrier" runat="server" AllowFilteringByColumn="false" AllowPaging="false"
                        AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                        Width="500px" AllowMultiRowSelection="false">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings ClientEvents-OnCommand="rgCarrier_OnCommand" ClientEvents-OnRowSelected="rgCarrier_OnRowSelected"
                            ClientEvents-OnGridCreated="rgCarrier_OnGridCreated">
                            <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                            TableLayout="Fixed" ClientDataKeyNames="pty_id" Width="480px">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="pty_num" FilterControlAltText="Filter pty_num column"
                                    HeaderText="Party Num" SortExpression="pty_num" UniqueName="pty_num">                                   
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="150px"/>
                                    <ItemStyle HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Name" FilterControlAltText="Filter Name column"
                                    HeaderText="Name" SortExpression="Name" UniqueName="Name">                                    
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" />
                                    <ItemStyle HorizontalAlign="Left" Wrap="false" />
                                </telerik:GridBoundColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                        <HeaderContextMenu EnableImageSprites="true" CssClass="GridContextMenu GridContextMenu_Default">
                        </HeaderContextMenu>
                    </telerik:RadGrid>
                    <telerik:RadAjaxLoadingPanel ID="ralpPremDueCarr" runat="server">
                    </telerik:RadAjaxLoadingPanel>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
    </td>
    </tr>
    </table>
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </div>
    </form>
</body>
</html>
