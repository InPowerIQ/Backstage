<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CopyWellnessSurveys.aspx.vb" Inherits="PM_CopyWellnessSurveys" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCopyWellnessSurveys" runat="server">
        <telerik:RadScriptManager ID="rsmCopyWellnessSurveys" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpWellnessSurveys" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsWellnessSurveys" runat="server">
            <script type="text/javascript" language="javascript">
                var alertFlag = 'YES';

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    BindEmptySurveys();

                    var rgWellnessSurveys = $find("<%= rgWellnessSurveys.ClientID %>");
                    rgWellnessSurveys.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgWellnessSurveys.get_element(), "lnkClearFilter").style.display = "none";
                }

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
                    if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                        args.set_cancel(true);
                    }
                }

                function rgWellnessSurveys_OnGridCreated(sender, args) {
                    var browserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }

                    var decidedHt = browserWinHeight * 0.6;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function rgWellnessSurveys_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if ($find("<%= rcbGroup.ClientID %>").get_value() == "") {
                            BindEmptySurveys();
                        }
                        else {
                            BindSurveys();
                        }
                    }
                }

                function lnkShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rcbGroup.ClientID %>").get_value() == "") {
                            alert("Please Select the Source group")
                        }
                        else {
                            $find("<%= rgWellnessSurveys.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgWellnessSurveys.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                            rgWellnessSurveys_OnGridCreated($find("<%= rgWellnessSurveys.ClientID %>"), '');
                        }
                    }
                    else {
                        $find("<%= rgWellnessSurveys.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgWellnessSurveys.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                        ClearFilter();
                    }
                    rgWellnessSurveys_OnGridCreated($find("<%= rgWellnessSurveys.ClientID %>"), '');
                    return false;
                }

                function lnkClearFilter_OnClientClick(sender) {
                    ClearFilter();
                    return false;
                }

                function ClearFilter() {
                    var rgWellnessSurveys = $find("<%= rgWellnessSurveys.ClientID %>");
                    var filterRow = $telerik.$(rgWellnessSurveys.get_element()).find(".rgFilterRow");
                    var description = $telerik.findElement(filterRow[0], "description");
                    rgWellnessSurveys.get_masterTableView().get_filterExpressions().clear();
                    if (description.value != "") {
                        var rgWellnessSurveys = $find("<%= rgWellnessSurveys.ClientID %>").get_masterTableView();
                        if (!$find("<%= rcbGroup.ClientID %>").get_value() == "") {
                            BindSurveys();
                        }
                        else {
                            BindEmptySurveys();
                        }
                    }
                    description.value = "";
                }

                function imgRefresh_OnClientClick(sender, args) {
                    if ($find("<%= rcbGroup.ClientID %>").get_value() == "") {
                        alert("Please Select the Source group")
                    }
                    else {
                        BindSurveys();
                    }
                    return false;
                }

                function Group_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Session Expired");
                                return false;
                            }
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function BindEmptySurveys() {
                    var rgWellnessSurveys = $find("<%= rgWellnessSurveys.ClientID %>").get_masterTableView();
                    rgWellnessSurveys.clearSelectedItems();
                    rgWellnessSurveys.set_virtualItemCount(0);
                    rgWellnessSurveys.set_dataSource(new Array());
                    rgWellnessSurveys.dataBind();
                    rgWellnessSurveys_OnGridCreated($find("<%= rgWellnessSurveys.ClientID %>"), '');
                    return false;
                }

                function BindSurveys() {
                    $find("<%=ralpWellnessSurveys.ClientID %>").show("<%=tblWellnessSurveys.ClientID %>");
                    var masterTableView = $find("<%= rgWellnessSurveys.ClientID %>").get_masterTableView();
                    var appview = $telerik.findControl(document, "rcbApplication").get_value();
                    if (masterTableView != null) {
                        PageMethods.GetRecordForms($find("<%= rcbGroup.ClientID %>").get_value(), appview, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetRecordFormsSuccess, GetRecordFormsFailure);
                        return false;
                    }
                }

                function GetRecordFormsSuccess(result) {
                    var rgWellnessSurveys = $find("<%= rgWellnessSurveys.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgWellnessSurveys.set_virtualItemCount(result[0].RowCount);
                            rgWellnessSurveys.set_dataSource(result);
                            rgWellnessSurveys.dataBind();
                            rgWellnessSurveys_OnGridCreated($find("<%= rgWellnessSurveys.ClientID %>"), '');
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptySurveys();
                        $find("<%= ralpWellnessSurveys.ClientID %>").hide("<%= tblWellnessSurveys.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpWellnessSurveys.ClientID %>").hide("<%= tblWellnessSurveys.ClientID %>");
                    return false;
                }


                function GetRecordFormsFailure(result) {
                    $find("<%= ralpWellnessSurveys.ClientID %>").hide("<%= tblWellnessSurveys.ClientID %>");
                    alert(result.get_message());
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();

                }

                function rcbDestinationGroup_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["GroupID"] = $find("<%= rcbGroup.ClientID %>").get_value();
                    args.get_context()["AppName"] = $telerik.findControl(document, "rcbApplication").get_value();
                    args.get_context()["grpUniversity"] = $find("<%= rcbGroup.ClientID %>").get_selectedItem().get_attributes().getAttribute("school_flag");
                    args.get_context()["Corporate"] = $find("<%= rcbGroup.ClientID %>").get_selectedItem().get_attributes().getAttribute("corporate_flag");
                }

                function rcbGroup_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function DestGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbDestName.ClientID %>").set_value("");
                        $find("<%= rcbDestApplnName.ClientID %>").clearSelection();
                    }
                }

                function DestGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbDestName.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        $find("<%= rcbDestApplnName.ClientID %>").clearSelection();
                        if (sender.get_selectedItem().get_attributes().getAttribute("school_flag") == 'Y') {
                            $find("<%= rcbDestApplnName.ClientID %>").findItemByValue("ADS").select();
                              <%--if ($find("<%= rcbDestApplnName.ClientID %>").get_value() == "") {
                                  $find("<%= rcbDestApplnName.ClientID %>").set_text("ATHLETIC");
                                  }--%>
                            $find("<%= rcbDestApplnName.ClientID %>").disable();
                        }
                    }
                }

                function rcbDestinationGroup_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rcbGroup.ClientID %>").get_value() == "") {
                        alert("Please Select the Source Group");
                        args.set_cancel(true);
                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                        BindEmptySurveys();
                        $find("<%= rcbDestinationGroup.ClientID %>").clearSelection();
                        $find("<%= rcbDestinationGroup.ClientID %>").clearItems();
                        $find("<%= rtbDestName.ClientID%>").set_value("");

                    }
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbName.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        $find("<%= rcbDestinationGroup.ClientID %>").clearSelection();
                        $find("<%= rcbDestinationGroup.ClientID %>").clearItems();
                        $find("<%= rtbDestName.ClientID%>").set_value("");
                        $find("<%= rcbApplication.ClientID %>").clearSelection();
                        BindEmptySurveys();
                        $find("rcbApplication").enable();
                        $find("<%= rcbDestApplnName.ClientID %>").clearSelection();
                        if (sender.get_selectedItem().get_attributes().getAttribute("school_flag") == 'Y') {
                            $find("<%= rcbApplication.ClientID %>").findItemByValue("ADS").select();
                            $find("<%= rcbApplication.ClientID %>").disable();

                        }

                    }
                }

                function rbCopy_OnClientClicked(sender, args) {
                    var SelectCount = $find("<%= rgWellnessSurveys.ClientID %>").get_masterTableView().get_selectedItems().length;
                    var selcustid = "";
                    var masterTableView = $find("<%= rgWellnessSurveys.ClientID %>").get_masterTableView();
                    if ($find("<%= rcbGroup.ClientID %>").get_value() == "") {
                        alert("Please select Source group");
                    }
                    else if ($find("<%= rcbDestinationGroup.ClientID %>").get_value() == "") {
                        alert("Please select Destination group");
                    }
                    // SelectAll not checked
                    else if (SelectCount != 0) {
                        if (!$telerik.findElement($find("<%= rgWellnessSurveys.ClientID %>").get_element(), "SelSelectCheckBox").checked) {
                            if (confirm("Selected Surveys from " + $find("<%= rtbName.ClientID%>").get_value("name") + " - " + $find("<%= rcbApplication.ClientID %>").get_text() + " will be copied to " + $find("<%= rtbDestName.ClientID%>").get_value("name") + " - " + $find("<%= rcbDestApplnName.ClientID %>").get_text() + ". After copying, it can not be reverted. Do you want to continue?")) {
                                $find("<%= ralpWellnessSurveys.ClientID %>").show("<%= tblWellnessSurveys.ClientID %>");
                                for (i = 0; i < SelectCount; i++) {
                                    if (selcustid == "")
                                        selcustid = masterTableView.get_selectedItems()[i].getDataKeyValue("cust_form_id");
                                    else
                                        selcustid = selcustid + "," + masterTableView.get_selectedItems()[i].getDataKeyValue("cust_form_id");
                                }
                                PageMethods.CopyFormButton(selcustid, $telerik.findElement($find("<%= rgWellnessSurveys.ClientID %>").get_element(), "SelSelectCheckBox").checked, $find("<%= rcbDestinationGroup.ClientID %>").get_value(), $find("<%= rcbGroup.ClientID %>").get_value(), CreateFormSuccess, CreateFormFailure);
                            }
                        }
                        // SelectAll checked
                        else {
                            if (confirm("All Surveys from " + $find("<%= rtbName.ClientID%>").get_value("name") + " - " + $find("<%= rcbApplication.ClientID %>").get_text() + " will be copied to " + $find("<%= rtbDestName.ClientID%>").get_value("name") + " - " + $find("<%= rcbDestApplnName.ClientID %>").get_text() + ". After copying, it can not be reverted. Do you want to continue?")) {
                                $find("<%= ralpWellnessSurveys.ClientID %>").show("<%= tblWellnessSurveys.ClientID %>");
                                PageMethods.CopyFormButton(selcustid, $telerik.findElement($find("<%= rgWellnessSurveys.ClientID %>").get_element(), "SelSelectCheckBox").checked, $find("<%= rcbDestinationGroup.ClientID %>").get_value(), $find("<%= rcbGroup.ClientID %>").get_value(), CreateFormSuccess, CreateFormFailure);
                            }
                        }
                    }
                    else {          // if(SelectCount == 0)
                        alert("Please select the Wellness Survey");
                        return false;
                    }
                }

                function CreateFormSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        alert("Survey Copied Successfully");
                        $telerik.findElement($find("<%= rgWellnessSurveys.ClientID %>").get_element(), "SelSelectCheckBox").checked = false;
                        $find("<%= rgWellnessSurveys.ClientID %>").get_masterTableView().clearSelectedItems();
                        BindSurveys();
                    }
                    else {
                        alert(result.split("|")[1]);
                        $find("<%= ralpWellnessSurveys.ClientID %>").hide("<%= tblWellnessSurveys.ClientID %>");
                    }
                    $find("<%= ralpWellnessSurveys.ClientID %>").hide("<%= tblWellnessSurveys.ClientID %>");
                }

                function CreateFormFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpWellnessSurveys.ClientID %>").hide("<%= tblWellnessSurveys.ClientID %>");
                }

                function rgWellnessSurveys_OnRowDataBound(sender, args) {
                    var masterTableView = sender.get_masterTableView();
                    if ($telerik.findElement($find("<%= rgWellnessSurveys.ClientID %>").get_element(), "SelSelectCheckBox").checked) {
                        masterTableView.selectItem(args.get_item().get_element());
                    }
                    else
                        sender.clearSelectedItems();
                }

                function ibAttach_OnClientClick(sender, args) {
                    $find("<%= ralpWellnessSurveys.ClientID %>").show("<%= tblWellnessSurveys.ClientID %>");
                    var rgWellnessSurveys = $find("<%= rgWellnessSurveys.ClientID %>").get_masterTableView();
                    rgWellnessSurveys.clearSelectedItems();
                    rgWellnessSurveys.selectItem(sender.parentNode.parentNode.rowIndex - 1);
                    var CustomID = $find("<%= rgWellnessSurveys.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cust_form_id");
                    var paramlist = "+P_CUST_FORM_ID=" + CustomID + "+P_GRP_ID=" + $find("<%= rcbGroup.ClientID %>").get_value() + "+P_CAMP_ID=";
                    PageMethods.RunWellnessSurveyReport(paramlist, RunReportSuccess, RunReportFailure);
                    return false;
                }

                function RunReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        var rgWellnessSurveys = $find("<%= rgWellnessSurveys.ClientID %>").get_masterTableView();
                        document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[1]);
                        return false;
                    }
                    $find("<%= ralpWellnessSurveys.ClientID %>").hide("<%= tblWellnessSurveys.ClientID %>");
                }

                function RunReportFailure(retVal) {
                    $find("<%= ralpWellnessSurveys.ClientID %>").hide("<%= tblWellnessSurveys.ClientID %>");
                    alert(retVal.get_message());
                }

                function rcbApplication_OnClientSelectedIndexChanged(sender, args) {
                    $find("<%= rcbDestinationGroup.ClientID %>").clearSelection();
                    $find("<%= rcbDestinationGroup.ClientID %>").clearItems();
                    $find("<%= rtbDestName.ClientID%>").set_value("");
                    $find("<%= rcbDestApplnName.ClientID %>").clearSelection();
                    BindSurveys();
                }

                function rcbApplication_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rcbGroup.ClientID %>").get_value() == "") {
                        alert("Please Select the Source Group");
                        args.set_cancel(true);
                    }
                }

                function rcbDestApplnName_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rcbDestinationGroup.ClientID %>").get_value() == "") {
                        alert("Please Select the Destination Group");
                        args.set_cancel(true);
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblWellnessSurveys" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="middle" style="width: 80px; white-space: nowrap">
                                <asp:Label ID="lblGroup" runat="server" Text="Source Group"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbGroup" runat="server" Width="120px" DropDownWidth="400px"
                                    TabIndex="1" MarkFirstMatch="true" EnableLoadOnDemand="true" EmptyMessage=""
                                    ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" DataTextField="grp_num"
                                    DataValueField="grp_id" AppendDataBoundItems="true" HighlightTemplatedItems="true"
                                    OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed"
                                    OnClientItemsRequested="Group_OnClientItemsRequested" Filter="StartsWith" OnClientKeyPressing="rcbGroup_OnClientKeyPressing"
                                    OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                    </asp:Label>
                                                </td>
                                                <td align="left">
                                                    <asp:Label ID="lblName" runat="server" Text="Name">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                <table>
                                      <tr>
                                            <td align="left" style="width: 80px;">
                                                #= Text #
                                              </td>
                                              <td align="left" >
                                                    #= Attributes.name #     
                                               </td>
                                               
                                       </tr>
                                 </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="CopyWellnessSurveys.aspx" Method="GetGroup">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td align="center" style="width: 50px; white-space: nowrap" valign="middle">
                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbName" runat="server" TabIndex="2" ReadOnly="true" Width="300px"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td style="display: none">
                                <telerik:RadComboBox ID="rcbApplication" runat="server" Width="130px" DropDownWidth="130px"
                                    MarkFirstMatch="true" Filter="StartsWith" OnClientSelectedIndexChanged="rcbApplication_OnClientSelectedIndexChanged"
                                    AutoPostBack="false" TabIndex="3" AppendDataBoundItems="true"
                                    OnClientDropDownOpening="rcbApplication_OnClientDropDownOpening" OnClientKeyPressing="rcbGroup_OnClientKeyPressing">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Value="ADS" Text="ATHLETIC" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>

                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgWellnessSurveys" runat="server" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                    PageSize="100" AllowSorting="true" Width="940px"
                                    AllowFilteringByColumn="true" AutoGenerateColumns="false" AllowCustomPaging="True"
                                    AllowMultiRowSelection="true">
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <ClientEvents OnGridCreated="rgWellnessSurveys_OnGridCreated" OnCommand="rgWellnessSurveys_OnCommand"
                                            OnRowDataBound="rgWellnessSurveys_OnRowDataBound" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="Top" ItemStyle-VerticalAlign="Top"
                                        Width="100%" ClientDataKeyNames="description,cust_form_id,grp_id,school_flag,corporate_flag"
                                        EditMode="InPlace">
                                        <CommandItemTemplate>
                                            <table id="tblWellnessSurveys" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 650px">
                                                        <asp:Label runat="server" ID="Custom" Text="Wellness Surveys"></asp:Label>
                                                    </td>
                                                    <td align="right" width="90px" style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                            CommandName="ClearFilter" OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="63px" style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkShowFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap;" width="20px">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn UniqueName="Sel" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="60px" ItemStyle-VerticalAlign="Top">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Description"
                                                FilterControlWidth="550px" SortExpression="description" UniqueName="description">
                                                <HeaderStyle Width="790px" HorizontalAlign="Center" Font-Bold="True" Wrap="false" />
                                                <ItemStyle Width="790px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn AllowFiltering="false" AutoPostBackOnFilter="false" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="ibAttach" runat="server" ImageUrl="~/Picture/aca_download.png"
                                                        Style="padding-top: 0px; width: 15px" ToolTip="Download" OnClientClick="return ibAttach_OnClientClick(this,event);" />
                                                </ItemTemplate>
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfParam" runat="server" />
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="padding-top: 15px">
                    <table>
                        <tr>
                            <td valign="middle" style="width: 80px; white-space: nowrap">
                                <asp:Label ID="lblDestGroup" runat="server" Text="Destination Group"></asp:Label>
                            </td>
                            <td></td>
                            <td>
                                <telerik:RadComboBox ID="rcbDestinationGroup" runat="server" Width="120px" DropDownWidth="400px"
                                    TabIndex="4" MarkFirstMatch="true" EnableLoadOnDemand="true" EmptyMessage=""
                                    ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" DataTextField="grp_num"
                                    DataValueField="grp_id" AppendDataBoundItems="true" HighlightTemplatedItems="true"
                                    OnClientItemsRequesting="rcbDestinationGroup_OnClientItemsRequesting" OnClientDropDownClosed="DestGroup_OnClientDropDownClosed"
                                    OnClientItemsRequested="Group_OnClientItemsRequested" Filter="StartsWith" OnClientKeyPressing="rcbGroup_OnClientKeyPressing"
                                    OnClientSelectedIndexChanged="DestGroup_OnClientSelectedIndexChanged" OnClientDropDownOpening="rcbDestinationGroup_OnClientDropDownOpening">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                    </asp:Label>
                                                </td>
                                                <td align="left">
                                                    <asp:Label ID="lblName" runat="server" Text="Name">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                <table>
                                      <tr>
                                            <td align="left" style="width: 80px;">
                                                #= Text #
                                              </td>
                                              <td align="left" >
                                                    #= Attributes.name #     
                                         </td>
                                 </tr>
                                 </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="CopyWellnessSurveys.aspx" Method="GetDestGroup">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td align="center" style="width: 50px; white-space: nowrap" valign="middle">
                                <asp:Label ID="lblDestName" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbDestName" runat="server" ReadOnly="true" Width="300px"
                                    TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td style="display: none">
                                <telerik:RadComboBox ID="rcbDestApplnName" runat="server" Width="130px" DropDownWidth="130px"
                                    MarkFirstMatch="true" Filter="StartsWith" OnClientDropDownOpening="rcbDestApplnName_OnClientDropDownOpening"
                                    AutoPostBack="false" TabIndex="3" AppendDataBoundItems="true"
                                    OnClientKeyPressing="rcbGroup_OnClientKeyPressing">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Value="ADS" Text="ATHLETIC" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td style="width: 5px"></td>
                            <td>
                                <telerik:RadButton ID="rbCopy" runat="server" Text="Copy" AutoPostBack="false" Width="80px"
                                    OnClientClicked="rbCopy_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </form>
</body>
</html>
