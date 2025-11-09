<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ACAuploadIRS.aspx.vb" Inherits="Groups_ACAuploadIRS" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmACAUpload" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpACAUpload" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmACAUpload" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramACAUpload" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblACAUpload">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblACAUpload" LoadingPanelID="ralpACAUpload" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnSave">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblACAUpload" LoadingPanelID="ralpACAUpload" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbACAUpload" runat="server">
            <script type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function ACAUpload_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }
                function onRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("lnkACAUplaod") >= 0)) {
                        args.set_enableAjax(false);
                    }
                    if ((args.get_eventTarget().indexOf("lnkManifest") >= 0)) {
                        args.set_enableAjax(false);
                    }
                    if ((args.get_eventTarget().indexOf("ImgManifestFile") >= 0)) {
                        args.set_enableAjax(false);
                    }
                    if ((args.get_eventTarget().indexOf("ImgDetailFile") >= 0)) {
                        args.set_enableAjax(false);
                    }
                    if ((args.get_eventTarget().indexOf("ImgIRSAck") >= 0)) {
                        args.set_enableAjax(false);
                    }
                }
                function rbACAUpload_OnClientClicking(sender, args) {
                    if ($find("<%= rcbYear.ClientID %>").get_value() == "") {
                        alert("Please select the year");
                        args.set_cancel(true);
                    }
                    //                    else if ($find("<= rcbACAForm.ClientID %>").get_value() == "0") {
                    //                        alert("Please select the ACA Form");
                    //                        args.set_cancel(true);
                    //                    }
                    else if (($find("<%= rgGroup.ClientID %>").get_masterTableView().get_selectedItems().length <= 0) && (sender.get_text() == "ACA Temp Upload")) {
                        alert("Please select atleast one group");
                        args.set_cancel(true);
                    }
                }
                function ACA_GridCreated(sender, args) {
                    var scrollArea = $find(sender.get_id()).GridDataDiv;
                    if (scrollArea != null) {
                        var dataHeight = $find(sender.get_id()).get_masterTableView().get_element().clientHeight;
                        if (dataHeight < 90) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "120" + "px";
                        }
                    }
                }
                function ACA_BatchGridCreated(sender, args) {
                    var scrollArea = $find(sender.get_id()).GridDataDiv;
                    if (scrollArea != null) {
                        var dataHeight = $find(sender.get_id()).get_masterTableView().get_element().clientHeight;
                        if (dataHeight < 80) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "150" + "px";
                        }
                    }
                }

                function rbBatchSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("valACABatches")) {
                        Page_BlockSubmit = false;
                        return false;
                    }
                    else {
                        $find("<%= rwACABatch.ClientID%>").close();
                        document.getElementById("<%= btnSave.ClientID%>").click();
                    }
                }

                function rbBatchCancel_OnClientClicked(sender, args) {
                    $find("<%= rwACABatch.ClientID%>").close();
                    return false;
                }

                function rgACABatches_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        args.set_cancel(true);
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        $telerik.findControl(document, "rcbIRSStatus").findItemByValue(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("irs_status")).select();
                        $telerik.findControl(document, "rtbReceiptId").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("upload_rcpt_id"));
                        $find("<%= rwACABatch.ClientID%>").set_title("Edit Batch Id: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("aca_upl_irs_bch_id"));
                        $find("<%= rwACABatch.ClientID%>").show();
                    }
                    if (args.get_commandName() == "Delete") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    }
                }
                

                function keyPressed(sender, args) {
                    if (args.get_keyCode() == 13) {
                        var e = args.get_domEvent().rawEvent;
                        e.returnValue = false;
                        e.cancelBubble = true;

                        if (e.stopPropagation) {
                            e.preventDefault();
                            e.stopPropagation();
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

                function ValidationFailed(sender, args) {
                    alert("Problem while uploading. Please contact Administrator");
                }

                //To validate the radupload
                function validateRadUpload(source, e) {
                    e.IsValid = false;
                    var ruAttachmentsId = source.id.split("cvACKAttachments")[0] + "ruACKAttachments";
                    var upload = $find(ruAttachmentsId);
                    e.IsValid = upload.getUploadedFiles().length != 0;
                }

                function rgGroup_OnGridCreated(sender, args) {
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

                    var decidedHt = browserWinHeight * 0.45;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + 17 + "px";
                        }
                    }
                }
                //Sub 1095 count window-Begin

                function lnkSub1095Count_OnClientClick(sender) {
                    var rgGroup = $find("<%= rgGroup.ClientID %>");
                    rgGroup.clearSelectedItems();
                    rgGroup.get_masterTableView().selectItem(sender.parentNode.parentNode.rowIndex - 1);
                    BindSub1095Count();
                    if ($telerik.findElement($find("<%= rgSubForms.ClientID %>").get_element(), "lnkSubFormsShowFilter").innerHTML == "Hide Filter")
                        $telerik.findElement($find("<%= rgSubForms.ClientID %>").get_element(), "lnkSubFormsShowFilter").click();
                }

                function BindSub1095Count() {
                    $find("<%= ralpACAUpload.ClientID %>").show("<%= tblSubForms.ClientID %>");
                    var filterExpressions = $find("<%= rgSubForms.ClientID %>").get_masterTableView().get_filterExpressions();
                    PageMethods.GetSubForms($find("<%= rgSubForms.ClientID %>").get_masterTableView().get_sortExpressions().toString(), $find("<%= rgGroup.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("last_aca_upl_irs_bch_id"), $find("<%= rgGroup.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("aca_rep_info_id"), $find("<%=rcbYear.ClientID %>").get_value(), filterExpressions.toList(), GetSubFormsSuccess, GetSubFormsFailure);
                    return false;
                }

                function GetSubFormsSuccess(result) {
                    var rgSubForms = $find("<%= rgSubForms.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgSubForms.set_dataSource(result)
                            rgSubForms.dataBind();
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        rgSubForms.set_dataSource(new Array());
                        rgSubForms.dataBind();
                    }
                    $find("<%= rwSubForms.ClientID%>").show();
                    $find("<%= ralpACAUpload.ClientID %>").hide("<%= tblSubForms.ClientID %>");
                }

                function GetSubFormsFailure(result) {
                    $find("<%= ralpACAUpload.ClientID %>").hide("<%= tblSubForms.ClientID %>");
                    alert(result.get_message());
                }

                function rwSubForms_OnClientShow(sender, args) {
                    rgSubForms_GridCreated($find("<%= rgSubForms.ClientID %>"), '');
                    $find("<%=rwSubForms.ClientID %>").set_height(document.getElementById("<%=tblSubForms.ClientID %>").clientHeight + 50 + "px");
                }

                function rgSubForms_GridCreated(sender, args) {
                    var decidedHt = 250;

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
                    if ($find("<%= rwSubForms.ClientID %>") != null) {
                        $find("<%= rwSubForms.ClientID %>").set_height(document.getElementById("<%= tblSubForms.ClientID %>").clientHeight + 50);
                    }
                }

                function lnkSubFormsShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgSubForms.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgSubForms.ClientID %>").get_element(), "lnkSubFormsClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgSubForms.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgSubForms.ClientID %>").get_element(), "lnkSubFormsClearFilter").style.display = "none";
                    }
                    rgSubForms_GridCreated($find("<%= rgSubForms.ClientID %>"), '');
                    return false;
                }

                function lnkSubFormsClearFilter_OnClientClick(sender) {
                    var rgSubForms = $find("<%= rgSubForms.ClientID %>");
                    var filterRow = $telerik.$(rgSubForms.get_element()).find(".rgFilterRow");
                    var SSN = $telerik.findElement(filterRow[0], "SSN");
                    var EmpName = $telerik.findElement(filterRow[0], "EmpName");
                    rgSubForms.get_masterTableView().get_filterExpressions().clear();

                    if (SSN.value != "" || EmpName.value != "") {
                        BindSub1095Count();
                        }
                    SSN.value = "";
                    EmpName.value = "";
                    return false;
                }

                function imgSubFormsRefresh_OnClientClick(sender) {
                    BindSub1095Count();
                    return false;
                }

                function rgSubForms_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        BindSub1095Count();
                    }
                }
                //Sub 1095 count window-End

            </script>
        </telerik:RadScriptBlock>
        <table id="tblACAUpload" runat="server" width="100%" style="table-layout: fixed;"
            cellpadding="0" cellspacing="0">
            <tr>
                <td>
                    <table cellpadding="0" cellspacing="0">
                        <tr>
                            <td style="width: 90px" height="30px" valign="top">
                                <asp:Label ID="lblYear" runat="server" Text="Select Year :"></asp:Label>
                            </td>
                            <td valign="top" style="width: 120px">
                                <telerik:RadComboBox ID="rcbYear" runat="server" AppendDataBoundItems="true" MarkFirstMatch="true"
                                    EmptyMessage="Select" EnableLoadOnDemand="true" DataSourceID="sdsYear" DataTextField="year"
                                    TabIndex="1" DataValueField="aca_rep_year_id" Width="110px" Filter="StartsWith"
                                    OnClientKeyPressing="ACAUpload_OnClientKeyPressing" AutoPostBack="true">
                                </telerik:RadComboBox>
                            </td>
                            <%-- <td style="width: 120px" height="30px" valign="top">
                                <asp:Label ID="lblForm" runat="server" Text="Select ACA Form :"></asp:Label>
                                                          </td>
                            <td valign="top" style="width: 130px">
                                <telerik:RadComboBox ID="rcbACAForm" runat="server" Width="120px" AutoPostBack="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Value="0" Text="" />
                                        <telerik:RadComboBoxItem runat="server" Value="B_FORMS" Text="1094/1095B" />
                                        <telerik:RadComboBoxItem runat="server" Value="C_FORMS" Text="1094/1095C" />
                                    </Items>
                                </telerik:RadComboBox>
                                                            </td>--%>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsACA" runat="server" MultiPageID="rmpACA" Width="100%"
                        AutoPostBack="true">
                        <Tabs>
                            <telerik:RadTab Text="Create Batch(es)" Value="ACAGroup" Selected="true" PageViewID="rpvACAGroup">
                            </telerik:RadTab>
                            <telerik:RadTab Text="ACA Batches" Value="ACABatches" PageViewID="rpvACABatches">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Group Batch Info" Value="GroupBatchInfo" PageViewID="rpvGroupBatchInfo">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>                   
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadMultiPage ID="rmpACA" runat="server" SelectedIndex="0" RenderSelectedPageOnly="true">
                        <telerik:RadPageView ID="rpvACAGroup" runat="server">
                            <table id="tblACABat" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <table runat="server" width="100%" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgGroup" runat="server" AllowSorting="true" AllowMultiRowSelection="true"
                                                        DataSourceID="sdsGroup" Width="100%" AllowFilteringByColumn="true" AllowPaging="true"
                                                        PageSize="20" PagerStyle-AlwaysVisible="true">
                                                        <PagerStyle Mode="NextPrevNumericAndAdvanced" />
                                                        <GroupingSettings CaseSensitive="false" />
                                                        <ClientSettings ClientEvents-OnGridCreated="rgGroup_OnGridCreated">
                                                            <Selecting AllowRowSelect="true" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" DataKeyNames="aca_rep_info_id, form_value, upload_for,state_code"
                                                            ClientDataKeyNames="aca_rep_info_id,last_aca_upl_irs_bch_id" CommandItemDisplay="Top">
                                                            <CommandItemSettings RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 5px;">
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:Label ID="lblHdrText" runat="server" Text="Select EIN" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridClientSelectColumn UniqueName="ClinetSelectColumn" HeaderStyle-HorizontalAlign="Center"
                                                                    ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="30px" ItemStyle-VerticalAlign="top">
                                                                </telerik:GridClientSelectColumn>
                                                                <telerik:GridBoundColumn DataField="form_text" HeaderText="Form" SortExpression="form_text"
                                                                    UniqueName="form_text" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="employer_name" HeaderText="Employer Name" SortExpression="employer_name"
                                                                    UniqueName="employerName" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="200px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group Num" SortExpression="grp_num"
                                                                    UniqueName="grpNum" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ein" HeaderText="EIN" SortExpression="ein" UniqueName="EIN"
                                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="upload_for" HeaderText="Upload Type" SortExpression="upload_for"
                                                                    UniqueName="upload_for" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="130px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Tot 1095 Count" UniqueName="tot_count" DataField="tot_count"
                                                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="true" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Sub 1095 Count" UniqueName="FormCnt" FilterControlWidth="60%"
                                                                    AutoPostBackOnFilter="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblSub1095Count" runat="server" Text='<%# Eval("tot_95_sub") %>' SkinID="NoBold"
                                                                            Visible='<%# IIF(Eval("upload_for")="CORRECTION","FALSE","TRUE") %>'></asp:Label>
                                                                        <asp:LinkButton ID="lnkSub1095Count" runat="server" Text='<%# Eval("tot_95_sub") %>'
                                                                            ForeColor="Blue" Visible='<%# IIF(Eval("upload_for")="CORRECTION","TRUE","FALSE") %>'
                                                                            OnClientClick="return lnkSub1095Count_OnClientClick(this);"></asp:LinkButton>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="true" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <%--    <telerik:GridBoundColumn HeaderText="Sub 1095 Count" ReadOnly="true" UniqueName="FormCnt"
                                                                    DataField="tot_95_sub" FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="true" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                                </telerik:GridBoundColumn>--%>
                                                                <telerik:GridBoundColumn DataField="grp_name" HeaderText="Group Name" SortExpression="grp_name"
                                                                    UniqueName="grp_name" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="200px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Original Receipt Id" UniqueName="original_upload_rcpt_id"
                                                                    DataField="original_upload_rcpt_id" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Last Receipt Id" UniqueName="last_upload_rcpt_id"
                                                                    DataField="last_upload_rcpt_id" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                        <table width="700px">
                                            <tr>
                                                <td align="center">
                                                    <asp:LinkButton ID="lnkACAUplaod" runat="server" ForeColor="Blue"></asp:LinkButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td align="center">
                                                    <asp:LinkButton ID="lnkManifest" runat="server" ForeColor="Blue"></asp:LinkButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblCheckSumMD5" runat="server" SkinID="NoBold" Text=""></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="center">
                                        <telerik:RadButton ID="rbACAUploadTemp" runat="server" Text="Create Trial XML" OnClientClicking="rbACAUpload_OnClientClicking"
                                            Style="display: none" Width="100px">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbACAUploadAll" runat="server" Text="Create Batch(es)" OnClientClicking="rbACAUpload_OnClientClicking"
                                            Width="100px">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvACABatches" runat="server">
                            <table id="tblACABatches" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgACABatches" runat="server" AllowSorting="True" AllowFilteringByColumn="true"
                                            AllowPaging="True" AutoGenerateColumns="false" Width="100%" DataSourceID="sdsACABatches"
                                            GridLines="None" PageSize="5" PagerStyle-AlwaysVisible="true">
                                            <GroupingSettings CaseSensitive="false" />
                                            <ValidationSettings ValidationGroup="valACABatches" />
                                            <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" Scrolling-SaveScrollPosition="true"
                                                ClientEvents-OnGridCreated="ACA_BatchGridCreated" ClientEvents-OnKeyPress="keyPressed"
                                                ClientEvents-OnCommand="rgACABatches_OnCommand" EnablePostBackOnRowClick="true">
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView Width="100%" CommandItemDisplay="Top" HeaderStyle-Font-Bold="true"
                                                DataKeyNames="aca_upl_irs_bch_id,manifest_file_name,filename,irs_ack_filename,form_value"
                                                HeaderStyle-HorizontalAlign="Center" EditMode="InPlace" AllowMultiColumnSorting="True"
                                                ClientDataKeyNames="aca_upl_irs_bch_id,irs_status,upload_rcpt_id">
                                                <CommandItemSettings RefreshText="" />
                                                <CommandItemTemplate>
                                                    <table id="tblCmItmTmplte" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 5px;">
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:Label ID="lblHdrText" runat="server" Text="ACA Batches" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                                        <HeaderStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" VerticalAlign="Top" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridBoundColumn DataField="form_type" HeaderText="Form" SortExpression="form_type"
                                                        UniqueName="form_type" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="aca_upl_irs_bch_id" HeaderText="Batch Id" SortExpression="aca_upl_irs_bch_id"
                                                        UniqueName="acaUplIrsBchId" FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="batch_date" HeaderText="Batch Date" SortExpression="batch_date"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="BatchDate" DataType="System.DateTime"
                                                        DataFormatString="{0:MM-dd-yyyy}">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="irs_status" HeaderText="IRS Status" SortExpression="irs_status"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="80%" UniqueName="IRSStatus" DataType="System.String">
                                                        <%--  <EditItemTemplate>--%>
                                                        <%--<asp:Label ID="lblStatus" SkinID="NoBold" runat="server" Text='<%# Eval("irs_status") %>'></asp:Label>--%>
                                                        <%--<telerik:RadComboBox ID="rcbIRSStatus" runat="server" Width="140px" AutoPostBack="false"
                                                                SelectedValue='<%# Bind("irs_status") %>'>
                                                                <Items>
                                                                    <telerik:RadComboBoxItem runat="server" Value="PROCESSING" Text="Processing" />
                                                                    <telerik:RadComboBoxItem runat="server" Value="ACCEPTED" Text="Accepted" />
                                                                    <telerik:RadComboBoxItem runat="server" Value="PARTIALLY_ACCEPTED" Text="Partially Accepted" />
                                                                    <telerik:RadComboBoxItem runat="server" Value="ACCEPTED_WITH_ERRORS" Text="Accepted with Errors" />
                                                                    <telerik:RadComboBoxItem runat="server" Value="REJECTED" Text="Rejected" />
                                                                    <telerik:RadComboBoxItem runat="server" Value="NOT_FOUND" Text="Not Found" />
                                                                </Items>
                                                            </telerik:RadComboBox>--%>
                                                        <%--  </EditItemTemplate>--%>
                                                        <ItemTemplate>
                                                            <asp:LinkButton ID="lnkStatus" runat="server" Text='<%# Eval("irs_status") %>' OnClick="lnkStatus_OnClick"></asp:LinkButton>
                                                            <asp:Label ID="lblStatus" SkinID="NoBold" runat="server" Text='<%# Eval("irs_status") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" Wrap="False" />
                                                        <ItemStyle Wrap="False" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="upload_rcpt_id" AutoPostBackOnFilter="true"
                                                        FilterControlWidth="80%" HeaderText="Receipt Id" DataType="System.String" SortExpression="upload_rcpt_id"
                                                        UniqueName="ReceiptId">
                                                        <%--<EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbReceiptId" Style="text-transform: uppercase" runat="server"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" TabIndex="1" Text='<%# Bind("upload_rcpt_id") %>'
                                                                Width="150px">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfvContactNumber1095" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvReceiptId" runat="server" ControlToValidate="rtbReceiptId"
                                                                ErrorMessage="Please enter Receipt Id" ForeColor="Red" ValidationGroup="valACABatches"
                                                                Display="Dynamic">
                                                            </asp:RequiredFieldValidator>
                                                        </EditItemTemplate>--%>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblReceiptId" SkinID="NoBold" runat="server" Text='<%# Eval("upload_rcpt_id") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Wrap="False" Font-Bold="True" Width="140px" HorizontalAlign="Center" />
                                                        <ItemStyle Wrap="False" Width="150px" HorizontalAlign="left" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="manifest_file_name" HeaderText="Manifest File"
                                                        DataType="System.String" AllowFiltering="false" SortExpression="manifest_file_name"
                                                        UniqueName="ManifestFile">
                                                        <%-- <ItemTemplate>
                                                            <asp:LinkButton ID="lnkManifestFile" runat="server" Text='<%# Eval("manifest_file_name") %>'
                                                                OnClick="lnk_OnClick"></asp:LinkButton>
                                                        </ItemTemplate>--%>
                                                        <ItemTemplate>
                                                            <asp:ImageButton ID="ImgManifestFile" runat="server" ToolTip="Manifest File" ImageUrl="~/Picture/aca_download.png"
                                                                Width="18px" Height="18px" OnClick="Img_OnClick" Visible="true" />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="filename" HeaderText="Detail File" AllowFiltering="false"
                                                        DataType="System.String" SortExpression="filename" UniqueName="FileName">
                                                        <%--<ItemTemplate>
                                                            <asp:LinkButton ID="lnkDetailFile" runat="server" Text='<%# Eval("filename") %>'
                                                                OnClick="lnk_OnClick"></asp:LinkButton>
                                                        </ItemTemplate>--%>
                                                        <ItemTemplate>
                                                            <asp:ImageButton ID="ImgDetailFile" runat="server" ToolTip="Detail File" ImageUrl="~/Picture/aca_download.png"
                                                                Width="18px" Height="18px" OnClick="Img_OnClick" />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <%--<telerik:GridBoundColumn DataField="manifest_file" HeaderText="Manifest File" SortExpression="manifest_file"
                                                ReadOnly="true" UniqueName="ManifestFile">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>--%>
                                                    <%--<telerik:GridBoundColumn DataField="filename" HeaderText="File Name" SortExpression="filename"
                                                ReadOnly="true" UniqueName="FileName">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>--%>
                                                    <telerik:GridTemplateColumn DataField="irs_acknowledgement" HeaderText="ACK File"
                                                        SortExpression="irs_acknowledgement" AllowFiltering="false" UniqueName="irsAcknowledgement"
                                                        DataType="System.String">
                                                        <%-- <ItemTemplate>
                                                            <asp:LinkButton ID="lnkIRSAck" runat="server" Text='<%# Eval("irs_ack_filename") %>'
                                                                OnClick="lnk_OnClick"></asp:LinkButton>
                                                        </ItemTemplate>--%>
                                                        <ItemTemplate>
                                                            <asp:ImageButton ID="ImgIRSAck" runat="server" ToolTip="ACK File" ImageUrl="~/Picture/aca_download.png"
                                                                Width="18px" Height="18px" OnClick="Img_OnClick" />
                                                        </ItemTemplate>
                                                        <%-- <EditItemTemplate>--%>
                                                        <%--<telerik:RadAsyncUpload ID="ruACKAttachments" runat="server" Width="260px" MaxFileInputsCount="1"
                                                                OnClientValidationFailed="ValidationFailed">
                                                            </telerik:RadAsyncUpload>--%>
                                                        <%--<asp:CustomValidator ID="cvACKAttachments" runat="server" ClientValidationFunction="validateRadUpload"
                                            Display="Dynamic" ErrorMessage="Please Upload the Attachment" Style="padding-left: 0px;"
                                            ForeColor="Red" Font-Names="Verdana" Font-Size="8pt" ValidationGroup="valACABatches">
                                        </asp:CustomValidator>--%>
                                                        <%--</EditItemTemplate>--%>
                                                        <HeaderStyle Wrap="False" Font-Bold="True" Width="60px" HorizontalAlign="Center" />
                                                        <ItemStyle Wrap="False" Width="60px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="batch_type" HeaderText="Batch Type" SortExpression="batch_type"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="batch_type">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <%--<telerik:GridBoundColumn DataField="upload_rcpt_id" HeaderText="Receipt Id" SortExpression="upload_rcpt_id"
                                                ReadOnly="true" UniqueName="ReceiptId">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                             <telerik:GridBoundColumn DataField="irs_status" HeaderText="IRS Status" SortExpression="irs_status"
                                                ReadOnly="true" UniqueName="IRSStatus">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>--%>
                                                    <telerik:GridBoundColumn DataField="tcc_id" HeaderText="TCC Id" SortExpression="tcc_id"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="TCCId">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="software_id" HeaderText="Software Id" SortExpression="software_id"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="SoftwareId">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="no_of_aca_rep_in_bch" HeaderText="Grp Count"
                                                        SortExpression="no_of_aca_rep_in_bch" AutoPostBackOnFilter="true" FilterControlWidth="50%"
                                                        UniqueName="bchCount">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="org_aca_upl_irs_bch_id" HeaderText="Org Batch Id"
                                                        AutoPostBackOnFilter="true" SortExpression="org_aca_upl_irs_bch_id" UniqueName="orgAcaUplIrsBchId"
                                                        FilterControlWidth="70%">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <%-- <telerik:GridTemplateColumn UniqueName="ChangeStatus" AllowFiltering="false">
                                                        <ItemTemplate>
                                                            <telerik:RadButton ID="rbChangeStatus" runat="server" CommandName="ChangeStatus"
                                                                Width="85px" Text="Change Status" Visible='<%# IIF( Eval("irs_status")="PROCESSING", "false", IIF( Eval("irs_status")="ACCEPTED", "false",  IIF(Eval("batched_for_resend_flag")="Y","false", "true")))  %>'>
                                                            </telerik:RadButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle Wrap="false" Width="110px" />
                                                        <ItemStyle HorizontalAlign="Center" />
                                                    </telerik:GridTemplateColumn>--%>
                                                    <%-- <telerik:GridTemplateColumn UniqueName="Resend" AllowFiltering="false">
                                                        <ItemTemplate>
                                                            <telerik:RadButton ID="rbResend" runat="server" CommandName="Resend" Width="50px"
                                                                Text="Resend" Visible='<%# IIF( Eval("irs_status")="PROCESSING", "false", IIF( Eval("irs_status")="ACCEPTED", "false",  IIF(Eval("batched_for_resend_flag")="Y","false", "true")))  %>'>
                                                            </telerik:RadButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle Wrap="false" Width="70px" />
                                                        <ItemStyle HorizontalAlign="Center" />
                                                    </telerik:GridTemplateColumn>--%>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="aca_upl_irs_bch_id"
                                                        Text="Delete" UniqueName="DeleteRepLoc" ConfirmTextFormatString="Are you sure you want to delete this ACA Batch?">
                                                        <HeaderStyle Wrap="false" Width="50px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgBatchGroups" runat="server" AllowSorting="true" AllowMultiRowSelection="false"
                                            AllowFilteringByColumn="true" DataSourceID="sdsBatchGroup" Width="100%">
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings ClientEvents-OnGridCreated="ACA_GridCreated">
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                                <%--<Selecting AllowRowSelect="true" />--%>
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" DataKeyNames="aca_rep_info_id"
                                                CommandItemDisplay="Top">
                                                <CommandItemSettings RefreshText="" />
                                                <CommandItemTemplate>
                                                    <table id="tblCmItmTmplte" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 5px;">
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:Label ID="lblHdrText" runat="server" Text="Batch Groups" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <%--<telerik:GridClientSelectColumn UniqueName="ClinetSelectColumn" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="30px" ItemStyle-VerticalAlign="top">
                                            </telerik:GridClientSelectColumn>--%>
                                                    <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group Num" SortExpression="grp_num"
                                                        ReadOnly="true" UniqueName="grp_num" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="employer_name" HeaderText="Employer Name" SortExpression="name"
                                                        UniqueName="name" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="250px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ein" HeaderText="EIN" SortExpression="ein" UniqueName="EIN"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="1095 Count" UniqueName="FormCnt" DataField="tot_95_sub"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Status" UniqueName="Status" AutoPostBackOnFilter="true"
                                                        DataField="status" FilterControlWidth="80%">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Unapprove Count" UniqueName="irsErrCount" AutoPostBackOnFilter="true"
                                                        DataField="irs_err_count" FilterControlWidth="80%">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="grp_name" HeaderText="Group Name" SortExpression="grp_name"
                                                        ReadOnly="true" UniqueName="grp_name" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="250px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvGroupBatchInfo" runat="server">
                            <table id="tblGrpBatchInfo" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgbatchGrp" runat="server" AllowSorting="true" AllowMultiRowSelection="false"
                                            AllowFilteringByColumn="true" DataSourceID="sdsBatGrp" Width="100%">
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings ClientEvents-OnGridCreated="ACA_GridCreated" EnablePostBackOnRowClick="true">
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" DataKeyNames="aca_rep_info_id"
                                                CommandItemDisplay="Top">
                                                <CommandItemSettings RefreshText="" />
                                                <CommandItemTemplate>
                                                    <table id="tblCmItmTmplte" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 5px;">
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:Label ID="lblHdrText" runat="server" Text="Batches by EIN" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <%--<telerik:GridClientSelectColumn UniqueName="ClinetSelectColumn" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="30px" ItemStyle-VerticalAlign="top">
                                            </telerik:GridClientSelectColumn>--%>
                                                    <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group Num" SortExpression="grp_num"
                                                        ReadOnly="true" UniqueName="grp_num" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="20%" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="employer_name" HeaderText="Employer Name" SortExpression="name"
                                                        UniqueName="name" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="35%" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ein" HeaderText="EIN" SortExpression="ein" UniqueName="EIN"
                                                        FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="grp_name" HeaderText="Group Name" SortExpression="grp_name"
                                                        UniqueName="grp_name" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="35%" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <%--  <telerik:GridBoundColumn HeaderText="1095 Count" ReadOnly="true" UniqueName="FormCnt"
                                                        DataField="tot_95_sub">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Status" ReadOnly="true" UniqueName="Status"
                                                        DataField="status">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Unapprove Count" ReadOnly="true" UniqueName="irsErrCount"
                                                        DataField="irs_err_count">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>--%>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgBatches" runat="server" AllowSorting="True" HeaderStyle-HorizontalAlign="Center"
                                            AllowFilteringByColumn="true" AllowPaging="True" HeaderStyle-Font-Bold="true"
                                            AutoGenerateColumns="false" Width="100%" EmptyDataText="No Data Found" CellSpacing="0"
                                            DataSourceID="sdsbatches" GridLines="None" PageSize="5">
                                            <GroupingSettings CaseSensitive="false" />
                                            <ValidationSettings ValidationGroup="valACABatches" />
                                            <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" Scrolling-SaveScrollPosition="true"
                                                ClientEvents-OnGridCreated="ACA_BatchGridCreated" ClientEvents-OnKeyPress="keyPressed">
                                            </ClientSettings>
                                            <MasterTableView Width="100%" HeaderStyle-Font-Bold="true" CommandItemDisplay="Top"
                                                DataKeyNames="aca_upl_irs_bch_id,manifest_file_name,filename,irs_ack_filename"
                                                HeaderStyle-HorizontalAlign="Center" EditMode="InPlace" AllowMultiColumnSorting="True"
                                                ClientDataKeyNames="aca_upl_irs_bch_id,irs_status,upload_rcpt_id">
                                                <HeaderStyle HorizontalAlign="Center" />
                                                <CommandItemSettings RefreshText="" />
                                                <CommandItemTemplate>
                                                    <table id="tblCmItmTmplte" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 5px;">
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:Label ID="lblHdrText" runat="server" Text="ACA Batches" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <%-- <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                        UniqueName="EditCommandColumn">
                                                        <HeaderStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" VerticalAlign="Top" />
                                                    </telerik:GridEditCommandColumn>--%>
                                                    <telerik:GridBoundColumn DataField="form_type" HeaderText="Form" SortExpression="form_type"
                                                        UniqueName="form_type" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="aca_upl_irs_bch_id" HeaderText="Batch Id" SortExpression="aca_upl_irs_bch_id"
                                                        AutoPostBackOnFilter="true" UniqueName="acaUplIrsBchId" FilterControlWidth="70%">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="batch_date" HeaderText="Batch Date" SortExpression="batch_date"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="BatchDate" DataType="System.DateTime"
                                                        DataFormatString="{0:MM-dd-yyyy}">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="irs_status" HeaderText="IRS Status" SortExpression="irs_status"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="80%" UniqueName="IRSStatus" DataType="System.String">
                                                        <EditItemTemplate>
                                                            <%--<asp:Label ID="lblStatus" SkinID="NoBold" runat="server" Text='<%# Eval("irs_status") %>'></asp:Label>--%>
                                                            <%--<telerik:RadComboBox ID="rcbIRSStatus" runat="server" Width="140px" AutoPostBack="false"
                                                                SelectedValue='<%# Bind("irs_status") %>'>
                                                                <Items>
                                                                    <telerik:RadComboBoxItem runat="server" Value="PROCESSING" Text="Processing" />
                                                                    <telerik:RadComboBoxItem runat="server" Value="ACCEPTED" Text="Accepted" />
                                                                    <telerik:RadComboBoxItem runat="server" Value="PARTIALLY_ACCEPTED" Text="Partially Accepted" />
                                                                    <telerik:RadComboBoxItem runat="server" Value="ACCEPTED_WITH_ERRORS" Text="Accepted with Errors" />
                                                                    <telerik:RadComboBoxItem runat="server" Value="REJECTED" Text="Rejected" />
                                                                    <telerik:RadComboBoxItem runat="server" Value="NOT_FOUND" Text="Not Found" />
                                                                </Items>
                                                            </telerik:RadComboBox>--%>
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:LinkButton ID="lnkStatus" runat="server" Text='<%# Eval("irs_status") %>' OnClick="lnkStatus_OnClick"></asp:LinkButton>
                                                            <asp:Label ID="lblStatus" SkinID="NoBold" runat="server" Text='<%# Eval("irs_status") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="False" />
                                                        <ItemStyle Wrap="False" HorizontalAlign="Center" Width="150px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="upload_rcpt_id" AutoPostBackOnFilter="true"
                                                        FilterControlWidth="80%" HeaderText="Receipt Id" DataType="System.String" SortExpression="upload_rcpt_id"
                                                        UniqueName="ReceiptId">
                                                        <InsertItemTemplate>
                                                        </InsertItemTemplate>
                                                        <%--<EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbReceiptId" Style="text-transform: uppercase" runat="server"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" TabIndex="1" Text='<%# Bind("upload_rcpt_id") %>'
                                                                Width="150px">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfvContactNumber1095" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvReceiptId" runat="server" ControlToValidate="rtbReceiptId"
                                                                ErrorMessage="Please enter Receipt Id" ForeColor="Red" ValidationGroup="valACABatches"
                                                                Display="Dynamic">
                                                            </asp:RequiredFieldValidator>
                                                        </EditItemTemplate>--%>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblReceiptId" SkinID="NoBold" runat="server" Text='<%# Eval("upload_rcpt_id") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                                        <ItemStyle Wrap="False" Width="150px" HorizontalAlign="left" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="manifest_file_name" AllowFiltering="false"
                                                        HeaderText="Manifest File" DataType="System.String" SortExpression="manifest_file_name"
                                                        UniqueName="ManifestFile">
                                                        <ItemTemplate>
                                                            <%--  <asp:LinkButton ID="lnkManifestFile" runat="server" Text='<%# Eval("manifest_file_name") %>'
                                                                OnClick="lnk_OnClick"></asp:LinkButton>--%>
                                                            <asp:ImageButton ID="ImgManifestFile" runat="server" ToolTip="Manifest File" ImageUrl="~/Picture/aca_download.png"
                                                                Width="18px" Height="18px" OnClick="Img_OnClick" />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="filename" HeaderText="Detail File" AllowFiltering="false"
                                                        DataType="System.String" SortExpression="filename" UniqueName="FileName">
                                                        <ItemTemplate>
                                                            <%-- <asp:LinkButton ID="lnkDetailFile" runat="server" Text='<%# Eval("filename") %>'
                                                                OnClick="lnk_OnClick"></asp:LinkButton>--%>
                                                            <asp:ImageButton ID="ImgDetailFile" runat="server" ToolTip="Detail File" ImageUrl="~/Picture/aca_download.png"
                                                                Width="18px" Height="18px" OnClick="Img_OnClick" />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <%--<telerik:GridBoundColumn DataField="manifest_file" HeaderText="Manifest File" SortExpression="manifest_file"
                                                ReadOnly="true" UniqueName="ManifestFile">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>--%>
                                                    <%--<telerik:GridBoundColumn DataField="filename" HeaderText="File Name" SortExpression="filename"
                                                ReadOnly="true" UniqueName="FileName">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>--%>
                                                    <telerik:GridTemplateColumn DataField="irs_acknowledgement" HeaderText="ACK File"
                                                        SortExpression="irs_acknowledgement" AllowFiltering="false" UniqueName="irsAcknowledgement"
                                                        DataType="System.String">
                                                        <ItemTemplate>
                                                            <%-- <asp:LinkButton ID="lnkIRSAck" runat="server" Text='<%# Eval("irs_ack_filename") %>'
                                                                OnClick="lnk_OnClick"></asp:LinkButton>--%>
                                                            <asp:ImageButton ID="ImgIRSAck" runat="server" ToolTip="ACK File" ImageUrl="~/Picture/aca_download.png"
                                                                Width="18px" Height="18px" OnClick="Img_OnClick" />
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <%--<telerik:RadAsyncUpload ID="ruACKAttachments" runat="server" Width="260px" MaxFileInputsCount="1"
                                                                OnClientValidationFailed="ValidationFailed">
                                                            </telerik:RadAsyncUpload>--%>
                                                            <%--<asp:CustomValidator ID="cvACKAttachments" runat="server" ClientValidationFunction="validateRadUpload"
                                            Display="Dynamic" ErrorMessage="Please Upload the Attachment" Style="padding-left: 0px;"
                                            ForeColor="Red" Font-Names="Verdana" Font-Size="8pt" ValidationGroup="valACABatches">
                                        </asp:CustomValidator>--%>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Wrap="False" Font-Bold="True" Width="60px" HorizontalAlign="Center" />
                                                        <ItemStyle Wrap="False" Width="60px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="batch_type" HeaderText="Batch Type" SortExpression="batch_type"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="batch_type">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <%--<telerik:GridBoundColumn DataField="upload_rcpt_id" HeaderText="Receipt Id" SortExpression="upload_rcpt_id"
                                                ReadOnly="true" UniqueName="ReceiptId">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                             <telerik:GridBoundColumn DataField="irs_status" HeaderText="IRS Status" SortExpression="irs_status"
                                                ReadOnly="true" UniqueName="IRSStatus">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>--%>
                                                    <telerik:GridBoundColumn DataField="tcc_id" HeaderText="TCC Id" SortExpression="tcc_id"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="TCCId">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="software_id" HeaderText="Software Id" SortExpression="software_id"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="SoftwareId">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="no_of_aca_rep_in_bch" HeaderText="Grp Count"
                                                        SortExpression="no_of_aca_rep_in_bch" AutoPostBackOnFilter="true" FilterControlWidth="50%"
                                                        UniqueName="bchCount">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <%-- <telerik:GridTemplateColumn UniqueName="ChangeStatus" AllowFiltering="false">
                                                        <ItemTemplate>
                                                            <telerik:RadButton ID="rbChangeStatus" runat="server" CommandName="ChangeStatus"
                                                                Width="85px" Text="Change Status" Visible='<%# IIF( Eval("irs_status")="PROCESSING", "false", IIF( Eval("irs_status")="ACCEPTED", "false",  IIF(Eval("batched_for_resend_flag")="Y","false", "true")))  %>'>
                                                            </telerik:RadButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle Wrap="false" Width="110px" />
                                                        <ItemStyle HorizontalAlign="Center" />
                                                    </telerik:GridTemplateColumn>--%>
                                                    <%-- <telerik:GridTemplateColumn UniqueName="Resend" AllowFiltering="false">
                                                        <ItemTemplate>
                                                            <telerik:RadButton ID="rbResend" runat="server" CommandName="Resend" Width="70px"
                                                                Text="Resend" Visible='<%# IIF( Eval("irs_status")="PROCESSING", "false", IIF( Eval("irs_status")="ACCEPTED", "false",  IIF(Eval("batched_for_resend_flag")="Y","false", "true")))  %>'>
                                                            </telerik:RadButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle Wrap="false" Width="90px" />
                                                        <ItemStyle HorizontalAlign="Center" />
                                                    </telerik:GridTemplateColumn>--%>
                                                    <telerik:GridBoundColumn HeaderText="1095 Count" ReadOnly="true" UniqueName="FormCnt"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" DataField="tot_95_sub">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <%--<telerik:GridBoundColumn HeaderText="Status" ReadOnly="true" UniqueName="Status"  AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                        DataField="status">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>--%>
                                                    <telerik:GridBoundColumn HeaderText="Unapprove Count" UniqueName="irsErrCount" AutoPostBackOnFilter="true"
                                                        FilterControlWidth="70%" DataField="irs_err_count">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="org_aca_upl_irs_bch_id" HeaderText="Org Batch Id"
                                                        AutoPostBackOnFilter="true" SortExpression="org_aca_upl_irs_bch_id" UniqueName="orgAcaUplIrsBchId"
                                                        FilterControlWidth="70%">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <%-- <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="aca_upl_irs_bch_id"
                                                        Text="Delete" UniqueName="DeleteRepLoc" ConfirmTextFormatString="Are you sure you want to delete this ACA Batch?">
                                                        <HeaderStyle Wrap="false" Width="50px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                    </telerik:GridButtonColumn>--%>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
            <%--<tr>
                <td colspan="2">
                </td>
            </tr>--%>
            <%--<tr>
                <td colspan="2">--%>
            <%--<telerik:RadGrid ID="rgIRSuploadXML" runat="server" AllowSorting="True" HeaderStyle-HorizontalAlign="Center"
                        AllowFilteringByColumn="false" AllowPaging="True" HeaderStyle-Font-Bold="true"
                        Width="100%" EnableAJAX="True" EnableAJAXLoadingTemplate="True" EmptyDataText="No Data Found"
                        CellSpacing="0" GridLines="None" PageSize="10">
                        <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" Scrolling-SaveScrollPosition="false"
                            ClientEvents-OnGridCreated="GridCreated" ClientEvents-OnKeyPress="keyPressed">
                        </ClientSettings>
                        <ExportSettings ExportOnlyData="true" IgnorePaging="True" OpenInNewWindow="true"
                            Pdf-PageWidth="1500px">
                        </ExportSettings>
                        <MasterTableView Width="100%" HeaderStyle-Font-Bold="true" CommandItemDisplay="Top" DataKeyNames="Form1094CUpstreamDetail_Id"
                            HeaderStyle-HorizontalAlign="Center" AllowMultiColumnSorting="True" AllowFilteringByColumn="false">
                            <CommandItemSettings ShowAddNewRecordButton="false" ShowRefreshButton="true" ShowExportToExcelButton="true"
                                ShowExportToWordButton="false" ShowExportToCsvButton="false" ShowExportToPdfButton="false" />
                            <PagerStyle Mode="NextPrevNumericAndAdvanced" Wrap="false" PageButtonCount="5"></PagerStyle>
                            <HeaderStyle HorizontalAlign="Center" />
                            <ItemStyle Wrap="false" />
                            <DetailTables>
                                <telerik:GridTableView DataKeyNames="EmployerInformationGrp_id"  Name="EmployerInformationGrp" Width="100%">
                                                                   
                                    <Columns>
                                       
                                    </Columns>
                                </telerik:GridTableView>
                            </DetailTables>
                            <DetailTables>
                            <telerik:GridTableView DataKeyNames="ALEMemberInformationGrp_Id"  Name="ALEMemberInformationGrp" Width="100%">
                                                                   
                                    <Columns>
                                       
                                    </Columns>
                                </telerik:GridTableView>
                            </DetailTables>
                            <Columns>
                                
                            </Columns>
                        </MasterTableView>
                        <GroupingSettings CaseSensitive="False" />
                        
                    </telerik:RadGrid>--%>
            <%-- </td>
            </tr>
            <tr>
                <td colspan="2">
                </td>
            </tr>
            <tr>
                <td colspan="2">
                </td>
            </tr>--%>
            <tr>
                <td>
                    <telerik:RadWindow KeepInScreenBounds="true" ID="rwIRSErrors" Behaviors="Close, Move"
                        VisibleStatusbar="false" DestroyOnClose="true" runat="server" Modal="true" Width="900px"
                        CenterIfModal="true" Height="510px">
                        <ContentTemplate>
                            <table id="tblImageDetails" runat="server" width="100%">
                                <tr>
                                    <td width="100%">
                                        <telerik:RadGrid ID="rgIRSretErrMsg" runat="server" AutoGenerateColumns="false" Width="870px"
                                            HeaderStyle-HorizontalAlign="Center" AllowSorting="false">
                                            <ExportSettings Excel-Format="Biff" ExportOnlyData="true" IgnorePaging="True" OpenInNewWindow="true">
                                            </ExportSettings>
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="false" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="400px" />
                                            </ClientSettings>
                                            <MasterTableView Width="100%" CommandItemDisplay="Top">
                                                <CommandItemSettings ShowAddNewRecordButton="false" ShowRefreshButton="false" ShowExportToExcelButton="true"
                                                    ShowExportToWordButton="false" ShowExportToCsvButton="false" ShowExportToPdfButton="false" />
                                                <Columns>
                                                    <telerik:GridBoundColumn HeaderText="Employer" DataField="employer_name" UniqueName="EmployerName">
                                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="20%" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Font-Bold="false" Width="20%" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="EIN" DataField="ein" UniqueName="ein">
                                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="10%" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="left" Font-Bold="false" Width="10%" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Employee Name" DataField="employee_name" UniqueName="EmployeeName">
                                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="20%" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="left" Font-Bold="false" Width="20%" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="SSN" DataField="employee_ssn" UniqueName="EmployeeSSN">
                                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="10%" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="left" Font-Bold="false" Width="10%" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Error Code" DataField="irs_ret_error_code" UniqueName="ErrorCode">
                                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="10%" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="left" Font-Bold="false" Width="10%" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Error Desc" DataField="irs_ret_error_desc" UniqueName="ErrorDesc">
                                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="30%" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="left" Font-Bold="false" Width="30%" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                    <asp:Button ID="btnSave" runat="server" Style="display: none;" />
                    <telerik:RadWindow ID="rwACABatch" runat="server" Modal="true" VisibleStatusbar="false"
                        CenterIfModal="true" Behaviors="Resize,move,Close" Width="580px" Height="180px"
                        KeepInScreenBounds="true">
                        <ContentTemplate>
                            <table width="560px" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td valign="top" width="70px">
                                                    <asp:Label ID="lblReceiptID" runat="server" Text="Receipt Id"></asp:Label>
                                                </td>
                                                <td valign="top" width="170px">
                                                    <telerik:RadTextBox ID="rtbReceiptId" Style="text-transform: uppercase" runat="server"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" TabIndex="1" Width="150px">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblrfvContactNumber1095" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvReceiptId" runat="server" ControlToValidate="rtbReceiptId"
                                                        ErrorMessage="Please enter Receipt Id" ForeColor="Red" ValidationGroup="valACABatches"
                                                        Display="Dynamic">
                                                    </asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbIRSStatus" runat="server" Width="140px" AutoPostBack="false"
                                                        Filter="StartsWith" MarkFirstMatch="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Value="NEW" Text="New" />
                                                            <telerik:RadComboBoxItem runat="server" Value="SUBMITTED" Text="Submitted" />
                                                            <telerik:RadComboBoxItem runat="server" Value="REJECTED" Text="Rejected" />
                                                            <telerik:RadComboBoxItem runat="server" Value="PARTIALLY_ACCEPTED" Text="Partially Accepted" />
                                                            <telerik:RadComboBoxItem runat="server" Value="ACCEPTED_WITH_ERRORS" Text="Accepted With Errors" />
                                                            <telerik:RadComboBoxItem runat="server" Value="ACCEPTED" Text="Accepted" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top" width="70px">
                                                    <asp:Label ID="lblACKFile" runat="server" Text="ACK File"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadAsyncUpload ID="ruACKAttachments" runat="server" Width="260px" MaxFileInputsCount="1"
                                                        OnClientValidationFailed="ValidationFailed">
                                                    </telerik:RadAsyncUpload>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr align="center">
                                                <td width="200px">
                                                </td>
                                                <td>
                                                    <telerik:RadButton ID="rbBatchSave" runat="server" Text="Save" ValidationGroup="valACABatches"
                                                        AutoPostBack="false" OnClientClicked="rbBatchSave_OnClientClicked">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbBatchCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                        OnClientClicked="rbBatchCancel_OnClientClicked">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <asp:SqlDataSource ID="sdsYear" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT 
                                report_year      year
                                , aca_rep_year_id
                            FROM
                                aca_reporting_year
                            ORDER BY year desc"></asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsGroup" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT  -- Main Query
    ari.aca_rep_info_id
    , ari.employer_name  
    , grp.grp_num         grp_num
    , grp.name			grp_name
    , ari.ein   
    , vcib.aca_rep_info_id
    , vcib.aca_rep_year_id
    , vcib.aca_ann_rep_id    
    , vcib.tot_count 
    , vcib.tot_95_sub  
    , vcib.original_upload_rcpt_id
    , vcib.upload_rcpt_id
    , vcib.last_upload_rcpt_id
    , vcib.upload_for
    , vcib.form_value
    , vcib.form_text 
    , vcib.last_aca_upl_irs_bch_id
    , NULL      state_code
    , NULL      payroll_state_id
FROM     
    aca_reporting_info              ari
    JOIN groups  		            grp     ON (grp.grp_id = ari.grp_id)
    JOIN aca_annual_reports         aar     ON (aar.aca_rep_info_id = ari.aca_rep_info_id)
    JOIN aca_vw_create_irs_batches  vcib    ON (vcib.aca_ann_rep_id = aar.aca_ann_rep_id)        
WHERE     
    aar.aca_rep_year_id = :P_ACA_REP_YEAR_ID  
UNION
SELECT  -- Main Query
    ari.aca_rep_info_id
    , ari.employer_name  
    , grp.grp_num         grp_num
    , grp.name			grp_name
    , ari.ein   
    , vcsb.aca_rep_info_id
    , vcsb.aca_rep_year_id
    , vcsb.aca_ann_rep_id    
    , vcsb.tot_count
    , vcsb.tot_95_sub  
    , vcsb.original_upload_rcpt_id
    , vcsb.upload_rcpt_id
    , vcsb.last_upload_rcpt_id
    , vcsb.upload_for
    , vcsb.form_value
    , vcsb.form_text 
    , vcsb.aca_upl_irs_bch_id
    , vcsb.state_code   state_code
    , vcsb.payroll_state_id   payroll_state_id
FROM     
    aca_reporting_info              ari
    JOIN groups  		            grp     ON (grp.grp_id = ari.grp_id)
    JOIN aca_annual_reports         aar     ON (aar.aca_rep_info_id = ari.aca_rep_info_id)  
    JOIN aca_vw_create_sta_batches  vcsb    ON (vcsb.aca_ann_rep_id = aar.aca_ann_rep_id)  
    LEFT JOIN aca_upload_irs_batches  aub   on( aub.aca_upl_irs_bch_id = vcsb.aca_upl_irs_bch_id )
WHERE     
    aar.aca_rep_year_id = :P_ACA_REP_YEAR_ID
ORDER BY 
    form_value
    , employer_name  
 ">
            <SelectParameters>
                <asp:ControlParameter ControlID="rcbYear" Name="P_ACA_REP_YEAR_ID" DefaultValue="0" />
                <%--  <asp:ControlParameter ControlID="rcbACAForm" Name="P_ACA_FORM_TYPE" DefaultValue="0" />--%>
            </SelectParameters>
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsACABatches" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
                                aub.aca_upl_irs_bch_id
                                , TRUNC(aub.batch_date)          batch_date
                                , aub.manifest_file_name          
                                , aub.filename               
                                , aub.upload_rcpt_id         
                                , aub.irs_status             
                                , aub.aca_upd_info_id        
                                , irs_ack_filename
                                , aub.tcc_id         
                                , aub.tcc_pwd        
                                , aub.software_id
                                , aub.no_of_aca_rep_in_bch
                                , aub.irs_acknowledgement
                                , aub.batched_for_resend_flag
                                , org_aca_upl_irs_bch_id
                                , DECODE( aui.form_type_code ,'B_FORMS', '1094/1095B', '1094/1095C' )   form_type_code
                                , aui.form_type_code        form_value
                                , aub.batch_type
                                , DECODE(aub.payroll_state_id, NULL, aub.form_type
                                    , aub.form_type || '_' || (SELECT state_code FROM payroll_states WHERE payroll_state_id = aub.payroll_state_id)  ) form_type
                                ,  DECODE(aub.irs_status
                                    , 'NEW', 1
                                    , 'SUBMITTED', 2
                                    , 'REJECTED', 3
                                    , 'PARTIALLY_ACCEPTED', 4
                                    , 'ACCEPTED_WITH_ERRORS', 5
                                    , 6
                                ) sort_order
                    FROM
                                aca_upload_irs_batches  aub
                                JOIN aca_upload_info    aui ON (aui.aca_upd_info_id = aub.aca_upd_info_id)    
                    WHERE
                                aub.aca_rep_year_id = :P_ACA_REP_YEAR_ID
                    ORDER BY 
                                sort_order,batch_date DESC">
            <SelectParameters>
                <asp:ControlParameter ControlID="rcbYear" Name="P_ACA_REP_YEAR_ID" DefaultValue="0" />
                <%-- <asp:ControlParameter ControlID="rcbACAForm" Name="P_ACA_FORM_TYPE" DefaultValue="0" />--%>
            </SelectParameters>
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsBatchGroup" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
                                ari.aca_rep_info_id
                                , grp.grp_num
                                , grp.name      grp_name
                                , ari.employer_name
                                , ari.ein
                                , (SELECT SUBMISSION_STATUS FROM aca_upload_1094b WHERE ACA_1094B_ID = a94b.aca_1094b_id AND ACA_UPL_IRS_BCH_ID = :P_ACA_UPL_IRS_BCH_ID ) status
                                , a94b.no_of_1095b_submitted  tot_95_sub
                                , (
                                    SELECT 
                                        COUNT(*) 
                                    FROM 
                                        aca_upload_1095b_1_2_3    a95c
                                        JOIN aca_1095b_part1_2_3  a95  ON (a95.aca_1095b_part_1_2_3_id = a95c.aca_1095b_part_1_2_3_id)
                                        JOIN aca_annual_reports   aar  ON (aar.aca_ann_rep_id = a95.aca_ann_rep_id)
                                    WHERE 
                                        a95c.aca_upl_irs_bch_id = :P_ACA_UPL_IRS_BCH_ID
                                        AND a95.status = 'IRS_ERROR'
                                        AND aar.aca_rep_info_id = a94b.aca_rep_info_id
                                        AND aar.aca_rep_year_id = a94b.aca_rep_year_id
                                    ) irs_err_count 
                            FROM
                                aca_upload_1094b         a94b
                                JOIN aca_reporting_info ari ON (ari.aca_rep_info_id = a94b.aca_rep_info_id)
                                JOIN groups               grp ON (grp.grp_id = ari.grp_id)
                            WHERE
                                a94b.aca_upl_irs_bch_id = :P_ACA_UPL_IRS_BCH_ID
                            UNION
                            SELECT
                                ari.aca_rep_info_id
                                , grp.grp_num
                                , grp.name          grp_name
                                , ari.employer_name
                                , ari.ein
                                , (SELECT SUBMISSION_STATUS FROM aca_upload_1094c_1_2 WHERE aca_1094c_part1_2_id = a94c.aca_1094c_part1_2_id AND ACA_UPL_IRS_BCH_ID = :P_ACA_UPL_IRS_BCH_ID) status
                                , a94c.no_of_1095c_submitted  tot_95_sub
                                , (
                                    SELECT 
                                        COUNT(*) 
                                    FROM 
                                        aca_upload_1095c_1      a95c
                                        JOIN aca_1095c_part1    a95     ON (a95.aca_1095c_part1_id = a95c.aca_1095c_part1_id)
                                        JOIN aca_annual_reports aar  ON (aar.aca_ann_rep_id = a95.aca_ann_rep_id)
                                    WHERE 
                                        a95c.aca_upl_irs_bch_id = :P_ACA_UPL_IRS_BCH_ID
                                        AND a95.status = 'IRS_ERROR'
                                        AND aar.aca_rep_info_id = a94c.aca_rep_info_id
                                        AND aar.aca_rep_year_id = a94c.aca_rep_year_id
                                    ) irs_err_count 
                            FROM
                                aca_upload_1094c_1_2         a94c
                                JOIN aca_reporting_info ari ON (ari.aca_rep_info_id = a94c.aca_rep_info_id)
                                JOIN groups               grp ON (grp.grp_id = ari.grp_id)
                            WHERE
                                a94c.aca_upl_irs_bch_id = :P_ACA_UPL_IRS_BCH_ID
                            ORDER BY 
                                employer_name ">
            <SelectParameters>
                <asp:ControlParameter ControlID="rgACABatches" Name="P_ACA_UPL_IRS_BCH_ID" PropertyName="SelectedValue"
                    DefaultValue="0" />
            </SelectParameters>
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsBatGrp" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
                                  ari.aca_rep_info_id
                                  , ari.employer_name
                                  , ari.ein
                                  , grp.grp_num
                                  , grp.name        grp_name          
                        FROM
                                  aca_upload_1094b         a94c
                                  JOIN aca_reporting_info ari ON (ari.aca_rep_info_id = a94c.aca_rep_info_id)
                                  JOIN groups               grp ON (grp.grp_id = ari.grp_id)
                        WHERE
                                  a94c.aca_rep_year_id = :P_ACA_REP_YEAR_ID
                        UNION
                        SELECT
                                  ari.aca_rep_info_id
                                  , ari.employer_name
                                  , ari.ein
                                  , grp.grp_num
                                  , grp.name        grp_name
                        FROM
                                  aca_upload_1094c_1_2         a94c
                                  JOIN aca_reporting_info ari ON (ari.aca_rep_info_id = a94c.aca_rep_info_id)
                                  JOIN groups               grp ON (grp.grp_id = ari.grp_id)
                        WHERE
                                  a94c.aca_rep_year_id = :P_ACA_REP_YEAR_ID
                        ORDER BY
                                  employer_name">
            <SelectParameters>
                <asp:ControlParameter ControlID="rcbYear" Name="P_ACA_REP_YEAR_ID" DefaultValue="0" />
            </SelectParameters>
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsbatches" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
                              aub.aca_upl_irs_bch_id
                              , TRUNC(aub.batch_date)     batch_date
                              , aub.manifest_file_name          
                              , aub.filename               
                              , aub.upload_rcpt_id         
                              , aub.irs_status
                              , aub.aca_upd_info_id        
                              , irs_ack_filename
                              , aub.tcc_id         
                              , aub.tcc_pwd        
                              , aub.software_id
                              , aub.no_of_aca_rep_in_bch
                              , aub.batched_for_resend_flag
                              , org_aca_upl_irs_bch_id
                                        , a94c.no_of_1095b_submitted                                                   tot_95_sub
                              , (
                                       SELECT 
                                                 COUNT(*) 
                                       FROM 
                                                 aca_upload_1095b_1_2_3    a95c
                                                 JOIN aca_1095b_part1_2_3  a95  ON (a95.aca_1095b_part_1_2_3_id = a95c.aca_1095b_part_1_2_3_id)
                                                 JOIN aca_annual_reports   aar  ON (aar.aca_ann_rep_id = a95.aca_ann_rep_id)
                                       WHERE 
                                                 a95c.aca_upl_irs_bch_id = aub.aca_upl_irs_bch_id
                                                 AND a95.status = 'IRS_ERROR'
                                                 AND aar.aca_rep_info_id = a94c.aca_rep_info_id
                                                 AND aar.aca_rep_year_id = a94c.aca_rep_year_id
                              ) irs_err_count
                              , 'B_FORMS'														form_value
                              , '1094/1095B'                                                  form_text
                              , aub.batch_type 
                              ,  DECODE(aub.irs_status
                                    , 'NEW', 1
                                    , 'SUBMITTED', 2
                                    , 'REJECTED', 3
                                    , 'PARTIALLY_ACCEPTED', 4
                                    , 'ACCEPTED_WITH_ERRORS', 5
                                    , 6
                                ) sort_order
                                , aub.form_type
                    FROM
                              aca_upload_irs_batches  aub
                              JOIN aca_upload_info      aui     ON (aui.aca_upd_info_id = aub.aca_upd_info_id)    
                              JOIN aca_upload_1094b   a94c   ON (a94c.aca_upl_irs_bch_id = aub.aca_upl_irs_bch_id)
                    WHERE
                              aub.aca_rep_year_id = :P_ACA_REP_YEAR_ID
                              AND a94c.aca_rep_info_id = :P_ACA_REP_INFO_ID
                    UNION
                    SELECT
                              aub.aca_upl_irs_bch_id
                              , TRUNC(aub.batch_date)     batch_date
                              , aub.manifest_file_name          
                              , aub.filename               
                              , aub.upload_rcpt_id         
                              , aub.irs_status
                              , aub.aca_upd_info_id        
                              , irs_ack_filename
                              , aub.tcc_id         
                              , aub.tcc_pwd        
                              , aub.software_id
                              , aub.no_of_aca_rep_in_bch
                              , aub.batched_for_resend_flag
                              , org_aca_upl_irs_bch_id
                                       , a94c.no_of_1095c_submitted  tot_95_sub
                              , (
                                       SELECT 
                                                 COUNT(*) 
                                       FROM 
                                                 aca_upload_1095c_1      a95c
                                                 JOIN aca_1095c_part1    a95     ON (a95.aca_1095c_part1_id = a95c.aca_1095c_part1_id)
                                                 JOIN aca_annual_reports aar  ON (aar.aca_ann_rep_id = a95.aca_ann_rep_id)
                                       WHERE 
                                                 a95c.aca_upl_irs_bch_id = aub.aca_upl_irs_bch_id
                                                 AND a95.status = 'IRS_ERROR'
                                                 AND aar.aca_rep_info_id = a94c.aca_rep_info_id
                                                 AND aar.aca_rep_year_id = a94c.aca_rep_year_id
                              ) irs_err_count
                              , 'C_FORMS' 														form_value
                              , '1094/1095C'                                                  form_text
                              , aub.batch_type 
                              ,  DECODE(aub.irs_status
                                    , 'NEW', 1
                                    , 'SUBMITTED', 2
                                    , 'REJECTED', 3
                                    , 'PARTIALLY_ACCEPTED', 4
                                    , 'ACCEPTED_WITH_ERRORS', 5
                                    , 6
                                ) sort_order
                                , aub.form_type
                    FROM
                              aca_upload_irs_batches  aub
                              JOIN aca_upload_info      aui     ON (aui.aca_upd_info_id = aub.aca_upd_info_id)    
                              JOIN aca_upload_1094c_1_2      a94c   ON (a94c.aca_upl_irs_bch_id = aub.aca_upl_irs_bch_id)
                    WHERE
                              aub.aca_rep_year_id = :P_ACA_REP_YEAR_ID
                              AND a94c.aca_rep_info_id = :P_ACA_REP_INFO_ID
                    ORDER BY 
                              sort_order
                              ,batch_date DESC
">
            <SelectParameters>
                <asp:ControlParameter ControlID="rcbYear" Name="P_ACA_REP_YEAR_ID" DefaultValue="0" />
                <asp:ControlParameter ControlID="rgbatchGrp" Name="P_ACA_REP_INFO_ID" PropertyName="SelectedValue"
                    DefaultValue="0" />
            </SelectParameters>
        </asp:SqlDataSource>
        <telerik:RadWindow ID="rwSubForms" runat="server" Behaviors="Close, Move, Resize"
            Style="display: none" DestroyOnClose="true" VisibleStatusbar="false" Title="Sub 1095 Count"
            Modal="true" Width="500px" OnClientShow="rwSubForms_OnClientShow">
            <ContentTemplate>
                <table id="tblSubForms" runat="server" width="100%">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgSubForms" runat="server" Width="470px" GroupPanelPosition="Top" AllowFilteringByColumn ="true"  AllowSorting ="true"
                                ResolvedRenderMode="Classic">
                                <ClientSettings ClientEvents-OnCommand="rgSubForms_OnCommand" ClientEvents-OnGridCreated="rgSubForms_GridCreated"
                                    Selecting-AllowRowSelect="true">
                                    <Scrolling AllowScroll="true" UseStaticHeaders="True" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay ="Top">
                                <CommandItemSettings RefreshText ="" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                </td>
                                                <td style="white-space: nowrap;">
                                                </td>
                                                <td align="right" width="70px">
                                                    <asp:LinkButton ID="lnkSubFormsClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                        OnClientClick="return lnkSubFormsClearFilter_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="width: 63px">
                                                    <asp:LinkButton ID="lnkSubFormsShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                        OnClientClick="return lnkSubFormsShowFilter_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgSubFormsRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        OnClientClick="return imgSubFormsRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                        ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridBoundColumn DataField="SSN" HeaderText="SSN" UniqueName="SSN" HeaderStyle-Width="30px"
                                            FilterControlAltText="Filter SSN  column" HeaderStyle-HorizontalAlign="Center"
                                            HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" FilterControlWidth="75%"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" ItemStyle-HorizontalAlign="Left">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="EmpName" HeaderText="Employee Name" UniqueName="EmpName" FilterControlAltText="Filter EmpName  column"
                                            HeaderStyle-Width="70px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                            FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                            HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Left">
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
