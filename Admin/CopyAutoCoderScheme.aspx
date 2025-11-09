<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CopyAutoCoderScheme.aspx.vb"
    Inherits="Admin_CopyAutoCoderScheme" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCopyAutoCode" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCopyAutoCode" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCopyAutoCode" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCopyAutoCode" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCopyAutoCode">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCopyAutoCode" LoadingPanelID="ralpCopyAutoCode" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCopyAutoCode" runat="server">
            <script type="text/javascript" language="javascript">
                var benSchID = "";

                function pageLoad() {
                    AutocodeEmptyGrid();
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                function imgSearchClms_OnClientClick(sender, args) {
                    var rgPlans = $find("<%= rgPlans.ClientID  %>");
                    var filterRow = $telerik.$(rgPlans.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "ben_sch_code").value = "";
                    $telerik.findElement(filterRow[0], "description").value = "";
                    EmptyGrid();
                    $find("<%= rwPlans.ClientID %>").show();
                    return false;
                }

                function rgPlans_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (200 > dataHeight) {
                        scrollArea.style.height = dataHeight + 20 + "px";
                    }
                    else {
                        scrollArea.style.height = 200 + "px";
                    }
                }

                function rgPlans_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
                    var txtBenSchCode = $telerik.findElement(filterRow[0], "ben_sch_code");
                    var txtDescription = $telerik.findElement(filterRow[0], "description");

                    if (txtBenSchCode.value == "" && txtDescription.value == "")
                        EmptyGrid();
                    else
                        BindGrpGrid();
                }

                function EmptyGrid() {
                    var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                    rgPlans.clearSelectedItems();
                    rgPlans.set_virtualItemCount(0);
                    rgPlans.set_dataSource(new Array());
                    rgPlans.dataBind();
                    $find("<%= rgPlans.ClientID %>").get_masterTableView().get_filterExpressions().clear();
                    $find("<%= rgPlans.ClientID %>").get_element().style.height = "100" + "px";
                    $find("<%= rgPlans.ClientID %>").repaint();
                    $find("<%= rwPlans.ClientID %>").set_height(document.getElementById("<%= tblPlans.ClientID %>").clientHeight + 50 + "px");
                }

                function BindGrpGrid() {
                    var sortExpressions = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_sortExpressions();
                    var filterExpressions = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_filterExpressions();

                    sortExpressionsAsSQL = sortExpressions.toString();
                    filterExpressionsAsSQL = filterExpressions.toString();

                    for (var index = 0; index < $find("<%=rgPlans.ClientID%>").get_masterTableView().get_dataItems().length; index++) {
                        $find("<%=rgPlans.ClientID%>").get_masterTableView().get_dataItems()[index].set_selected(false);
                    }
                    $find("<%= ralpCopyAutoCode.ClientID %>").show("<%= rgPlans.ClientID %>");
                    PageMethods.GetPlansScheme(sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetPlansListSuccess, GetPlansListFailure);

                    return false;
                }

                function rgPlans_OnRowSelected(sender, args) {
                    var ScheduleAjax = "";
                    $find("<%= rwPlans.ClientID %>").close();
                    var benSchCode = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("ben_sch_code");
                    var Description = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("description");
                    benSchID = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("ben_sch_id");
                    ScheduleAjax = "<%= tblCopyAutoCode.ClientID  %>";
                    $find("<%= ralpCopyAutoCode.ClientID %>").show(ScheduleAjax);

                    $find("<%= rtbScheme.ClientID %>").set_value(benSchCode);
                    $find("<%= rtbDescription.ClientID %>").set_value(Description);
                    $find("<%= rcbRuleType.ClientID %>").clearSelection();
                    $find("<%= rcbBenCode.ClientID %>").clearSelection();
                    $find("<%= rcbBenCode.ClientID %>").get_items().clear();
                    $find("<%= rgAutoCode.ClientID %>").get_masterTableView().clearSelectedItems();
                    var masterTableView = $find("<%= rgAutoCode.ClientID %>").get_masterTableView();
                    wsBackStage.GetAutoCodeScheme(masterTableView.get_sortExpressions().toString(), benSchID, function GetRuleSchmesSuccess(AutoCodeList) {
                        if (AutoCodeList.length > 0) {
                            if (AutoCodeList[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_virtualItemCount(AutoCodeList[0].RowCount);
                                masterTableView.set_dataSource(AutoCodeList);
                                masterTableView.dataBind();
                                rgAutoCode_OnGridCreated($find("<%= rgAutoCode.ClientID %>"), '');
                                $find("<%= ralpCopyAutoCode.ClientID %>").hide(ScheduleAjax);
                            }
                        }
                        else {
                            AutocodeEmptyGrid();
                        }
                    }, function GetRuleSchmesFailure(result) {
                        alert(result.get_message());
                    });
                }

                function GetPlansListSuccess(PlansList) {
                    var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                    if (PlansList.length > 0) {
                        if (PlansList[0].Description != "undefined") {
                            rgPlans.clearSelectedItems();
                            rgPlans.set_virtualItemCount(PlansList[0].RowCount);
                            rgPlans.set_dataSource(PlansList);
                            rgPlans.dataBind();

                            // Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                            var grid = $find("<%= rgPlans.ClientID %>");
                            var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                            for (var index = 0; index < altRow.length; index++) {
                                altRow[index].style.background = "#E0E0E0";
                            }

                            if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {
                                var Height = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_element().clientHeight + 80;
                                $find("<%= rgPlans.ClientID %>").get_element().style.height = Height + "px";
                                $find("<%= rgPlans.ClientID %>").repaint();
                            }
                            else if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {
                                $find("<%= rgPlans.ClientID %>").get_element().style.height = "400" + "px";
                                $find("<%= rgPlans.ClientID %>").repaint();
                            }
                            else if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {
                                $find("<%= rgPlans.ClientID %>").get_element().style.height = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_element().clientHeight + 70 + "px";
                                $find("<%= rgPlans.ClientID %>").repaint();
                            }
                        }
                        else {
                            alert(PlansList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid();
                    }

                    $find("<%= rwPlans.ClientID %>").set_height(document.getElementById("<%= tblPlans.ClientID %>").clientHeight + 40 + "px");
                    $find("<%= ralpCopyAutoCode.ClientID %>").hide("<%= rgPlans.ClientID %>");
                }

                function GetPlansListFailure(result) {
                    $find("<%= ralpCopyAutoCode.ClientID %>").hide("<%= rgPlans.ClientID %>");
                    alert(result.get_message());
                }

                function rbInverse_OnClientClicked(sender, args) {
                    var gridItems = $find("<%= rgAutoCode.ClientID %>").get_masterTableView().get_dataItems();
                    for (var item = 0; item < gridItems.length; item++) {
                        gridItems[item].set_selected(!gridItems[item].get_selected());
                    }
                }

                function rgAutoCode_OnGridCreated(sender, args) {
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

                    var otherCtrlHt = 300;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgAutoCode").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgAutoCode").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function AutocodeEmptyGrid() {
                    $find("<%= rgAutoCode.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgAutoCode.ClientID %>").get_masterTableView().dataBind();
                    rgAutoCode_OnGridCreated($find("<%= rgAutoCode.ClientID %>"), '');
                }

                function rbCopyAll_OnClientClicked(sender, args) {
                    var AutoCodeSchId = "";
                    var l_BenSchId = "";
                    var Ben_id = $find("<%= rcbBenCode.ClientID%>").get_value();
                    var RuleTypeId = $find("<%= rcbRuleType.ClientID%>").get_value();
                    var SelectCount = $find("<%= rgAutoCode.ClientID %>").get_masterTableView().get_selectedItems().length;
                    if (benSchID == "") {
                        alert("Please select Scheme");
                    }
                    else if (RuleTypeId == "") {
                        alert("Please select Rule Type");
                    }
                    else if (Ben_id == "") {
                        alert("Please select Benefit Code");
                    }
                    else if (SelectCount == 0) {
                        alert("Please select atleast one Destination Schedule");
                    }
                    else {

                        for (var Item = 0; Item < SelectCount; Item++) {
                            l_BenSchId = $find("<%= rgAutoCode.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("BenSchId");
                            if ((AutoCodeSchId != null) && (AutoCodeSchId != "")) {
                                AutoCodeSchId += ",";
                            }
                            AutoCodeSchId += l_BenSchId;
                        }
                        PageMethods.CopyAutoCodeScheme(RuleTypeId, Ben_id, benSchID, AutoCodeSchId, CopyAutoCodeSchemeSuccess, CopyAutoCodeSchemeFailure);
                    }
                }

                function CopyAutoCodeSchemeSuccess(Resutvalue) {
                    if (Resutvalue == "SUCCESS") {
                        alert("Auto Coder Schemes Copied");
                        $find("<%= rtbScheme.ClientID %>").set_value("");
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                        benSchID = "";
                        $find("<%= rcbRuleType.ClientID %>").clearSelection();
                        $find("<%= rcbBenCode.ClientID %>").clearSelection();
                        $find("<%= rcbBenCode.ClientID %>").get_items().clear();
                        $find("<%= rgAutoCode.ClientID %>").get_masterTableView().clearSelectedItems();
                        AutocodeEmptyGrid();
                    }
                    else {
                        alert(Resutvalue);
                    }
                }

                function CopyAutoCodeSchemeFailure(Resutvalue) {
                    alert(Resutvalue.get_message());
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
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

                function rcbBenCode_OnClientItemsRequesting(sender, args) {
                    args.get_context()["match"] = sender.get_text();
                    args.get_context()["ben_sch_id"] = benSchID;
                }

                function rcbBenCode_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }

                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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

            </script>
        </telerik:RadScriptBlock>
        <table id="tblCopyAutoCode" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table id="tblScheme" runat="server">
                        <tr>
                            <td valign="top" width="30px" style="padding-left: 5px; padding-right: 5px">
                                <asp:ImageButton ID="imgSearchClms" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Find" OnClientClick="return imgSearchClms_OnClientClick(this);" />
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblScheme" runat="server" Text="Scheme" Width="70px"></asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadTextBox ID="rtbScheme" runat="server" Width="150px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbDescription" runat="server" Width="300px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblEmpty" runat="server" Text="Source Details"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td align="center" style="width: 113px">
                                <asp:Label ID="lblRule" runat="server" Text="Rule Type"></asp:Label>
                            </td>
                            <td style="width: 160px">
                                <telerik:RadComboBox ID="rcbRuleType" runat="server" DataSourceID="edsRuleType" DataTextField="BEN_RUL_TYP_CODE"
                                    DataValueField="BEN_RUL_TYP_ID" EmptyMessage="Select" Width="150px" DropDownWidth="350px"
                                    MarkFirstMatch="true" HighlightTemplatedItems="true" AppendDataBoundItems="true"
                                    EnableLoadOnDemand="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                    OnClientKeyPressing="OnClientKeyPressing">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" width="130px">
                                                    <asp:Label ID="lblCodeHdr" runat="server" Text="Rule Type"></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblDesctHdr" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" width="130px">
                                                    <asp:Label ID="lblRuleCode" runat="server" Text='<%# Eval("BEN_RUL_TYP_CODE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblRuleDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:EntityDataSource ID="edsRuleType" runat="server" DefaultContainerName="ClaimCodesEntities"
                                    EnableFlattening="False" EntitySetName="BENEFIT_RULE_TYPES" OrderBy="it.BEN_RUL_TYP_CODE">
                                </asp:EntityDataSource>
                            </td>
                            <td>
                                <asp:Label ID="lblBenHdr" runat="server" Text="Benefit Code" Width="80px"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbBenCode" runat="server" EmptyMessage="Select" EnableLoadOnDemand="true"
                                    AutoPostBack="false" Width="200px" DropDownWidth="380px" MarkFirstMatch="true"
                                    AllowCustomText="true" HighlightTemplatedItems="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                    OnClientItemsRequesting="rcbBenCode_OnClientItemsRequesting" OnClientKeyPressing="OnClientKeyPressing"
                                    OnClientItemsRequested="rcbBenCode_OnClientItemsRequested">
                                    <WebServiceSettings Method="GetBenCodes" Path="CopyAutoCoderScheme.aspx">
                                    </WebServiceSettings>
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" width="130px">
                                                    <asp:Label ID="lblBenCodeHdr" runat="server" Text="Benefit Code"></asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblBenDesctHdr" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 130px; ">
                                                    #= Text #
                                                </td>
                                                <td align="left" valign="top">
                                                    #= Attributes.description #     
                                                </td>                                                            
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblScheduleHdr" runat="server" Text="Destination Details"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgAutoCode" runat="server" GridLines="None" Width="800px" AllowMultiRowSelection="true">
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnCommand="function(){}" OnGridCreated="rgAutoCode_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="BenSchId" ClientDataKeyNames="BenSchId">
                            <Columns>
                                <telerik:GridClientSelectColumn UniqueName="column" HeaderText="Copy To">
                                    <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="BenSchId" FilterControlAltText="Filter BenSchId column"
                                    HeaderText="BenSchId" SortExpression="BenSchId" UniqueName="BenSchId" Visible="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Schedule" HeaderText="Schedule" SortExpression="BEN_SCH_CODE"
                                    UniqueName="BEN_SCH_CODE">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Description" HeaderText="Description" SortExpression="DESCRIPTION"
                                    UniqueName="DESCRIPTION">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td align="right" style="width: 800px">
                                <telerik:RadButton ID="rbInverse" runat="server" Text="Inverse All" AutoPostBack="false"
                                    OnClientClicked="rbInverse_OnClientClicked">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbCopyAll" runat="server" Text="Copy Abstract" AutoPostBack="false"
                                    OnClientClicked="rbCopyAll_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwPlans" runat="server" Width="460px" Behaviors="Close, Move"
                        AutoSize="true" Modal="true" Title="Plans" VisibleStatusbar="false" KeepInScreenBounds="true">
                        <ContentTemplate>
                            <table id="tblPlans" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgPlans" runat="server" AllowFilteringByColumn="true" AutoGenerateColumns="false"
                                            GridLines="None" AllowMultiRowSelection="false" Width="440px" AllowSorting="true">
                                            <ClientSettings>
                                                <ClientEvents OnCommand="rgPlans_OnCommand" OnRowSelected="rgPlans_OnRowSelected"
                                                    OnGridCreated="rgPlans_OnGridCreated" />
                                                <Selecting AllowRowSelect="true" EnableDragToSelectRows="false" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="false" CommandItemDisplay="None"
                                                ClientDataKeyNames="ben_sch_id,ben_sch_code,description">
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No records to display.
                                                    </center>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn UniqueName="Select">
                                                        <HeaderStyle Width="30px" HorizontalAlign="Center" />
                                                        <ItemStyle Width="30px" HorizontalAlign="Center" />
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn DataField="ben_sch_code" FilterControlAltText="Filter ben_sch_code column"
                                                        HeaderText="Scheme" ReadOnly="True" SortExpression="ben_sch_code" UniqueName="ben_sch_code"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                        <HeaderStyle Width="120px" HorizontalAlign="Center" Font-Bold="True" Wrap="false" />
                                                        <ItemStyle Width="120px" HorizontalAlign="Left" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                        HeaderText="Description" ReadOnly="True" SortExpression="description" UniqueName="description"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                        <HeaderStyle Width="270px" HorizontalAlign="Center" Font-Bold="True" Wrap="false" />
                                                        <ItemStyle Width="270px" HorizontalAlign="Left" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
