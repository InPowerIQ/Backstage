<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CustomerServiceResolution.aspx.vb"
    Inherits="ReportsMenu_CustomerServiceResolution" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <telerik:RadScriptBlock ID="rsbCustomerServiceResolution" runat="server">
        <script type="text/javascript">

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


            function CustomerServiceResolution_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }


            function rbReport_OnClientClicking(sender, args) {
                var rdpResolverFromDate = $find("<%= rdpResolverFromDate.clientID %>").get_dateInput().get_selectedDate();
                var rdpResolverToDate = $find("<%= rdpResolverToDate.clientID %>").get_dateInput().get_selectedDate();

                if (rdpResolverFromDate == null && rdpResolverToDate != null) {
                    alert('Please enter From Date');
                    args.set_cancel(true);
                }
                else if (rdpResolverToDate == null && rdpResolverFromDate != null) {
                    alert('Please enter To Date');
                    args.set_cancel(true);
                }

                else if (rdpResolverFromDate > rdpResolverToDate) {
                    alert('Please check the Date Range');
                    args.set_cancel(true);
                }

                if ($find("<%= rcbCallType.clientID %>").get_value() != "" && $find("<%= rtbStartsWith.clientID %>").get_value() != "") {
                    alert("Please Either select the Call Type OR enter the Call Type Starts With");
                    args.set_cancel(true);
                }
            }

            function rcbOrgUsers_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearItems();
                    sender.clearSelection();
                }
            }

            function rcbCallType_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearItems();
                    sender.clearSelection();
                }
            }


            function rbReport_OnClientClicked(sender, args) {
                $find("<%= ralpCustomerServiceResolution.ClientID %>").show("<%= tblCustomerServiceResolution.ClientID%>");
                var rdfparamList = "+P_RESOLVER_ID=" + $find("<%= rcbOrgUsers.ClientID%>").get_value() +
                                   "+P_STATUS=" + $find("<%= rcbCallStatus.ClientID %>").get_value() +
                // Updated By Vignesh Babu.S.S on 11-16-2016 
                                   "+P_CST_CALL_TYP_CODE=" + (($find("<%= rtbStartsWith.ClientId%>").get_value() == "") ? (($find("<%=rcbCallType.ClientID %>").get_text() != "Select")? $find("<%=rcbCallType.ClientID %>").get_text().replace(/ /g,"~") : "") : $find("<%= rtbStartsWith.ClientID%>").get_value().toUpperCase().replace(/ /g,"~")) +
                                   "+P_AGING=" + $find("<%= rntbAging.ClientID %>").get_value() +
                                   (($find("<%=rdpInitCallFrom.ClientID %>").get_selectedDate() != null) ? "+P_FROM_INIT_DATE=" + $find("<%= rdpInitCallFrom.ClientID%>").get_selectedDate().format("dd-MMM-yyyyHH:mm:ss").toUpperCase() : "") +
                                   (($find("<%=rdpUpto.ClientID %>").get_selectedDate() != null) ? "+P_UPTO_INIT_DATE=" + $find("<%= rdpUpto.ClientID%>").get_selectedDate().format("dd-MMM-yy23:59:59").toUpperCase() : "") +
                                   "+P_RESOLVER_FROM_DATE=" + (($find("<%=rdpResolverFromDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpResolverFromDate.ClientID%>").get_selectedDate().format("dd-MMM-yy").toUpperCase() : "") +
                                   "+P_RESOLVER_TO_DATE=" + (($find("<%=rdpResolverToDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpResolverToDate.ClientID%>").get_selectedDate().format("dd-MMM-yy").toUpperCase() : "");
                
                var trdxparamList = "+P_RESOLVER_ID=" + $find("<%= rcbOrgUsers.ClientID%>").get_value() +
                                    "+P_STATUS=" + $find("<%= rcbCallStatus.ClientID %>").get_value() +
                                    "+P_CST_CALL_TYP_CODE=" + (($find("<%= rtbStartsWith.ClientId%>").get_value() == "") ? (($find("<%=rcbCallType.ClientID %>").get_text() != "Select") ? $find("<%=rcbCallType.ClientID %>").get_text().replace(/ /g,"~") : "") : $find("<%= rtbStartsWith.ClientID%>").get_value().toUpperCase().replace(/ /g,"~")) +
                                    "+P_AGING=" + $find("<%= rntbAging.ClientID %>").get_value() +
                                    (($find("<%=rdpInitCallFrom.ClientID %>").get_selectedDate() != null) ? "+P_FROM_INIT_DATE=" + $find("<%= rdpInitCallFrom.ClientID%>").get_selectedDate().format("dd-MMM-yyyy HH:mm:ss").toUpperCase() : "") +
                                    (($find("<%=rdpUpto.ClientID %>").get_selectedDate() != null) ? "+P_UPTO_INIT_DATE=" + $find("<%= rdpUpto.ClientID%>").get_selectedDate().format("dd-MMM-yyyy 23:59:59").toUpperCase() : "") +
                                    "+P_RESOLVER_FROM_DATE=" + (($find("<%=rdpResolverFromDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpResolverFromDate.ClientID%>").get_selectedDate().format("dd-MMM-yy").toUpperCase() : "") +
                                    "+P_RESOLVER_TO_DATE=" + (($find("<%=rdpResolverToDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpResolverToDate.ClientID%>").get_selectedDate().format("dd-MMM-yy").toUpperCase() : "");
                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                // If NewTechnolgy and rdf radio buttons are created   
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunCustServListReport(trdxparamList, RunReportSuccess, RunReportFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("cust_serv_list", "PDF", rdfparamList, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("cust_serv_list", "PDF", rdfparamList, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunCustServListReport(trdxparamList, RunReportSuccess, RunReportFailure);
                    }
                }
            }


            function RunReportSuccess(retval) {

                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%=rbFile.ClientID %>").click();
                }

                else {
                    alert(retval.split("|")[1]);
                }
                $find('<%= ralpCustomerServiceResolution.ClientID %>').hide('<%= tblCustomerServiceResolution.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpCustomerServiceResolution.ClientID %>').hide('<%= tblCustomerServiceResolution.ClientID %>');
                alert(retval.get_message());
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
    <form id="frmCustomerServiceResolution" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpCustomerServiceResolution" runat="server" />
    <telerik:RadScriptManager ID="rsmCustomerServiceResolution" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <table id="tblCustomerServiceResolution" runat="server">
        <tr>
            <td>
                <table>
                    <tr>
                        <td>
                            <asp:Label runat="server" ID="lblResolver" Width="110px" Text="Resolver"></asp:Label>
                        </td>
                        <td style="width: 180px">
                            <telerik:RadComboBox ID="rcbOrgUsers" runat="server" Height="200" Width="150px" DataTextField="username"
                                MarkFirstMatch="true" OnClientKeyPressing="CustomerServiceResolution_OnClientKeyPressing"
                                Filter="StartsWith" OnClientDropDownClosed="rcbOrgUsers_OnClientDropDownClosed"
                                DataValueField="org_usr_id" DropDownWidth="550" EmptyMessage="Select" TabIndex="1"
                                HighlightTemplatedItems="true" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true"
                                DataSourceID="sdsOrgUsers">
                                <HeaderTemplate>
                                    <table style="width: 515px" cellspacing="0" cellpadding="0">
                                        <tr>
                                            <td style="width: 155px;" valign="top">
                                                <asp:Label ID="lblHeaderUsername" runat="server" Width="150px" Text="Username"></asp:Label>
                                            </td>
                                            <td style="width: 155px;" valign="top">
                                                <asp:Label ID="lblHeaderLastName" runat="server" Width="150px" Text="Last Name"></asp:Label>
                                            </td>
                                            <td style="width: 205px;" valign="top">
                                                <asp:Label ID="lblHeaderFirstName" runat="server" Width="200px" Text="First Name"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ItemTemplate>
                                    <table style="width: 515px" cellspacing="0" cellpadding="0">
                                        <tr>
                                            <td style="width: 155px;" valign="top">
                                                <asp:Label ID="lblItemUsername" runat="server" SkinID="NoBold" Width="150px" Text='<%#Eval("username")%>'></asp:Label>
                                            </td>
                                            <td style="width: 155px;" valign="top">
                                                <asp:Label ID="lblItemLastName" runat="server" SkinID="NoBold" Width="150px" Text='<%#Eval("last_name")%>'></asp:Label>
                                            </td>
                                            <td style="width: 205px;" valign="top">
                                                <asp:Label ID="lblItemFirstName" runat="server" SkinID="NoBold" Width="200px" Text='<%#Eval("first_name")%>'></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </ItemTemplate>
                            </telerik:RadComboBox>
                            <asp:SqlDataSource ID="sdsOrgUsers" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT 
                                                      ou.org_usr_id
                                                    , ou.username
                                                    , ou.last_name
                                                    , ou.first_name
                                               FROM 
                                                      organization_users ou  
                                               ORDER BY            
                                                      ou.username ASC"></asp:SqlDataSource>
                        </td>
                        <td>
                            <asp:Label runat="server" ID="lblCallStatus" Width="110px" Style="padding-left: 20px"
                                Text="Call Status"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox runat="server" ID="rcbCallStatus" Width="150px" TabIndex="2"
                                OnClientKeyPressing="CustomerServiceResolution_OnClientKeyPressing">
                                <Items>
                                    <telerik:RadComboBoxItem runat="server" Text="" Value="" />
                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="NULL" />
                                    <telerik:RadComboBoxItem runat="server" Text="Initiated" Value="INITIATED" />
                                    <telerik:RadComboBoxItem runat="server" Text="Resolved" Value="RESOLVED" />
                                </Items>
                            </telerik:RadComboBox>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:Label runat="server" ID="lblCallType" Width="110px" Text="Call Type"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox ID="rcbCallType" runat="server" Height="200" Width="150px" DataTextField="cst_call_typ_code"
                                MarkFirstMatch="true" OnClientKeyPressing="CustomerServiceResolution_OnClientKeyPressing"
                                OnClientDropDownClosed="rcbCallType_OnClientDropDownClosed" Filter="StartsWith"
                                DataValueField="cst_call_typ_id" DropDownWidth="820" EmptyMessage="Select" TabIndex="3"
                                HighlightTemplatedItems="true" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true"
                                DataSourceID="sdsCallType">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <th style="width: 120px;" valign="top" align="left">
                                                <asp:Label ID="lblCstCallTypCode" runat="server" Text="Type"></asp:Label>
                                            </th>
                                            <th style="width: 250px;" valign="top" align="left">
                                                <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                            </th>
                                            <th style="width: 150px;" valign="top" align="left">
                                                <asp:Label ID="lblNeedsResolutionFlag" runat="server" Text="Resolve?"></asp:Label>
                                            </th>
                                            <th style="width: 140px;" valign="top" align="left">
                                                <asp:Label ID="lblNeedsOurCorrFlag" runat="server" Text="Out Corrres?"></asp:Label>
                                            </th>
                                            <th style="width: 100px;" valign="top" align="left">
                                                <asp:Label ID="lblUserName" runat="server" Text="Username"></asp:Label>
                                            </th>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ItemTemplate>
                                    <table>
                                        <tr>
                                            <td style="width: 120px;" valign="top">
                                                <asp:Label ID="lblItemCstCallTypCode" runat="server" SkinID="NoBold" Text='<%#Eval("cst_call_typ_code")%>'></asp:Label>
                                            </td>
                                            <td style="width: 250px;" valign="top">
                                                <asp:Label ID="lblItemDescription" runat="server" SkinID="NoBold" Text='<%#Eval("description")%>'></asp:Label>
                                            </td>
                                            <td style="width: 150px;" valign="top">
                                                <asp:Label ID="lblItemNeedsResolutionFlag" runat="server" SkinID="NoBold" Text='<%#Eval("needs_resolution_flag")%>'></asp:Label>
                                            </td>
                                            <td style="width: 140px;" valign="top">
                                                <asp:Label ID="lblItemNeedsOurCorrFlag" runat="server" SkinID="NoBold" Text='<%#Eval("needs_out_corr_flag")%>'></asp:Label>
                                            </td>
                                            <td style="width: 100px;" valign="top">
                                                <asp:Label ID="lblUserName" runat="server" SkinID="NoBold" Text='<%#Eval("username")%>'></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </ItemTemplate>
                            </telerik:RadComboBox>
                            <asp:SqlDataSource ID="sdsCallType" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="                SELECT 
                                                                      csct.cst_call_typ_id
                                                                    , csct.cst_call_typ_code
                                                                    , csct.description
                                                                    , csct.needs_resolution_flag
                                                                    , csct.needs_out_corr_flag
                                                                    , csct.def_supr_usr_id
                                                                    , ou.username
                                                               FROM 
                                                                    cust_service_call_types csct 
                                                                    LEFT JOIN  organization_users ou ON (ou.org_usr_id=csct.def_supr_usr_id)
                                                               ORDER BY            
                                                                    csct.cst_call_typ_code ASC"></asp:SqlDataSource>
                        </td>
                        <td>
                            <asp:Label runat="server" Width="90px" ID="StartsWith" Text="Starts with"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox runat="server" ID="rtbStartsWith" Width="150px" TabIndex="4"
                                Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);"
                                ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top">
                            <asp:Label runat="server" ID="lblAging" Text="Aging ( in Days )" Width="110px"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadNumericTextBox runat="server" ID="rntbAging" Width="150px" TabIndex="5"
                                Value="0" EnabledStyle-HorizontalAlign="Right" MinValue="0" NumberFormat-DecimalDigits="0"
                                ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadNumericTextBox>
                        </td>
                        <td style="white-space: nowrap" valign="top">
                            <asp:Label ID="lblInitCallFrom" Width="90px" Text="Initiated Call From :" runat="server"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadDatePicker runat="server" ID="rdpInitCallFrom" Width="100px" MaxDate="01-01-3000"
                                MinDate="01-01-1800" DateInput-DateFormat="MM-dd-yyyy" DateInput-TabIndex="6">
                                <DateInput ID="DateInput1" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </DateInput>
                            </telerik:RadDatePicker>
                        </td>
                        <td valign="top">
                            <asp:Label ID="lblUpto" Width="40px" Text="Upto :" runat="server"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadDatePicker runat="server" ID="rdpUpto" Width="100px" MaxDate="01-01-3000"
                                MinDate="01-01-1800" DateInput-DateFormat="MM-dd-yyyy" DateInput-TabIndex="7">
                                <DateInput ID="DateInput2" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </DateInput>
                            </telerik:RadDatePicker>
                            <asp:CompareValidator ID="cvUpto" runat="server" ControlToValidate="rdpUpto" Operator="GreaterThanEqual"
                                Display="Dynamic" ValidationGroup="vgCustomerServiceResolution" ForeColor="Red"
                                Type="Date" ControlToCompare="rdpInitCallFrom" ErrorMessage="<br/>Please Check the Date Range">
                            </asp:CompareValidator>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap" valign="top">
                            <asp:Label ID="lblResolverFromDate" Width="110px" Text="Resolver From Date" runat="server"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadDatePicker runat="server" ID="rdpResolverFromDate" Width="100px" MaxDate="01-01-3000"
                                MinDate="01-01-1800" DateInput-DateFormat="MM-dd-yyyy" DateInput-TabIndex="8">
                                <DateInput ID="DateInput3" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </DateInput>
                            </telerik:RadDatePicker>
                        </td>
                        <td style="white-space: nowrap" valign="top">
                            <asp:Label ID="lblResolverToDate" Width="90px" Text="Resolver To Date" runat="server"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadDatePicker runat="server" ID="rdpResolverToDate" Width="100px" MaxDate="01-01-3000"
                                MinDate="01-01-1800" DateInput-DateFormat="MM-dd-yyyy" DateInput-TabIndex="9">
                                <DateInput ID="DateInput4" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </DateInput>
                            </telerik:RadDatePicker>
                            <asp:CompareValidator ID="cvResolverToDate" runat="server" ControlToValidate="rdpResolverToDate"
                                Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="vgCustomerServiceResolution"
                                ForeColor="Red" Type="Date" ControlToCompare="rdpResolverFromDate" ErrorMessage="<br/>Please Check the Date Range">
                            </asp:CompareValidator>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td align="right" valign="top">
                <table>
                    <tr>
                        <td colspan="6" align="right">
                            <telerik:RadButton runat="server" ID="rbReport" Text="Report" TabIndex="10" OnClientClicking="rbReport_OnClientClicking"
                                ToolTip="Enter The Value for Report" Width="80px" OnClientClicked="rbReport_OnClientClicked"
                                ValidationGroup="vgCustomerServiceResolution">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    <asp:HiddenField ID="hfParam" runat="server" />
    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </form>
</body>
</html>
