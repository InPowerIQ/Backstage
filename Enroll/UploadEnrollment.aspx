<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UploadEnrollment.aspx.vb" Inherits="Enroll_UploadEnrollment" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmUploadEnrollment" runat="server">
        <telerik:RadAjaxLoadingPanel ID="ralpEnrollment" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmEnrollment" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramEnrollment" runat="server">            
            <AjaxSettings>                
                <telerik:AjaxSetting AjaxControlID="tblEnrollment">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEnrollment" LoadingPanelID="ralpEnrollment" />  
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>

        <style type="text/css">         
              div.RadGrid {               
                 word-wrap:break-word !important;
              }
        </style>

        <telerik:RadScriptBlock ID="rsbEnrollment" runat="server">
            <script type="text/javascript"> 
                function pageLoad() {                   
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });                   
                    $find("<%=rgWorkQueue.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgWorkQueue.ClientID %>").get_element(), "lnkImgClearFilter").style.display = "none";
                    BindWorkQueueGrid();                    
                }
                
                function ibFind_OnClientClick(sender) {
                    ucSearchGroup("g.corporate_flag='Y'", "N");
                    return false;
                }

                function ucSearchGroupResult(grpNum, grpID, aca, grpName) {                    
                    if (grpNum != "") {
                        $find("<%= ucGroupGrid.ClientID %>" + "_rcbGroup").set_text(grpNum);
                        $find("<%= rtbGrpName.ClientID %>").set_value(grpName);
                        $find("<%= ruAttachEnrollmentFiles.ClientID %>").set_enabled(true);
                        $find("<%= ruAttachAdhocFiles.ClientID %>").set_enabled(true);
                    }                                      
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {                   
                    var rtbGrpName = $find("<%= rtbGrpName.ClientID %>");
                    var grpName;
                    if (sender.get_text() != "") {
                        grpName = sender.get_selectedItem().get_attributes().getAttribute("name");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                        rtbGrpName.set_value(grpName);
                    }                   
                    $find("<%= ruAttachEnrollmentFiles.ClientID %>").set_enabled(true);
                    $find("<%= ruAttachAdhocFiles.ClientID %>").set_enabled(true);
                }

                function rcbGroup_OnClientBlur(sender, args) {
                    var rtbGrpName = $find("<%= rtbGrpName.ClientID %>");
                    if (sender.get_text() == "") {
                        rtbGrpName.set_value("");
                        $telerik.$(".ruInputs li .ruRemove").click();
                        $find("<%= ruAttachEnrollmentFiles.ClientID %>").set_enabled(false);
                        $find("<%= ruAttachAdhocFiles.ClientID %>").set_enabled(false);
                    }
                }

                function ruAttachEnrollmentFiles_ValidationFailed(sender, args) {
                    alert("Please select file format xls or xlsx");
                    $find("<%= ruAttachAdhocFiles.ClientID %>").set_enabled(false);
                    return false;
                }

                function ruAttachEnrollmentFiles_FileUploaded(sender, args) {                                    
                    $find("<%= rbImportEnroll.ClientID %>").set_enabled(true);
                    $find("<%= ruAttachAdhocFiles.ClientID %>").set_enabled(false);
                    document.getElementById("<%= lblInformation.ClientID %>").innerHTML = "";
                    return false;
                }

                function ruAttachEnrollmentFiles_FileRemoved(sender, args) {
                    $find("<%= rbImportEnroll.ClientID %>").set_enabled(false);
                    return false;
                }

                function ruAttachAdhocFiles_ValidationFailed(sender, args) {
                    alert("Please select file format xls or xlsx");
                    $find("<%= ruAttachEnrollmentFiles.ClientID %>").set_enabled(false);
                    return false;
                }

                function ruAttachAdhocFiles_FileUploaded(sender, args) {
                    $find("<%= rbImportEnroll.ClientID %>").set_enabled(true);
                    $find("<%= ruAttachEnrollmentFiles.ClientID %>").set_enabled(false);
                    document.getElementById("<%= lblInformation.ClientID %>").innerHTML = "";
                    return false;
                }

                function ruAttachAdhocFiles_FileRemoved(sender, args) {
                    $find("<%= rbImportEnroll.ClientID %>").set_enabled(false);
                    return false;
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
                    var lnkShowHideFilter = $telerik.findElement($find("<% =rgWorkQueue.ClientID %>").get_element(), "lnkImgShowFilter")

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

                function imgRefresh_OnClientClick() { 
                    BindWorkQueueGrid();
                    return false;
                }

                function lnkImgShowFilter_OnClientClick(sender, args) {                    
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgWorkQueue.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgWorkQueue.ClientID%>").get_element(), "lnkImgClearFilter").style.display = "";
                    }
                    else {
                        $find("<%=rgWorkQueue.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%=rgWorkQueue.ClientID%>").get_element(), "lnkImgClearFilter").style.display = "none";                        
                        clearFilterEmployees();
                    }
                    return false;
                }

                function lnkImgClearFilter_OnClientClick() {
                    clearFilterEmployees();
                    return false;
                }

                function clearFilterEmployees() {                    
                    var rgWorkQueue = $find("<%= rgWorkQueue.ClientID %>");
                    var filterRow = $telerik.$(rgWorkQueue.get_element()).find(".rgFilterRow");
                    var rcbStatusFilter = $telerik.findControl(filterRow[0], "rcbStatusFilter");                    
                    $telerik.findElement(filterRow[0], "grp_num").value="";
                    $telerik.findElement(filterRow[0], "name").value = "";
                    $telerik.findElement(filterRow[0], "upload_date").value = "";                  
                    $telerik.findElement(filterRow[0], "username").value = "";
                    $telerik.findElement(filterRow[0], "excel_file_name").value = "";
                    $telerik.findElement(filterRow[0], "enr_req_id").value = "";
                    $telerik.findElement(filterRow[0], "error_count").value = "";                    
                    if (rcbStatusFilter.get_value() != "All") {
                        rcbStatusFilter.findItemByText("All").select();
                    }
                    rgWorkQueue.get_masterTableView().get_filterExpressions().clear();                                      
                    BindWorkQueueGrid();
                    return false;
                }

                function rtsEnrollment_OnClientTabSelected(sender, args) {                    
                    document.getElementById("<%= lblInformation.ClientID %>").innerHTML = "";
                    $telerik.$(".ruInputs li .ruRemove").click();
                    $find("<%= ucGroupGrid.ClientID %>" + "_rcbGroup").clearItems();
                    $find("<%= ucGroupGrid.ClientID %>" + "_rcbGroup").clearSelection();                
                    $find("<%= rtbGrpName.ClientID %>").set_value("");
                    $find("<%= ruAttachEnrollmentFiles.ClientID %>").set_enabled(false);                    
                    $find("<%= ruAttachAdhocFiles.ClientID %>").set_enabled(false);
                    $find("rbImportEnroll").set_enabled(false);
                  
                    if (sender.get_selectedTab().get_value() == "WorkQueue") {
                        if ($find("<%= rgWorkQueue.ClientID %>").get_masterTableView().get_filterExpressions().get_count() != 0) {
                           clearFilterEmployees();
                       }
                       else {
                           BindWorkQueueGrid();
                        }
                        $find("<%=rgWorkQueue.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("rgWorkQueue").get_element(), "lnkImgClearFilter").style.display = "none"
                        $telerik.findElement($find("<%= rgWorkQueue.ClientID%>").get_element(), "lnkImgShowFilter").innerHTML = "Show Filter";
                   }
                }                

                function BindWorkQueueGrid(sender, args) {                    
                    $find("<%=ralpEnrollment.ClientID %>").show("<%= tblEnrollment.ClientID %>");
                    masterTableView = $find("<%= rgWorkQueue.ClientID %>").get_masterTableView();                   
                    PageMethods.getEmployeeWorkQueue(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), getEmployeeWorkQueueSuccess, getEmployeeWorkQueueFailure);
                }

                function getEmployeeWorkQueueSuccess(result) {                    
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
                            $find("<%=ralpEnrollment.ClientID %>").hide("<%= tblEnrollment.ClientID %>");
                            alert(result[0].err_msg);
                            return false;
                        }
                    }
                    else {                        
                        BindEmptyGrid($find("<%= rgWorkQueue.ClientID %>"));                        
                    }
                    rgWorkQueue_OnGridCreated($find("<%= rgWorkQueue.ClientID %>"), '');
                    $find("<%=ralpEnrollment.ClientID %>").hide("<%= tblEnrollment.ClientID %>");
                }

                function getEmployeeWorkQueueFailure(result) {
                    $find("<%=ralpEnrollment.ClientID %>").hide("<%= tblEnrollment.ClientID %>");
                    alert(result.get_message());
                }

                function rgWorkQueue_OnRowDataBound(sender, args) {
                    var Index = args.get_item().get_itemIndex();
                    var status = $find("<%=rgWorkQueue.ClientID %>").get_masterTableView().get_dataItems()[Index].getDataKeyValue("status");
                    var lnkError = args.get_item().findElement("lnkError");
                    var lblStatus = args.get_item().findElement("lblStatus");
                    if (status == "NEW" || status == "COMPLETED") {
                        lnkError.style.display = "none";
                        lblStatus.innerHTML = status;
                    }
                    else {
                        lblStatus.innerHTML = "";
                        lnkError.style.display = "";
                        lnkError.innerHTML = status;
                    }
                    if (args.get_item().findElement("lnkError") != null) {
                        document.getElementById(args.get_item().findElement("lnkError").id).setAttribute("Index", Index);
                        document.getElementById(args.get_item().findElement("lnkError").id).setAttribute("onclick", "javascript:return lnkError_OnClientClick(this); return false;");
                    } 

                    var lnkExcelFileName = document.createElement("a");
                    lnkExcelFileName.href = args.get_dataItem()["excel_file_name"];
                    lnkExcelFileName.innerHTML = args.get_dataItem()["excel_file_name"];
                    lnkExcelFileName.style.color = "#0000ff";
                    lnkExcelFileName.setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                    lnkExcelFileName.setAttribute("onclick", "lblExcelFileName_OnClientClick(this); return false;");
                    if (args.get_item().get_cell("excel_file_name").children.length >= 1) {
                        args.get_item().get_cell("excel_file_name").removeChild(args.get_item().get_cell("excel_file_name").childNodes[1]);
                    }
                    args.get_item().get_cell("excel_file_name").appendChild(lnkExcelFileName);
                }
                

                function lblExcelFileName_OnClientClick(sender, args) {                    
                    var RowIndex = sender.getAttribute("RowIndex");
                    $find("rgWorkQueue").get_masterTableView().selectItem(RowIndex);                   
                    var filename  = $find("<%= rgWorkQueue.ClientID %>").get_selectedItems()[0].getDataKeyValue("excel_file_name")
                    var reqID  = $find("<%= rgWorkQueue.ClientID %>").get_selectedItems()[0].getDataKeyValue("enr_req_id")
                    document.getElementById("<%=hfExcelFile.ClientID%>").value = filename
                    document.getElementById("<%=hfReqId.ClientID%>").value = reqID
                    $find("<%= rbHiddenWorkQueueExport.ClientID %>").click();
                }

                function lnkError_OnClientClick(sender) {
                    $find("<%= ralpEnrollment.ClientID%>").show("<%= rwError.ClientID%>");                    
                    var Index = sender.getAttribute("Index");
                    $find("rgWorkQueue").get_masterTableView().selectItem(Index)
                    if ($find("<%= rgError.ClientID %>").get_masterTableView().get_filterExpressions().get_count() != 0)
                        clearErrorFilter();
                    else
                        BindErrorGrid();
                    $find("<%= rwError.ClientID %>").set_title("Error(s) - " + $find("<%= rgWorkQueue.ClientID %>").get_selectedItems()[0].getDataKeyValue("grp_num"));
                    return false;
                }

                function BindErrorGrid(sender) {                    
                    var req_id = $find("<%= rgWorkQueue.ClientID %>").get_selectedItems()[0].getDataKeyValue("enr_req_id");                    
                    masterTableView = $find("<%= rgError.ClientID %>").get_masterTableView();
                    $find("<%=ralpEnrollment.ClientID %>").show("<%= tblError.ClientID %>");
                    PageMethods.GetError(req_id, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetErrorSuccess, GetErrorFailure);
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
                            $find("<%=ralpEnrollment.ClientID %>").hide("<%= tblError.ClientID %>");
                            alert(ErrorsList[0].err_msg);
                            return false;
                        }
                    }
                    else {
                           BindEmptyGrid($find("<%= rgError.ClientID %>"));
                    }
                    $find("<%=ralpEnrollment.ClientID %>").hide("<%= tblError.ClientID %>");
                    $find("<%= rwError.ClientID %>").show();
                    rgError_OnGridCreated($find("<%= rgError.ClientID %>"), '');
                    $find("<%= rwError.ClientID %>").set_height(document.getElementById("<%= tblError.ClientID %>").clientHeight + 42);
                }

                function GetErrorFailure(result) {
                    $find("<%=ralpEnrollment.ClientID %>").hide("<%= tblError.ClientID %>");
                    alert(result.get_message());
                }

                function rgError_OnCommand(sender, args) {                    
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindErrorGrid();
                    }
                    args.set_cancel(true);
                }

                function lnkErrorClearFilter_OnClientClick() {
                    clearErrorFilter();
                    return false;
                }

                function clearErrorFilter() {                   
                    var grid = $find("<%= rgError.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var source = $telerik.findControl(filterRow[0], "rcbSource");
                    var alert_type= $telerik.findElement(filterRow[0], "alert_type");                    
                    var record_identifier = $telerik.findElement(filterRow[0], "record_identifier");
                    var column_name = $telerik.findElement(filterRow[0], "column_name");
                    var column_data = $telerik.findElement(filterRow[0], "column_data");
                    var alert_message = $telerik.findElement(filterRow[0], "alert_message");
                    grid.get_masterTableView().get_filterExpressions().clear();
                    if (alert_type.value != ""||record_identifier.value != "" || column_name.value != "" || column_data.value != "" || alert_message.value != "") {
                        BindErrorGrid();
                    }
                    if (source.get_value() != "All")
                        source.findItemByText("All").select();
                    alert_type.value = "";
                    record_identifier.value = "";
                    column_name.value = "";
                    column_data.value = "";
                    alert_message.value = "";                   
                }

                function ibExportToExcel_OnClientClick(sender, args) {
                    document.getElementById("<%=hfReqId.ClientID%>").value =""
                    document.getElementById("<%=hfExcelFile.ClientID%>").value = ""
                    var filename = $find("<%= rgWorkQueue.ClientID %>").get_selectedItems()[0].getDataKeyValue("excel_file_name")
                    var reqID = $find("<%= rgWorkQueue.ClientID %>").get_selectedItems()[0].getDataKeyValue("enr_req_id")
                    document.getElementById("<%=hfExcelFile.ClientID%>").value = filename
                    document.getElementById("<%=hfReqId.ClientID%>").value = reqID
                    $find("<%= rbHiddenErrorExport.ClientID %>").click();
                    return false;
                }

                function ibErrorRefreshButton_OnClientClick(sender) {
                    BindErrorGrid();
                    return false;
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function BindEmptyGrid(sender) {
                    masterTableView.set_virtualItemCount(0);
                    sender.get_masterTableView().set_dataSource(new Array());
                    sender.get_masterTableView().dataBind();
                }

                function lnkTempFile_OnclientClick(sender, args) {
                    $find("<%= rbHiddenTempFile.ClientID %>").click();
                    return false;
                }

                function lnkTempValidate_OnclientClick(sender, args) {
                    $find("<%= rbHiddenTempValidate.ClientID %>").click();
                    return false;                    
                }
            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblEnrollment" width="100%" runat="server">
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsEnrollment" runat="server" MultiPageID="rmEnrollment"
                            SelectedIndex="0" OnClientTabSelected="rtsEnrollment_OnClientTabSelected">
                            <Tabs>
                                <telerik:RadTab  PageViewID="rpvUploadFile" Text="Upload File" Value="UploadFile" runat="server"
                                    Selected="true">
                                </telerik:RadTab>
                                <telerik:RadTab PageViewID="rpvWorkQueue" Text="Work Queue" Value="WorkQueue"  runat="server">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmEnrollment" runat="server" Width="100%" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvUploadFile" runat="server">
                                <table style="white-space: nowrap;">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="padding-left: 12px">
                                                        <asp:ImageButton ID="ibFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                                            ToolTip="Search Groups" OnClientClick="return ibFind_OnClientClick(this);" />
                                                    </td>
                                                    <td style="padding-left: 10px">
                                                        <asp:Label ID="lblgrpNum" runat="server" Text="Group Num"></asp:Label>
                                                    </td>
                                                    <td style="padding: 5px">
                                                        <UC:ucGroupGrid ID="ucGroupGrid" runat="server" />
                                                    </td>
                                                    <td style="padding-left: 30px">
                                                        <asp:Label ID="lblGrpName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                    <td style="padding: 5px">
                                                        <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px">
                                                        </telerik:RadTextBox>
                                                    </td>                                                     
                                                    <td style="padding-left:10px">
                                                        <asp:LinkButton ID="lnkTempFile" runat="server" Text="Template File" OnClientClick="return lnkTempFile_OnclientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="padding-left: 10px">
                                                        <asp:LinkButton ID="lnkTempValidate" runat="server" Text="Validation File" OnClientClick="return lnkTempValidate_OnclientClick(this);"></asp:LinkButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <fieldset>
                                                <legend style="font-size: 15px">Validate ORCHR File</legend>
                                                <table>
                                                    <tr>
                                                        <td width="350px">
                                                            <telerik:RadAsyncUpload ID="ruAttachEnrollmentFiles" runat="server" Width="260px" MaxFileInputsCount="1"
                                                                AllowedFileExtensions=".xls,.xlsx" OnClientValidationFailed="ruAttachEnrollmentFiles_ValidationFailed"
                                                                OnClientFileUploaded="ruAttachEnrollmentFiles_FileUploaded" OnClientFileUploadRemoved="ruAttachEnrollmentFiles_FileRemoved">
                                                                <Localization Select="Upload" />
                                                            </telerik:RadAsyncUpload>
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblExcelInfo" runat="server" Width="450px" font-family="Public Sans" Font-Size="35px" Text="The excel file sheet/tab names must be Employees, Plans and Dependents"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </fieldset>
                                        </td>
                                    </tr>
                                       <tr>
                                        <td>
                                            <fieldset>
                                                <legend style="font-size: 15px">Validate Employee Navigator</legend>
                                                <table>
                                                    <tr>
                                                        <td width="350px">
                                                            <telerik:RadAsyncUpload ID="ruAttachAdhocFiles" runat="server" Width="260px" MaxFileInputsCount="1"
                                                                AllowedFileExtensions=".xls,.xlsx" OnClientValidationFailed="ruAttachAdhocFiles_ValidationFailed"
                                                                OnClientFileUploaded="ruAttachAdhocFiles_FileUploaded" OnClientFileUploadRemoved="ruAttachAdhocFiles_FileRemoved">
                                                                <Localization Select="Upload" />
                                                            </telerik:RadAsyncUpload>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </fieldset>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding-left: 300px">
                                            <telerik:RadButton ID="rbImportEnroll" runat="server" Text="Import Enrollment File" Width="145px">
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
                                                <MasterTableView  AutoGenerateColumns="false" DataKeyNames="enr_req_id, excel_file_name" ClientDataKeyNames="grp_id, grp_num, name, upload_date, status, username, excel_file_name, enr_req_id, error_count" 
                                                    CommandItemDisplay="Top" HeaderStyle-Font-Bold="true" >
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>                                                   
                                                    <CommandItemTemplate>
                                                        <table id="tblWorkQueueItemTemp" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px"></td>
                                                                <td style="white-space: nowrap"></td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkImgClearFilter_OnClientClick(this);" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" OnClientClick="return lnkImgShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick (this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                                            FilterControlWidth="80%" HeaderText="Group Num" CurrentFilterFunction="StartsWith" 
                                                            SortExpression="grp_num" UniqueName="grp_num"
                                                            AutoPostBackOnFilter="true" ReadOnly="True">
                                                            <HeaderStyle Width="150px" />
                                                            <ItemStyle VerticalAlign="Top" Width="150px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column" CurrentFilterFunction="StartsWith" 
                                                            FilterControlWidth="85%" HeaderText="Group Name" SortExpression="name" UniqueName="name"
                                                            AutoPostBackOnFilter="true" ReadOnly="True">
                                                            <HeaderStyle Width="230px" />
                                                            <ItemStyle VerticalAlign="Top" Width="230px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="upload_date" FilterControlAltText="Filter upload_date column" 
                                                            ShowFilterIcon="true" DataType="System.DateTime" HeaderText="Upload Date" DataFormatString="{0:MM-dd-yyyy}"
                                                            FilterDateFormat="MM-dd-yyyy" SortExpression="upload_date" UniqueName="upload_date"
                                                            PickerType="None" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" 
                                                            FilterControlWidth="85%">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridTemplateColumn DataField="status" FilterControlAltText="Filter status column"
                                                            FilterControlWidth="85%" CurrentFilterFunction="StartsWith"  AndCurrentFilterValue="StartsWith" AllowSorting="true" HeaderText="Current Status" 
                                                            SortExpression="status" UniqueName="status"  AutoPostBackOnFilter="true">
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
                                                                 <asp:LinkButton ID="lnkError" runat="server" Width="18px" Height="18px" AutoPostback="false" ForeColor="Red"/>
                                                            </ItemTemplate>
                                                            <HeaderStyle Width="130px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                                            <ItemStyle Width="130px" HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="username" FilterControlAltText="Filter user_name column" CurrentFilterFunction="StartsWith"
                                                            FilterControlWidth="80%" HeaderText="User Name" SortExpression="username" UniqueName="username"
                                                            AutoPostBackOnFilter="true" ReadOnly="True">
                                                            <HeaderStyle Width="120px" />
                                                            <ItemStyle VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="excel_file_name" FilterControlAltText="Filter excel_file_name column" 
                                                            FilterControlWidth="90%" CurrentFilterFunction="StartsWith" AllowSorting="true" HeaderText="Excel File"
                                                            SortExpression="excel_file_name" UniqueName="excel_file_name" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Width="260px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                                                Wrap="False" />
                                                            <ItemStyle Width="260px" HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="enr_req_id" FilterControlAltText="Filter enr_req_id column" CurrentFilterFunction="StartsWith"
                                                            FilterControlWidth="75%" HeaderText="Req ID" SortExpression="enr_req_id" UniqueName="enr_req_id"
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
                    <td align="Left" style="padding-left:180px">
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
                                    <ClientSettings >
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
                                                        <asp:LinkButton ID="lnkErrorClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkErrorClearFilter_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px" align="right">
                                                          <asp:ImageButton ID="ibExportToExcel" runat="server" ToolTip="Export To Excel" ImageUrl="~\Picture\ExportToExcel.gif"
                                                           OnClientClick="return ibExportToExcel_OnClientClick(this)" />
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
                                            <telerik:GridBoundColumn HeaderText="Alert Type" UniqueName="alert_type" DataField="alert_type"
                                                CurrentFilterFunction="StartsWith" AndCurrentFilterValue="StartsWith" FilterControlWidth="45px"  AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="85px" />
                                                <ItemStyle VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Source" UniqueName="source" DataField="source"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="90px" AutoPostBackOnFilter="true">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbSource" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Source").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbSource_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="EMPLOYEES" Value="EMPLOYEES" />
                                                            <telerik:RadComboBoxItem runat="server" Text="PLANS" Value="PLANS" />
                                                            <telerik:RadComboBoxItem runat="server" Text="SYSTEM" Value="SYSTEM" />
                                                            <telerik:RadComboBoxItem runat="server" Text="DEPENDENTS" Value="DEPENDENTS" />
                                                            <telerik:RadComboBoxItem runat="server" Text="EE_NAV" Value="EE_NAV" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbSource" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbSource_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("source", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("source", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="115px" />
                                                <ItemStyle VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Identifier" UniqueName="record_identifier" DataField="record_identifier"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="160px" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="200px" />
                                                <ItemStyle VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Column Name" UniqueName="column_name" DataField="column_name"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="140px" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="180px" />
                                                <ItemStyle VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Column Data" UniqueName="column_data" DataField="column_data"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="140px" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="180px" />
                                                <ItemStyle VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Alert Message" UniqueName="alert_message" DataField="alert_message"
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
                </ContentTemplate>
            </telerik:RadWindow>
             <asp:HiddenField ID="hfGrpID" runat="server" />
             <telerik:RadButton ID="rbHiddenWorkQueueExport" runat="server" Style="display: none;">
             </telerik:RadButton>
             <telerik:RadButton ID="rbHiddenErrorExport" runat="server" Style="display: none;">
             </telerik:RadButton>
            <telerik:RadButton ID="rbHiddenTempFile" runat="server" Style="display: none;">
             </telerik:RadButton>
            <telerik:RadButton ID="rbHiddenTempValidate" runat="server" Style="display: none;">
             </telerik:RadButton>
            <asp:HiddenField ID="hfExcelFile" runat="server" />
            <asp:HiddenField ID="hfReqId" runat="server" />
        </div>
    </form>
</body>
</html>
