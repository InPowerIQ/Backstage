<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UploadCampEnrollment.aspx.vb" Inherits="ADS_UploadCampEnrollment" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmUploadCampEnrollment" runat="server">
        <telerik:RadAjaxLoadingPanel ID="ralpCampEnrollment" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmCampEnrollment" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramCampEnrollment" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEnrollment">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEnrollment" LoadingPanelID="ralpCampEnrollment" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <style type="text/css">
            div.RadGrid {
                word-wrap: break-word !important;
            }
        </style>
        <telerik:RadScriptBlock ID="rsbCampEnrollment" runat="server">
            <script type="text/javascript"> 
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    $find("<%=rgWorkQueue.ClientID %>").get_masterTableView().hideFilterItem();
                    $find("<%= ruDownload.ClientID %>").set_enabled(false);
                    $telerik.findElement($find("<%= rgWorkQueue.ClientID %>").get_element(), "lbImgClearFilter").style.display = "none";
                    BindWorkQueueGrid();
                }

                function rgWorkQueue_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 50;
                    var usableHt = browserWinHeight - otherCtrlHt;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var lnkShowHideFilter = $telerik.findElement($find("<% =rgWorkQueue.ClientID %>").get_element(), "lbImgShowFilter")

                    if (scrollArea != null) {
                        var ImagesDecidedHt = usableHt * 0.75;
                        if (ImagesDecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";

                        }
                        else {
                            if (lnkShowHideFilter.innerHTML == "Hide Filter") {
                                scrollArea.style.height = (ImagesDecidedHt - 20) + "px";
                            }
                            else {
                                scrollArea.style.height = ImagesDecidedHt + "px";
                                sender.GridHeaderDiv.style.marginRight = "17px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }
                }

                function rgWorkQueue_OnRowDataBound(sender, args) {
                    var Index = args.get_item().get_itemIndex();
                    var status = $find("<%=rgWorkQueue.ClientID %>").get_masterTableView().get_dataItems()[Index].getDataKeyValue("status");
                    var lbError = args.get_item().findElement("lbError");
                    var lblStatus = args.get_item().findElement("lblStatus");
                    if (status == "NEW" || status == "COMPLETED") {
                        lbError.style.display = "none";
                        lblStatus.innerHTML = status;
                    }
                    else {
                        lblStatus.innerHTML = "";
                        lbError.style.display = "";
                        lbError.innerHTML = status;
                    }
                    if (args.get_item().findElement("lbError") != null) {
                        document.getElementById(args.get_item().findElement("lbError").id).setAttribute("Index", Index);
                        document.getElementById(args.get_item().findElement("lbError").id).setAttribute("onclick", "javascript:return lbError_OnClientClick(this); return false;");
                    }

                    var lnkExcelFileName = document.createElement("a");
                    lnkExcelFileName.href = args.get_dataItem()["file_name"];
                    lnkExcelFileName.innerHTML = args.get_dataItem()["file_name"];
                    lnkExcelFileName.style.color = "#0000ff";
                    lnkExcelFileName.setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                    lnkExcelFileName.setAttribute("onclick", "lblExcelFileName_OnClientClick(this); return false;");
                    if (args.get_item().get_cell("file_name").children.length >= 1) {
                        args.get_item().get_cell("file_name").removeChild(args.get_item().get_cell("file_name").childNodes[1]);
                    }
                    args.get_item().get_cell("file_name").appendChild(lnkExcelFileName);
                }

                function lblExcelFileName_OnClientClick(sender, args) {
                    var RowIndex = sender.getAttribute("RowIndex");
                    $find("rgWorkQueue").get_masterTableView().selectItem(RowIndex);
                    var filename = $find("<%= rgWorkQueue.ClientID %>").get_selectedItems()[0].getDataKeyValue("file_name")
                    var stu_bch_id = $find("<%= rgWorkQueue.ClientID %>").get_selectedItems()[0].getDataKeyValue("stu_bch_id")
                    document.getElementById("<%=hfExcelFile.ClientID%>").value = filename
                    document.getElementById("<%=hfReqId.ClientID%>").value = stu_bch_id
                    $find("<%= rbHiddenWorkQueueExport.ClientID %>").click();
                }

                function rgError_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (dataHeight < 300) {
                            scrollArea.style.height = dataHeight + 30 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                        }
                        else {
                            scrollArea.style.height = 320 + "px";
                        }
                    }
                }

                function rgWorkQueue_OnCommand(sender, args) {
                    if (args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindWorkQueueGrid();
                    }
                    args.set_cancel(true);
                }

                function rtsCampEnrollment_OnClientTabSelected(sender, args) {
                    document.getElementById("<%= lblInformation.ClientID %>").innerHTML = "";
                    $telerik.$(".ruInputs li .ruRemove").click();
                    $find("<%= rcbDestGrp.ClientID %>").clearItems();
                    $find("<%= rcbDestGrp.ClientID %>").clearSelection();
                    $find("<%= rcbDestCamp.ClientID %>").clearItems();
                    $find("<%= rcbDestCamp.ClientID %>").clearSelection();
                    $find("<%= rtbGrpName.ClientID %>").set_value("");
                    $find("<%= rtbDesCampName.ClientID %>").set_value("");
                    $find("<%= ruDownload.ClientID %>").set_enabled(false);
                    $find("rbImportEnroll").set_enabled(false);

                    if (sender.get_selectedTab().get_value() == "WorkQueue") {
                        if ($find("<%= rgWorkQueue.ClientID %>").get_masterTableView().get_filterExpressions().get_count() != 0) {
                            clearFilterStudents();
                        }

                        else {
                            BindWorkQueueGrid();
                        }
                    }
                }

                function BindWorkQueueGrid(sender, args) {
                    $find("<%=ralpCampEnrollment.ClientID %>").show("<%= tblCampEnrollment.ClientID %>");
                    masterTableView = $find("<%= rgWorkQueue.ClientID %>").get_masterTableView();
                    PageMethods.getStudentCampWorkQueue(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), getStudentCampWorkQueueSuccess, getStudentCampWorkQueueFailure);
                }

                function getStudentCampWorkQueueSuccess(result) {
                    var rgWorkQueue = $find("<%= rgWorkQueue.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].err_msg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(result[0].row_count);
                            rgWorkQueue.clearSelectedItems();
                            rgWorkQueue.set_dataSource(result);
                            rgWorkQueue.dataBind();
                            rgWorkQueue.get_dataItems()[0].set_selected(true);
                        }
                        else {
                            $find("<%=ralpCampEnrollment.ClientID %>").hide("<%= tblCampEnrollment.ClientID %>");
                            alert(result[0].err_msg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyGrid($find("<%= rgWorkQueue.ClientID %>"));
                    }
                    rgWorkQueue_OnGridCreated($find("<%= rgWorkQueue.ClientID %>"), '');
                    $find("<%=ralpCampEnrollment.ClientID %>").hide("<%= tblCampEnrollment.ClientID %>");
                }

                function getStudentCampWorkQueueFailure(result) {
                    $find("<%=ralpCampEnrollment.ClientID %>").hide("<%= tblCampEnrollment.ClientID %>");
                    alert(result.get_message());
                }

                function rcbDestCamp_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rcbDestGrp.ClientID %>").get_value() == "") {
                        alert("Please select a Group");
                        args.set_cancel(true);
                    }

                }

                function rcbDestCamp_OnClientItemsRequesting(sender, args) {
                    args.get_context()["GrpID"] = $find("<%= rcbDestGrp.ClientID %>").get_value();
                }

                function rcbCampGroup_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbDestCamp_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $telerik.findControl(document, "rtbDesCampName").set_value(sender.get_selectedItem().get_attributes().getAttribute("camp_description"));
                        $find("<%= ruDownload.ClientID %>").set_enabled(true);
                    }
                    else {
                        $telerik.findControl(document, "rtbDesCampName").set_value("");
                        $find("<%= ruDownload.ClientID %>").set_enabled(false);
                    }
                }

                function rcbDestGrp_OnClientSelectedIndexChanged(sender, args) {
                    var rtbGrpName = $find("<%= rtbGrpName.ClientID %>");
                    var rcbDestCamp = $find("<%= rcbDestCamp.ClientID %>");
                    var rtbDesCampName = $find("<%= rtbDesCampName.ClientID %>")
                    var grpName;
                    if (sender.get_text() != "") {
                        grpName = sender.get_selectedItem().get_attributes().getAttribute("name");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                        rtbGrpName.set_value(grpName);
                        rcbDestCamp.clearSelection();
                        rcbDestCamp.clearItems();
                        rcbDestCamp.set_value("");
                        rcbDestCamp.set_text("");
                        document.getElementById("rtbDesCampName").value = "";
                    }
                }

                function rcbDestGrp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        var rcbDestCamp = $find("<%= rcbDestCamp.ClientID %>");
                        rcbDestCamp.clearSelection();
                        rcbDestCamp.clearItems();
                        rcbDestCamp.set_value("");
                        rcbDestCamp.set_text("");
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                        $find("<%= rtbDesCampName.ClientID %>").set_value("");
                    }
                }

                function rcbCampGroup_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbDestGrp_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rbImport_OnClientClicking(sender, args) {
                    if ($find("<%= rcbDestGrp.ClientID %>").get_value() == "") {
                        alert("Please select a Group");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rcbDestCamp.ClientID %>").get_value() == "") {
                        alert("Please select a Camp");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= ruDownload.ClientID %>").getUploadedFiles().length == 0) {
                        alert("Please select a file");
                        args.set_cancel(true);
                    }
                }

                function lbError_OnClientClick(sender) {
                    $find("<%= ralpCampEnrollment.ClientID%>").show("<%= rwError.ClientID%>");
                    var Index = sender.getAttribute("Index");
                    $find("rgWorkQueue").get_masterTableView().selectItem(Index)
                    if ($find("<%= rgError.ClientID %>").get_masterTableView().get_filterExpressions().get_count() != 0)
                        clearErrorFilter();
                    else
                        BindErrorGrid();
                    $find("<%= rwError.ClientID %>").set_title("Error(s) - " + $find("<%= rgWorkQueue.ClientID %>").get_selectedItems()[0].getDataKeyValue("grp_name"));
                    return false;
                }

                function BindErrorGrid(sender) {
                    var stu_bch_id = $find("<%= rgWorkQueue.ClientID %>").get_selectedItems()[0].getDataKeyValue("stu_bch_id");
                    masterTableView = $find("<%= rgError.ClientID %>").get_masterTableView();
                    $find("<%=ralpCampEnrollment.ClientID %>").show("<%= tblError.ClientID %>");
                    PageMethods.GetError(stu_bch_id, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetErrorSuccess, GetErrorFailure);
                }

                function GetErrorSuccess(ErrorsList) {
                    var rgError = $find("<%= rgError.ClientID %>").get_masterTableView();
                    if (ErrorsList.length > 0) {
                        if (ErrorsList[0].err_msg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(ErrorsList[0].row_count);
                            rgError.clearSelectedItems();
                            rgError.set_dataSource(ErrorsList);
                            rgError.dataBind();
                        }
                        else {
                            $find("<%=ralpCampEnrollment.ClientID %>").hide("<%= tblError.ClientID %>");
                            alert(ErrorsList[0].err_msg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyGrid($find("<%= rgError.ClientID %>"));
                    }
                    $find("<%=ralpCampEnrollment.ClientID %>").hide("<%= tblError.ClientID %>");
                    $find("<%= rwError.ClientID %>").show();
                    rgError_OnGridCreated($find("<%= rgError.ClientID %>"), '');
                    $find("<%= rwError.ClientID %>").set_height(document.getElementById("<%= tblError.ClientID %>").clientHeight + 42);
                }

                function GetErrorFailure(result) {
                    $find("<%=ralpCampEnrollment.ClientID %>").hide("<%= tblError.ClientID %>");
                    alert(result.get_message());
                }

                function rgError_OnCommand(sender, args) {
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindErrorGrid();
                    }
                    args.set_cancel(true);
                }

                function lbImgShowFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgWorkQueue.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgWorkQueue.ClientID%>").get_element(), "lbImgClearFilter").style.display = "";
                    }
                    else {
                        $find("<%=rgWorkQueue.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%=rgWorkQueue.ClientID%>").get_element(), "lbImgClearFilter").style.display = "none";
                        clearFilterStudents();
                    }
                    return false;
                }

                function clearFilterStudents() {
                    var rgWorkQueue = $find("<%= rgWorkQueue.ClientID %>");
                    var filterRow = $telerik.$(rgWorkQueue.get_element()).find(".rgFilterRow");
                    var rcbStatusFilter = $telerik.findControl(filterRow[0], "rcbStatusFilter");
                    $telerik.findElement(filterRow[0], "grp_name").value = "";
                    $telerik.findElement(filterRow[0], "camp_name").value = "";
                    $telerik.findElement(filterRow[0], "stu_bch_date").value = "";
                    $telerik.findElement(filterRow[0], "file_name").value = "";
                    $telerik.findElement(filterRow[0], "stu_bch_id").value = "";
                    $telerik.findElement(filterRow[0], "error_count").value = "";
                    if (rcbStatusFilter.get_value() != "All") {
                        rcbStatusFilter.findItemByText("All").select();
                    }
                    rgWorkQueue.get_masterTableView().get_filterExpressions().clear();
                    BindWorkQueueGrid();
                    return false;
                }

                function lbImgClearFilter_OnClientClick() {
                    clearFilterStudents();
                    return false;
                }

                function ibRefresh_OnClientClick() {
                    BindWorkQueueGrid();
                    return false;
                }

                function ibErrorRefreshButton_OnClientClick(sender) {
                    BindErrorGrid();
                    return false;
                }

                function BindEmptyGrid(sender) {
                    masterTableView.set_virtualItemCount(0);
                    sender.get_masterTableView().set_dataSource(new Array());
                    sender.get_masterTableView().dataBind();
                }

                function ruDownload_OnClientFileUploaded(sender, args) {
                    $find("rbImportEnroll").set_enabled(true);
                }
                function ruDownload_OnClientFileUploadFailed(sender, args) {
                    alert("Please select .csv file");
                    $find("rbImportEnroll").set_enabled(false);
                }

                function lbErrorClearFilter_OnClientClick() {
                    clearErrorFilter();
                    return false;
                }

                function clearErrorFilter() {
                    var grid = $find("<%= rgError.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var player_name = $telerik.findElement(filterRow[0], "player_name");
                    var error_message = $telerik.findElement(filterRow[0], "error_message");
                    grid.get_masterTableView().get_filterExpressions().clear();
                    if (player_name.value != "" || error_message.value != "") {
                        BindErrorGrid();
                    }
                    player_name.value = "";
                    error_message.value = "";
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblCampEnrollment" width="100%" runat="server">
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsCampEnrollment" runat="server" MultiPageID="rmCampEnrollment"
                            SelectedIndex="0" OnClientTabSelected="rtsCampEnrollment_OnClientTabSelected">
                            <Tabs>
                                <telerik:RadTab PageViewID="rpvUploadFile" Text="Upload File" Value="UploadFile" runat="server"
                                    Selected="true">
                                </telerik:RadTab>
                                <telerik:RadTab PageViewID="rpvWorkQueue" Text="Work Queue" Value="WorkQueue" runat="server">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmCampEnrollment" runat="server" Width="100%" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvUploadFile" runat="server">
                                <table style="white-space: nowrap;">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="padding-left: 10px">
                                                        <asp:Label ID="lblgrpNum" runat="server" Text="Group Num"></asp:Label>
                                                    </td>
                                                    <td style="padding: 5px">
                                                        <telerik:RadComboBox ID="rcbDestGrp" Filter="StartsWith" runat="server" DataTextField="grp_num"
                                                            HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbDestGrp_OnClientSelectedIndexChanged"
                                                            Width="95px" DropDownWidth="520px" OnClientDropDownClosed="rcbDestGrp_OnClientDropDownClosed"
                                                            OnClientKeyPressing="rcbCampGroup_OnClientKeyPressing" MarkFirstMatch="true" OnClientItemsRequesting="rcbDestGrp_OnClientItemsRequesting"
                                                            AppendDataBoundItems="true" ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="width: 150px; white-space: nowrap" align="left">
                                                                            <asp:Label ID="lblHeaderGroupNum" runat="server" Width="100px" Text="Group Num "></asp:Label>
                                                                        </td>
                                                                        <td style="width: 350px" align="left">
                                                                            <asp:Label ID="lblHeaderName" runat="server" Width="100px" Text="Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                                            <table style="width: 505px">
                                                                                <tr>
                                                                                    <td style="width: 150px;">
                                                                                        #= Text #
                                                                                    </td>
                                                                                    <td style="width: 350px;">
                                                                                        #= Attributes.name #
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="UploadCampEnrollment.aspx" Method="GetGroup">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="padding-left: 30px">
                                                        <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                                                    </td>
                                                    <td style="padding: 5px">
                                                        <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td style="padding-left: 30px">
                                                        <asp:Label ID="lblCamp" runat="server" Text="Camp"></asp:Label>
                                                    </td>
                                                    <td style="padding: 5px">
                                                        <telerik:RadComboBox ID="rcbDestCamp" runat="server" EmptyMessage="" Width="150px"
                                                            DataTextField="camp_code" DataValueField="camp_id" DropDownWidth="550px" OnClientItemsRequesting="rcbDestCamp_OnClientItemsRequesting"
                                                            OnClientSelectedIndexChanged="rcbDestCamp_OnClientSelectedIndexChanged" OnClientKeyPressing="rcbCampGroup_OnClientKeyPressing"
                                                            AutoPostBack="false" EnableLoadOnDemand="true" OnClientDropDownOpening="rcbDestCamp_OnClientDropDownOpening">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="width: 150px; white-space: nowrap" align="left">
                                                                            <asp:Label ID="lblHeaderDescCamp" runat="server" Width="100px" Text="Destination Camp "></asp:Label>
                                                                        </td>
                                                                        <td style="width: 350px" align="left">
                                                                            <asp:Label ID="lblHeaderName" runat="server" Width="100px" Text="Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                                <table style="width: 505px">
                                                                    <tr>
                                                                        <td style="width: 150px;">
                                                                            #= Text #
                                                                        </td>
                                                                        <td style="width: 350px;">
                                                                            #= Attributes.camp_description #
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="UploadCampEnrollment.aspx" Method="GetCampEnrollment">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="padding-left: 30px">
                                                        <asp:Label ID="lblCampName" runat="server" Text="Camp Name"></asp:Label>
                                                    </td>
                                                    <td style="padding: 5px">
                                                        <telerik:RadTextBox ID="rtbDesCampName" runat="server" ReadOnly="true" Width="300px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding-top: 15px">
                                            <fieldset style="width: 80%">
                                                <legend style="font-size: 15px">Camp CSV File</legend>
                                                <table id="tblBannerDownload" runat="server" cellpadding="0" width="60%" style="table-layout: fixed">
                                                    <tr>
                                                        <td valign="middle" style="width: 2%; white-space: nowrap">
                                                            <asp:Label ID="lblFile" runat="server" Text="File"></asp:Label>
                                                        </td>
                                                        <td style="width: 15%">
                                                            <telerik:RadAsyncUpload ID="ruDownload" runat="server" MaxFileInputsCount="1" AllowedFileExtensions=".csv" OnClientFileUploaded="ruDownload_OnClientFileUploaded"
                                                                OnClientValidationFailed="ruDownload_OnClientFileUploadFailed">
                                                            </telerik:RadAsyncUpload>
                                                        </td>
                                                        <td style="width: 15%">
                                                            <asp:Label ID="lblInstruction" runat="server" Text="Allowed File Extension: .CSV File only " ForeColor="Red"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </fieldset>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding-left: 435px">
                                            <telerik:RadButton ID="rbImportEnroll" runat="server" Text="Import Enrollment File" OnClientClicking="rbImport_OnClientClicking" Enabled="false">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvWorkQueue" runat="server">
                                <table style="width: 100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgWorkQueue" runat="server" AllowPaging="true" AllowSorting="True" PageSize="50"
                                                Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="True">
                                                <GroupingSettings CaseSensitive="false" />
                                                <PagerStyle AlwaysVisible="true" />
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgWorkQueue_OnGridCreated" OnRowDataBound="rgWorkQueue_OnRowDataBound" OnCommand="rgWorkQueue_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" DataKeyNames="stu_bch_id, file_name" ClientDataKeyNames="grp_name, stu_bch_date, status, file_name, stu_bch_id, error_count"
                                                    CommandItemDisplay="Top" HeaderStyle-Font-Bold="true">
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblWorkQueueItemTemp" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px"></td>
                                                                <td style="white-space: nowrap"></td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lbImgClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lbImgClearFilter_OnClientClick(this);" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lbImgShowFilter" runat="server" Text="Show Filter" OnClientClick="return lbImgShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="ibRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return ibRefresh_OnClientClick (this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="grp_name" FilterControlAltText="Filter grp_name column" CurrentFilterFunction="StartsWith"
                                                            FilterControlWidth="85%" HeaderText="Group Name" SortExpression="grp_name" UniqueName="grp_name"
                                                            AutoPostBackOnFilter="true" ReadOnly="True">
                                                            <HeaderStyle Width="230px" />
                                                            <ItemStyle VerticalAlign="Top" Width="230px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="camp_name" FilterControlAltText="Filter camp_name column" CurrentFilterFunction="StartsWith"
                                                            FilterControlWidth="85%" HeaderText="Camp Name" SortExpression="camp_name" UniqueName="camp_name"
                                                            AutoPostBackOnFilter="true" ReadOnly="True">
                                                            <HeaderStyle Width="230px" />
                                                            <ItemStyle VerticalAlign="Top" Width="230px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="stu_bch_date" FilterControlAltText="Filter stu_bch_date column"
                                                            ShowFilterIcon="true" DataType="System.DateTime" HeaderText="Upload Date" DataFormatString="{0:MM-dd-yyyy}"
                                                            FilterDateFormat="MM-dd-yyyy" SortExpression="stu_bch_date" UniqueName="stu_bch_date"
                                                            PickerType="None" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="85%">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridTemplateColumn DataField="status" FilterControlAltText="Filter status column"
                                                            FilterControlWidth="85%" CurrentFilterFunction="StartsWith" AndCurrentFilterValue="StartsWith" AllowSorting="true" HeaderText="Current Status"
                                                            SortExpression="status" UniqueName="status" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbStatusFilter" runat="server" Width="130px"
                                                                    OnClientSelectedIndexChanged="rcbStatusFilter_OnClientSelectedIndexChanged"
                                                                    SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("status").CurrentFilterValue %>'>
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="ERROR" Value="ERROR" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="COMPLETED" Value="COMPLETED" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbStatusFilter" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbStatusFilter_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("status", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("status", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblStatus" runat="server" Text="" SkinID="NoBold"
                                                                    Style="vertical-align: top;"></asp:Label>
                                                                <asp:LinkButton ID="lbError" runat="server" Width="18px" Height="18px" AutoPostback="false" ForeColor="Red" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Width="130px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                                            <ItemStyle Width="130px" HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="file_name" FilterControlAltText="Filter file_name column"
                                                            FilterControlWidth="90%" CurrentFilterFunction="StartsWith" AllowSorting="true" HeaderText="File Name"
                                                            SortExpression="file_name" UniqueName="file_name" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Width="260px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                                                Wrap="False" />
                                                            <ItemStyle Width="260px" HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="stu_bch_id" FilterControlAltText="Filter stu_bch_id column" CurrentFilterFunction="StartsWith"
                                                            FilterControlWidth="75%" HeaderText="Batch ID" SortExpression="stu_bch_id" UniqueName="stu_bch_id"
                                                            AutoPostBackOnFilter="true" ReadOnly="True">
                                                            <HeaderStyle Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="error_count" FilterControlAltText="Filter error_count column" CurrentFilterFunction="StartsWith"
                                                            FilterControlWidth="75%" HeaderText="Error Count" SortExpression="error_count" UniqueName="error_count"
                                                            AutoPostBackOnFilter="true" ReadOnly="True">
                                                            <HeaderStyle Width="110px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="110px" />
                                                        </telerik:GridBoundColumn>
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
                <tr>
                    <td align="Left" style="padding-left: 180px">
                        <asp:Label ID="lblInformation" runat="server" Text="" ForeColor="Red"></asp:Label>
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwError" runat="server" Modal="true" Behaviors="Move,Close"
                KeepInScreenBounds="true" Width="1150px" VisibleStatusbar="false">
                <ContentTemplate>
                    <table id="tblError" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgError" runat="server" AutoGenerateColumns="false" AllowSorting="true"
                                    Width="100%" AllowFilteringByColumn="true" AllowPaging="true" PageSize="50" PagerStyle-AlwaysVisible="true">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnCommand="rgError_OnCommand" OnGridCreated="rgError_OnGridCreated" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="Top" TableLayout="Fixed">
                                        <CommandItemTemplate>
                                            <table id="tblErrItemTemp" width="100%" runat="server">
                                                <tr>
                                                    <td></td>
                                                    <td style="width: 70px" align="right">
                                                        <asp:LinkButton ID="lbErrorClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lbErrorClearFilter_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px" align="right">
                                                        <asp:ImageButton ID="ibErrorRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                            OnClientClick="return ibErrorRefreshButton_OnClientClick(this)" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                There are no records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn HeaderText="Identifier" UniqueName="player_name" DataField="player_name"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="160px" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="200px" />
                                                <ItemStyle VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Athletic Error Message" UniqueName="error_message" DataField="error_message"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="290px" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="330px" />
                                                <ItemStyle VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                    <table id="tblBtnSelest" runat="server">
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfGroupId" runat="server" />
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <asp:HiddenField ID="hfGrpID" runat="server" />
            <telerik:RadButton ID="rbHiddenWorkQueueExport" runat="server" Style="display: none;">
            </telerik:RadButton>
            <asp:HiddenField ID="hfExcelFile" runat="server" />
            <asp:HiddenField ID="hfReqId" runat="server" />
            <telerik:RadButton ID="rbHiddenErrorExport" runat="server" Style="display: none;">
            </telerik:RadButton>
        </div>
    </form>
</body>
</html>
