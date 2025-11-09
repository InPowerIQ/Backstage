<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ActivityLogs.aspx.vb" Inherits="Admin_ActivityLogs" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style>
        #lblToTimeStamp {
            vertical-align: top !important;
        }

        span#lblFromTimeStamp {
            padding-left: 5px;
        }

        span#lblPortSessionId {
            padding-left: 5px;
        }

        #rgActivityLogs_GridData table tbody tr td:nth-child(9) {
            -ms-word-break: break-all;
            word-break: break-all;
            white-space: break-spaces;
        }

        #rwShowRequest_C_lblDisplayRequest {
            word-break: break-word;
            white-space: break-spaces;
        }

        tr.rgCommandRow span {
            margin: 1px 0 6px -68px;
            position: absolute;
            padding-top: 0;
        }

        input#rgActivityLogs_ctl00_ctl02_ctl00_cbShowActive {
            margin-top: 2px;
            position: absolute;
            margin-left: -17px;
        }

        div#RadWindowWrapper_rwShowMessage{
            top: 0 !important;
            bottom: 180px !important;
            right: 0 !important;
            left: 0 !important;
            margin: auto !important;

        }

        div#RadWindowWrapper_rwShowRequest{
            top: 0 !important;
            bottom: 91px !important;
            right: 0 !important;
            left: 0 !important;
            margin: auto !important;

        }
    </style>
</head>
<body>
    <form id="fmActivityLogs" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmActivityLogs" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpActivityLogs" runat="server">
            </telerik:RadAjaxLoadingPanel>

            <telerik:RadScriptBlock ID="rsbActivityLogs" runat="server">
                <script type="text/javascript">
                    var showAllFlag = 'N';
                    function pageLoad() {
                        $(document).ready(function () {
                            $("input").attr("autocomplete", "off");
                        });
                        if ($find("<%= rgActivityLogs.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgActivityLogs.ClientID %>").get_element(), "lnkActivityLogshowHideFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgActivityLogs.ClientID %>").get_element(), "lnkActivityLogshowHideFilter").click();
                            }
                        }
                        BindEmptyActivityLogs();
                        $find("<%=rgActivityLogs.ClientID %>").get_masterTableView().hideColumn(15);
                    }

                    function rgActivityLogs_OnGridCreated(sender, args) {
                        var browserWinHeight;
                        if (typeof (window.innerWidth) == 'number') {
                            browserWinHeight = window.innerHeight;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }
                        if (sender.get_id() == "rgActivityLogs") {
                            if ($find("<%= rgActivityLogs.ClientID %>") != null) {
                                var rgActivityLogs = $find("<%= rgActivityLogs.ClientID %>");
                                var scrollArea = rgActivityLogs.GridDataDiv;
                                var provdecidedHt = browserWinHeight - 270;
                                if (scrollArea != null) {
                                    var dataHeight = rgActivityLogs.get_masterTableView().get_element().clientHeight;
                                    if (provdecidedHt > dataHeight) {
                                        scrollArea.style.height = dataHeight + 17 + "px";
                                        rgActivityLogs.GridHeaderDiv.style.marginRight = "0px";
                                        rgActivityLogs.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = provdecidedHt + "px";
                                        rgActivityLogs.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                }
                            }
                        }
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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

                    function rcbApplication_OnClientSelectedIndexChanging(sender, args) {
                        document.getElementById("<%=hfApplication.ClientID%>").value = args.get_item().get_value();
                        document.getElementById("<%=hfApp.ClientID%>").value = args.get_item().get_value();
                        var rgActivityLogs = $find("<%=rgActivityLogs.ClientID %>").get_masterTableView();
                        if (args.get_item().get_value() == 'SELFREG') {
                            rgActivityLogs.hideColumn(14);
                            rgActivityLogs.showColumn(15);
                        }
                        else {
                            rgActivityLogs.showColumn(14);
                             rgActivityLogs.hideColumn(15);
                        }
                        BindEmptyActivityLogs();
                    }

                    function rbGetRecord_OnClientClicked(sender, args) {
                        ValidatorEnable(document.getElementById("<%= rfvFromTimeStamp.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvToTimeStamp.ClientID %>"), false);

                        if ($find("<%= rdtpDateFrom.ClientID %>").get_selectedDate() != null || $find("<%= rdtpDateTo.ClientID %>").get_selectedDate() != null) {
                            ValidatorEnable(document.getElementById("<%= rfvFromTimeStamp.ClientID %>"), true);
                            ValidatorEnable(document.getElementById("<%= rfvToTimeStamp.ClientID %>"), true);
                        }

                        if (!Page_ClientValidate("vgActivityLog")) {
                            args.set_cancel(true);
                            return false;
                        }

                        if ($find("<%= rcbApplication.ClientID %>").get_value() != '' && ($find("<%= rdtpDateFrom.ClientID %>").get_selectedDate() == null || $find("<%= rdtpDateTo.ClientID %>").get_selectedDate() == null) && ($find("<%= rtbActivityLog.ClientID %>").get_value() == '') && ($find("<%= rtbPortSessionID.ClientID %>").get_value() == '')) {
                            alert("Please enter ErrorlogID or From Timestamp and To Timestamp or PortsessionID.");
                            return false;
                        }

                        if ($find("<%= rtbActivityLog.ClientID %>").get_value() != '') {
                            if ($find("<%= rdtpDateFrom.ClientID %>").get_selectedDate() != null || $find("<%= rdtpDateTo.ClientID %>").get_selectedDate() != null || $find("<%= rtbPortSessionID.ClientID %>").get_value() != '') {
                                alert("Please enter ErrorlogID or From Timestamp and To Timestamp or PortsessionID.");
                                return false;
                            }
                        }
                        if ($find("<%= rdtpDateFrom.ClientID %>").get_selectedDate() != null || $find("<%= rdtpDateTo.ClientID %>").get_selectedDate() != null) {
                            if ($find("<%= rtbActivityLog.ClientID %>").get_value() != '' || $find("<%= rtbPortSessionID.ClientID %>").get_value() != '') {
                                 alert("Please enter ErrorlogID or From Timestamp and To Timestamp or PortsessionID.");
                                 return false;
                             }
                        }

                        if ($find("<%= rtbPortSessionID.ClientID %>").get_value() != '') {
                            if ($find("<%= rtbActivityLog.ClientID %>").get_value() != '' || $find("<%= rdtpDateFrom.ClientID %>").get_selectedDate() != null || $find("<%= rdtpDateTo.ClientID %>").get_selectedDate() != null) {
                                alert("Please enter ErrorlogID or From Timestamp and To Timestamp or PortsessionID.");
                                return false;
                            }
                        }
                        BindActivityLogs();
                    }

                    function BindActivityLogs() {
                        var errorLogId = $find("<%= rtbActivityLog.ClientID %>").get_value()
                        var appName = $find("<%= rcbApplication.ClientID %>").get_value()
                        var PortSessionID = document.getElementById("<%= rtbPortSessionID.ClientID%>").value;
                        var rdtpDateFrom = $find("<%= rdtpDateFrom.ClientID %>").get_selectedDate();
                        var rdtpDateTo = $find("<%= rdtpDateTo.ClientID %>").get_selectedDate();
                        if (rdtpDateFrom != null && rdtpDateTo != null) {
                            var rdtpDateFrom = $find("<%= rdtpDateFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy HH:mm:ss");
                            var rdtpDateTo = $find("<%= rdtpDateTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy HH:mm:ss");
                        }
                        var rgActivityLogs = $find("<%=rgActivityLogs.ClientID %>").get_masterTableView();
                        $find("<%= ralpActivityLogs.ClientID %>").show("<%= tblActivityLogs.ClientID %>");
                        PageMethods.GetActivityLogs(errorLogId, appName, PortSessionID, rdtpDateFrom, rdtpDateTo, showAllFlag, rgActivityLogs.get_currentPageIndex(), rgActivityLogs.get_pageSize(), rgActivityLogs.get_sortExpressions().toString(), rgActivityLogs.get_filterExpressions().toList(), GetActivityLogsSuccess, GetActivityLogsFailure);
                        if (PortSessionID != "" && appName == "" && rdtpDateFrom == null) {
                            PageMethods.GetActivityLogs(errorLogId, appName, PortSessionID, rdtpDateFrom, rdtpDateTo, showAllFlag, rgActivityLogs.get_currentPageIndex(), rgActivityLogs.get_pageSize(), rgActivityLogs.get_sortExpressions().toString(), rgActivityLogs.get_filterExpressions().toList(), GetActivityLogsSuccess, GetActivityLogsFailure);
                        }
                        return false;
                    }

                     function GetActivityLogsSuccess(result) {
                        var rgActivityLogs = $find("<%=rgActivityLogs.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {

                                rgActivityLogs.set_virtualItemCount(result[0].RowCount);
                                rgActivityLogs.set_dataSource(result);
                                rgActivityLogs.clearSelectedItems();
                                rgActivityLogs.dataBind();
                                rgActivityLogs.get_dataItems()[0].set_selected(true);
                                rgActivityLogs_OnGridCreated($find("<%= rgActivityLogs.ClientID%>"), '');
                                document.getElementById("<%=hfApplication.ClientID%>").value = "";
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyActivityLogs();
                        }
                         
                        $find("<%= ralpActivityLogs.ClientID %>").hide("<%= tblActivityLogs.ClientID %>");
                        return false;
                    }

                    function GetActivityLogsFailure(result) {
                        $find("<%= ralpActivityLogs.ClientID%>").hide("<%= tblActivityLogs.ClientID%>");
                        alert(result.get_message());
                        return false;
                    }

                    function BindEmptyActivityLogs() {
                        var rgActivityLogs = $find("<%= rgActivityLogs.ClientID%>").get_masterTableView();
                        rgActivityLogs.set_virtualItemCount(0);
                        rgActivityLogs.set_dataSource(new Array());
                        rgActivityLogs.dataBind();
                        $find("<%= rgActivityLogs.ClientID %>").GridDataDiv.style.height = "40px";
                        return false;
                    }

                    function rgActivityLogs_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || (args.get_commandName() == "Filter" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page")) {
                            BindActivityLogs();
                            args.set_cancel(true);
                        }
                    }



                    function lnkActivityClearFilter_OnClientClick() {
                        clearFilterActivityLogs();
                        return false;
                    }

                    function clearFilterActivityLogs(sender) {
                        var rgActivityLogs = $find("<%= rgActivityLogs.ClientID %>");
                        var filterRow = $telerik.$(rgActivityLogs.get_element()).find(".rgFilterRow");
                        var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                        var name = $telerik.findElement(filterRow[0], "name");
                        var pty_name = $telerik.findElement(filterRow[0], "pty_name");
                        var stu_name = $telerik.findElement(filterRow[0], "stu_name");
                        var act_log_id = $telerik.findElement(filterRow[0], "act_log_id");
                        var port_session_id = $telerik.findElement(filterRow[0], "port_session_id");
                        var grp_id = $telerik.findElement(filterRow[0], "grp_id");
                        var pty_id = $telerik.findElement(filterRow[0], "pty_id");
                        var self_reg_inv_hdr_id = $telerik.findElement(filterRow[0], "self_reg_inv_hdr_id");
                        var grp_ins_id = $telerik.findElement(filterRow[0], "grp_ins_id");
                        var stu_id = $telerik.findElement(filterRow[0], "stu_id");
                        var status_code = $telerik.findElement(filterRow[0], "status_code");
                        //var access_time = $telerik.findElement(filterRow[0], "access_time");
                        var from_access_time = $telerik.findControl(filterRow[0], "RDIPFaccess_time");
                        var to_access_time = $telerik.findControl(filterRow[0], "RDIPF2access_time");
                        var url_path = $telerik.findElement(filterRow[0], "url_path");
                        var request = $telerik.findElement(filterRow[0], "request");
                        var error_message = $telerik.findElement(filterRow[0], "error_message");
                        var username = $telerik.findElement(filterRow[0], "username");
                        var user_pty_name = $telerik.findElement(filterRow[0], "user_pty_name");
                        rgActivityLogs.get_masterTableView().get_filterExpressions().clear();
                        if (grp_num != '' || name != '' || pty_name != '' || stu_name != '' || act_log_id.value != '' || port_session_id.value != '' || grp_id.value != '' || pty_id.value != '' || self_reg_inv_hdr_id != '' || grp_ins_id.value != '' || stu_id.value != '' || status_code.value != '' || url_path.value != '' || from_access_time.value != '' ||to_access_time.value != '' || request.value != "" || error_message.value != '' || username.value != '' || user_pty_name.value != '') {
                            BindActivityLogs();
                        }

                        grp_num.value = "";
                        name.value = "";
                        pty_name.value = "";
                        stu_name.value = "";
                        act_log_id.value = "";
                        port_session_id.value = "";
                        grp_id.value = "";
                        pty_id.value = "";
                        self_reg_inv_hdr_id.value = "";
                        grp_ins_id.value = "";
                        stu_id.value = "";
                        status_code.value = "";
                        from_access_time.clear();
                        to_access_time.clear();
                        //access_time.value = "";
                        url_path.value = "";
                        request.value = "";
                        error_message.value = "";
                        username.value = "";
                        user_pty_name.value = "";
                        return false;
                    }

                    function lnkActivityLogshowHideFilter_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgActivityLogs.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgActivityLogs.ClientID%>").get_element(), "lnkActivityClearFilter").style.display = "";

                        }
                        else {
                            $find("<%=rgActivityLogs.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%=rgActivityLogs.ClientID%>").get_element(), "lnkActivityClearFilter").style.display = "none";
                            clearFilterActivityLogs();
                        }
                        return false;
                    }



                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function CheckBox_OnKeyDown(sender, args) {
                        return !((args.keyCode == 10) || (args.keyCode == 13) || (args.keyCode == 8));
                    }

                    function imgActivityLogRefresh_OnClientClick(sender, args) {
                        BindActivityLogs();
                        return false;
                    }


                    function rgActivityLogs_OnRowDataBound(sender, args) {
                        var errorMessage;
                        var lblerrorMessage = args.get_item().findElement("lblDisplayMessage");
                        var lblRequest = args.get_item().findElement("lblRequest");
                        errorMessage = args.get_dataItem()["error_message"];
                        request = args.get_dataItem()["request"];
                        var portSessionRec = args.get_dataItem()["port_session_id"];
                        if (portSessionRec != null) {
                            args.get_item().findElement("lnkDecReq").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                        }
                        if (errorMessage != null) {
                            if (errorMessage.length > 40) {
                                lblerrorMessage.innerHTML = errorMessage.substring(0, 40);
                                args.get_item().findElement("lnkViewMessage").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                                args.get_item().findElement("lnkViewMessage").style.visibility = "visible";
                            }
                            else {
                                lblerrorMessage.innerHTML = args.get_dataItem()["error_message"];
                                args.get_item().findElement("lnkViewMessage").style.visibility = "hidden";
                            }
                        }
                        if (request != null) {
                            if (request.length > 40) {
                                lblRequest.innerHTML = request.substring(0, 40);
                                args.get_item().findElement("lnkRequest").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                                args.get_item().findElement("lnkRequest").style.visibility = "visible";
                            }
                            else {
                                lblRequest.innerHTML = args.get_dataItem()["request"];
                                args.get_item().findElement("lnkRequest").style.visibility = "hidden";
                            }
                        }
                        if (errorMessage == null) {
                            args.get_item().findElement("lnkViewMessage").style.visibility = "hidden";
                            lblerrorMessage.innerHTML = "";
                        }
                        if (request == null) {
                            args.get_item().findElement("lnkRequest").style.visibility = "hidden";
                            lblRequest.innerHTML = "";
                        }

                    }

                    function lnkViewMessage_OnClientClick(sender) {
                        var rgActivityLogs = $find("<%= rgActivityLogs.ClientID%>");
                        rgActivityLogs.get_masterTableView().clearSelectedItems();
                        rgActivityLogs.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                        var errorMessage = rgActivityLogs.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].get_dataItem()["error_message"];
                        document.getElementById("rwShowMessage_C_lblMessage").innerHTML = errorMessage;
                         $find("<%=rwShowMessage.ClientID %>").show();
                        $find("<%=rwShowMessage.ClientID%>").center();
                        $find("<%= rwShowMessage.ClientID %>").set_width(document.getElementById("<%= tblDispMessage.ClientID %>").clientWidth + 20);
                        return false;
                    }


                   function lnkRequest_OnClientClick(sender) {
                        var rgActivityLogs = $find("<%= rgActivityLogs.ClientID%>");
                        rgActivityLogs.get_masterTableView().clearSelectedItems();
                        rgActivityLogs.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                        var request = rgActivityLogs.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].get_dataItem()["request"];
                        document.getElementById("rwShowRequest_C_lblDisplayRequest").innerHTML = request;
                        $find("<%=rwShowRequest.ClientID %>").show();
                        $find("<%=rwShowRequest.ClientID%>").center();
                        $find("<%= rwShowRequest.ClientID %>").set_width(document.getElementById("<%= tblRequest.ClientID %>").clientWidth + 20);
                        return false;
                    }

                    function cbShowActive_onclick(sender, args) {
                        if (sender.checked == true) {
                            showAllFlag = 'Y';
                        }
                        else {
                            showAllFlag = 'N';
                        }
                        BindActivityLogs();
                    }

                    function rdtpDateFrom_OnBlur() {
                        ValidatorEnable(document.getElementById("<%= rfvFromTimeStamp.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvToTimeStamp.ClientID %>"), false);
                    }

                    function rdtpDateTo_OnBlur() {
                        ValidatorEnable(document.getElementById("<%= rfvFromTimeStamp.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvToTimeStamp.ClientID %>"), false);
                    }

                    function rwShowMessage_OnClientActivate(sender, args) {
                        sender.center();
                        return false;
                    }
                    
                    //Decrypt the ID values
                    function lnkDecReq_OnClientClick(sender, args) {
                        $find("<%= rtbEncryptedInputID.ClientID %>").set_value("");
                        document.getElementById("<%= trDecryptedOutput.ClientID %>").style.display = "none";
                        var rgActivityLogs = $find("<%= rgActivityLogs.ClientID%>");
                        rgActivityLogs.get_masterTableView().clearSelectedItems();
                        rgActivityLogs.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                        document.getElementById("<%=hfPortSessID.ClientID%>").value = "";                       
                        $find("<%=rwDecryptID.ClientID %>").show();
                        $find("<%=rwDecryptID.ClientID%>").center();
                        return false;
                        args.set_cancel(true);
                    }
                    function rbDecrypt_OnClientClicked(sender) {                        
                        document.getElementById("<%= trDecryptedOutput.ClientID %>").style.display = "none";
                        var inputStr = $find("<%= rtbEncryptedInputID.ClientID %>").get_value();
                        if (inputStr) {
                            inputStr = inputStr.toString().trim();
                        }
                        else {
                            alert("Please enter Encrypted ID");
                            return false;
                        }
                        var gridActLogs = $find("<%= rgActivityLogs.ClientID %>").get_masterTableView();
                        var SelectedCount = gridActLogs.get_selectedItems().length;
                        var SelId = "";
                        if (SelectedCount == 1) {
                              SelId = gridActLogs.get_selectedItems()[0].getDataKeyValue("port_session_id");                            
                        } 
                        var applName = $find("<%= rcbApplication.ClientID %>").get_value();
                        $find("<%= ralpActivityLogs.ClientID %>").show("<%= tblActivityLogs.ClientID %>");
                        PageMethods.GetDecryptedID(applName, SelId, inputStr, GetDecryptionSuccess, GetDecryptionFailure);                        
                        return false;     
                    }
                    function GetDecryptionSuccess(result) {
                        if (result.length > 0) {
                            if (result.split("|")[0] == "SUCCESS") {
                                document.getElementById("<%= trDecryptedOutput.ClientID %>").style.display = "";
                                document.getElementById("rwDecryptID_C_lblDecIDVal").innerHTML = "Decrypted ID : " + result.split("|")[1];
                            }
                            else {
                                alert(result.split("|")[1] + "Problem in decryption.  Please try using the appropriate encrypted ID.");
                            }
                        }
                        else {
                            alert("Problem in decryption.  Please try using the appropriate encrypted ID.")
                        }                         
                        $find("<%= ralpActivityLogs.ClientID %>").hide("<%= tblActivityLogs.ClientID %>");
                        return false;
                    }
                     function GetDecryptionFailure(result) {
                         $find("<%= ralpActivityLogs.ClientID %>").hide("<%= tblActivityLogs.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }
                    //
                </script>
            </telerik:RadScriptBlock>

            <table id="tblApplication" runat="server" width="100%" style="table-layout: fixed; border-collapse: collapse">
                <tr>
                    <td id="tdlblApplication" style="width: 40px; padding-top: 5px; vertical-align: top; padding-bottom: 12px">
                        <asp:Label ID="lblApplication" runat="server" SkinID="NoBold" Text="Application:"></asp:Label>
                    </td>
                    <td style="width: 119px">
                        <telerik:RadComboBox ID="rcbApplication" runat="server" TabIndex="2" MarkFirstMatch="true" AppendDataBoundItems="true"
                            OnClientKeyPressing="OnClientKeyPressing" ClientEvents-OnKeyPress="RestrictEnterKey" EmptyMessage=" " Width="200px" 
                            OnClientSelectedIndexChanging="rcbApplication_OnClientSelectedIndexChanging" >
                            <Items>
                                <telerik:RadComboBoxItem Text="CORP" Value="BOCORP" Selected="true" />
                                <telerik:RadComboBoxItem Text="EMPLOYEE" Value="BOEMPLOYEE" />
                                <telerik:RadComboBoxItem Text="ADS" Value="BOADS" />
                                <telerik:RadComboBoxItem Text="PM" Value="BOPM" />
                                <telerik:RadComboBoxItem Text="COUNSEL" Value="BOCOUNSEL" />
                                <telerik:RadComboBoxItem Text="STUDENT" Value="BOSTUDENT" />
                                <telerik:RadComboBoxItem Text="PARENT" Value="BOPARENT" />
                                <telerik:RadComboBoxItem Text="SELFREGISTRATION" Value="SELFREG" />
                            </Items>
                        </telerik:RadComboBox>
                    </td>
                    <td style="width: 52px"></td>
                    <td style="width: 100px"></td>
                    <td style="width: 44px"></td>
                    <td style="width: 98px"></td>
                    <td style="width: 44px"></td>
                    <td style="width: 266px"></td>
                </tr>
                <tr style="height: 50px; border-top: 1pt solid #1c191987; border-bottom: 1pt solid #1c191987">

                    <td style="width: 70px; padding-top: 12px; vertical-align: top">
                        <asp:Label ID="lblActivityLog" runat="server" SkinID="NoBold" Text="Error Log ID:"></asp:Label>
                    </td>
                    <td style="width: 230px;padding-bottom:4px;">
                        <telerik:RadTextBox ID="rtbActivityLog" runat="server" Width="200px" TabIndex="4" MaxLength="60"
                            Style="text-transform: uppercase" >
                        </telerik:RadTextBox>
                    </td>
                    <td style="width: 15px; padding-top: 9px; vertical-align: top; border-left: thin solid #858585">

                        <asp:Label ID="lblFromTimeStamp" runat="server" SkinID="NoBold" Text="From Timestamp:"></asp:Label>
                    </td>
                    <td style="width: 35px;padding-top: 11px; vertical-align: top !important;">
                        <telerik:RadDateTimePicker ID="rdtpDateFrom" runat="server" Width="180px">
                            <DateInput ID="diDateFrom" runat="server" DateFormat="MM-dd-yyyy HH:mm:ss" ClientEvents-OnBlur="rdtpDateFrom_OnBlur">
                            </DateInput>
                        </telerik:RadDateTimePicker>
                       
                        <asp:RequiredFieldValidator ID="rfvFromTimeStamp" runat="server" ControlToValidate="rdtpDateFrom" Display="Dynamic"
                            ErrorMessage="Please select FromTime" ForeColor="Red" ValidationGroup="vgActivityLog"></asp:RequiredFieldValidator>
                    </td>
                    <td style="padding-left: 3px; padding-top: 14px; vertical-align: top">
                        <asp:Label ID="lblToTimeStamp" runat="server"  SkinID="NoBold" Text="To Timestamp:"></asp:Label>
                    </td>
                    <td style="width: 35px;padding-top: 12px; vertical-align: top !important;">
                        <telerik:RadDateTimePicker ID="rdtpDateTo" runat="server" Width="180px">
                            <DateInput ID="diDateTo" runat="server" DateFormat="MM-dd-yyyy HH:mm:ss" ClientEvents-OnBlur="rdtpDateTo_OnBlur">
                            </DateInput>
                        </telerik:RadDateTimePicker>
                        <asp:RequiredFieldValidator ID="rfvToTimeStamp" runat="server" ControlToValidate="rdtpDateTo" Display="Dynamic"
                            ErrorMessage="Please select ToTime" ForeColor="Red" ValidationGroup="vgActivityLog"></asp:RequiredFieldValidator>
                    </td>
                    <td style="width: 13px; border-left: thin solid #858585; padding-top: 11px;vertical-align:top">
                        <asp:Label ID="lblPortSessionId" runat="server" SkinID="NoBold" Text="Port Session ID:"></asp:Label>
                    </td>
                    <td style="width: 36px;padding-bottom:2px;">
                        <telerik:RadTextBox ID="rtbPortSessionID" runat="server" Width="200px" TabIndex="4" MaxLength="60">
                        </telerik:RadTextBox>

                    </td>
                </tr>
                <tr>
                    <td></td>
                    <td></td>
                    <td></td>
                </tr>
                <tr>
                    <td></td>
                    <td style="padding-top: 10px"></td>
                    <td></td>
                    <td></td>
                    <td style="padding-top: 10px">
                        <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Record" Width="100px" OnClientClicked="rbGetRecord_OnClientClicked" AutoPostBack="false">
                        </telerik:RadButton>
                    </td>
                    <td style="padding-top: 10px"></td>
                </tr>
            </table>
            <table id="tblActivityLogs" runat="server">
                <tr>
                    <td colspan="3">
                        <telerik:RadGrid ID="rgActivityLogs" runat="server" AutoGenerateColumns="false" Width="1530px"
                            AllowFilteringByColumn="true" AllowSorting="true" PageSize="50" AllowPaging="true" OnItemCreated="rgActivityLogs_ItemCreated" >
                            <PagerStyle AlwaysVisible="true" />
                            <ClientSettings>
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true"  UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="1" />
                                <ClientEvents OnGridCreated="rgActivityLogs_OnGridCreated" OnCommand="rgActivityLogs_OnCommand" 
                                    OnRowDataBound="rgActivityLogs_OnRowDataBound" />
                            </ClientSettings>
                            <MasterTableView CommandItemDisplay="Top" AllowFilteringByColumn="true" AutoGenerateColumns="false" AllowMultiColumnSorting="true" TableLayout="Fixed"
                                ClientDataKeyNames="act_log_id,port_session_id,grp_id,pty_id,grp_ins_id,stu_id,status_code,url_path,access_time,error_message" DataKeyNames="act_log_id,port_session_id,grp_id,pty_id,grp_ins_id,stu_id,status_code,url_path,access_time,error_message">
                                <NoRecordsTemplate>
                                    <div align="center" style="width: 1536px">
                                        No Records to display
                                    </div>
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table width="100%" runat="server">
                                        <tr>

                                            <td align="left" style="white-space: nowrap; vertical-align: top; width: 250px; padding-left: 70px">
                                                <asp:Label ID="lblAddActivityLogs" runat="server" Text="Activity Logs"></asp:Label>
                                            </td>
                                            <td align="right" style="white-space: nowrap; vertical-align: top" colspan="3">
                                                <asp:CheckBox ID="cbShowActive" runat="server" Text="Show All?" Style="vertical-align: top"
                                                    AutoPostBack="false" onclick="return cbShowActive_onclick(this);" />
                                                <asp:LinkButton ID="lnkActivityClearFilter" runat="server" Text="Clear Filter" Visible="true" CausesValidation="false" Enabled="true" CommandName="ClearFilter" Style="vertical-align: top"
                                                    OnClientClick="return lnkActivityClearFilter_OnClientClick(this);" >
                                                </asp:LinkButton>
                                                <asp:LinkButton ID="lnkActivityLogshowHideFilter" runat="server" Text="Hide Filter" Style="vertical-align: top" OnClientClick="return lnkActivityLogshowHideFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                                <asp:ImageButton ID="imgActivityLogRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" OnClientClick="return imgActivityLogRefresh_OnClientClick(this);"
                                                    Width="18px" Height="18px" ToolTip="Refresh" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                  <%--  <telerik:GridDateTimeColumn DataField="access_time" HeaderText="Access Time" DataFormatString="{0:MM-dd-yyyy HH:mm:ss}"
                                        FilterControlWidth="85%" HeaderStyle-Width="170px" DataType="System.DateTime"  CurrentFilterFunction="EqualTo" 
                                        ReadOnly="true" PickerType="None" FilterDateFormat="MM-dd-yyyy HH:mm:ss" SortExpression="access_time"  
                                        UniqueName="access_time" AutoPostBackOnFilter="true" FilterControlAltText="Filter access_time column"
                                        ItemStyle-HorizontalAlign="Center" >
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="190px"
                                            Wrap="False" />
                                        <ItemStyle Wrap="False" Width="190px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridDateTimeColumn>--%>
                                      <telerik:GridTemplateColumn HeaderText=""  AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right">
                                                        <ItemTemplate>
                                                            <asp:LinkButton ID="lnkDecReq" runat="server" ForeColor="Blue" Text="Decrypt" OnClientClick="return lnkDecReq_OnClientClick(this);"></asp:LinkButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                      </telerik:GridTemplateColumn>
                                     <telerik:GridDateTimeColumn DataField="access_time" HeaderText="Access Time"
                                                                DataFormatString="{0:MM-dd-yyyy HH:mm:ss}" HeaderStyle-Width="400px"
                                                                DataType="System.DateTime"  SortExpression="access_time" 
                                                                FilterDateFormat="MM-dd-yyyy HH:mm:ss" UniqueName="access_time" ItemStyle-HorizontalAlign="Center"
                                                                ItemStyle-VerticalAlign="Top" ItemStyle-Width="400px" HeaderStyle-HorizontalAlign="Center"
                                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" CurrentFilterFunction="Between"
                                                                AndCurrentFilterFunction="Between" AutoPostBackOnFilter="true" EnableRangeFiltering="true">
                                                            </telerik:GridDateTimeColumn>
                                    <telerik:GridTemplateColumn AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith"
                                        DataField="error_message" FilterControlAltText="Filter DISPLAY_MESSAGE column"
                                        HeaderText="Error Message" SortExpression="error_message" UniqueName="error_message"
                                        AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlWidth="85%">
                                        <ItemTemplate>
                                            <asp:Label ID="lblDisplayMessage" runat="server" SkinID="NoBold" Text='<%# Eval("error_message") %>'></asp:Label>
                                            <asp:LinkButton ID="lnkViewMessage" runat="server" Text="..."
                                                ForeColor="Blue" OnClientClick="return lnkViewMessage_OnClientClick(this);"
                                                Font-Bold="true"></asp:LinkButton>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="Request" DataField="request" UniqueName="request" SortExpression="request"
                                        CurrentFilterFunction="Contains" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right"
                                        FilterControlWidth="80%">
                                        <ItemTemplate>
                                            <asp:Label ID="lblRequest" runat="server" SkinID="NoBold" Text='<%# Bind("request") %>'></asp:Label>
                                            <asp:LinkButton ID="lnkRequest" runat="server" ForeColor="Blue" Text="..." OnClientClick="return lnkRequest_OnClientClick(this);"></asp:LinkButton>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="300px" />
                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" Width="300px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn HeaderText="URL Path" DataField="url_path" UniqueName="url_path" SortExpression="url_path"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="350px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="350px" />
                                    </telerik:GridBoundColumn>
                                     <telerik:GridBoundColumn HeaderText="Status Code" DataField="status_code" UniqueName="status_code" SortExpression="status_code"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right"
                                        FilterControlWidth="60%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="75px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="75px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="UserID" DataField="username" UniqueName="username" SortExpression="username"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Username" DataField="user_pty_name" UniqueName="user_pty_name" SortExpression="user_pty_name"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                    </telerik:GridBoundColumn>
                                     <telerik:GridBoundColumn HeaderText="Group Num" UniqueName="grp_num" SortExpression="grp_num" DataField="grp_num"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Name" UniqueName="name" SortExpression="name" DataField="name"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="85%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="200px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="200px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Party Name" UniqueName="pty_name" SortExpression="pty_name" DataField="pty_name"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Student Name" UniqueName="stu_name" SortExpression="stu_name" DataField="stu_name"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="ActLogID" DataField="act_log_id" UniqueName="act_log_id" SortExpression="act_log_id"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="PortSessionID" DataField="port_session_id" UniqueName="port_session_id" SortExpression="port_session_id"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="GrpID" DataField="grp_id" UniqueName="grp_id" SortExpression="grp_id"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="PtyID" DataField="pty_id" UniqueName="pty_id" SortExpression="pty_id"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="SelfReg HeaderID" DataField="self_reg_inv_hdr_id" UniqueName="self_reg_inv_hdr_id" SortExpression="self_reg_inv_hdr_id"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Font-Bold="true" Width="100px"  />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="GrpInsID" DataField="grp_ins_id" UniqueName="grp_ins_id" SortExpression="grp_ins_id"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="StuID" DataField="stu_id" UniqueName="stu_id" SortExpression="stu_id"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwShowMessage" runat="server" VisibleStatusbar="false" Title="Error Message"
                            KeepInScreenBounds="true" Behaviors="Close,Move" Modal="true" >
                            <ContentTemplate>
                                <table id="tblDispMessage" runat="server" width="800px">
                                    <tr>
                                        <td runat="server" style="padding: 10px">
                                            <asp:Label ID="lblMessage" runat="server" SkinID="NoBold"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwShowRequest" runat="server" VisibleStatusbar="false" Title="Request"
                            KeepInScreenBounds="true" Behaviors="Close,Move" Modal="true">
                            <ContentTemplate>
                                <table id="tblRequest" runat="server" width="800px">
                                    <tr>
                                        <td runat="server" style="padding: 10px">
                                            <asp:Label ID="lblDisplayRequest" runat="server" SkinID="NoBold"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
                <tr>
                    <td>
                         <telerik:RadWindow ID="rwDecryptID" runat="server" Title="" Width="600px"
                            Modal="true" Height="200px" VisibleStatusbar="false" Behaviors="Close,Resize,Move">
                            <ContentTemplate>
                                <table id="tblDecrypt" runat="server" style="width:100%">
                                    <tr>
                                        <td align="center" valign="center" style="padding-top: 15px;padding-left:10px">
                                            <asp:Label ID="lblDecr" runat="server" SkinID="NoBold">Encrypted ID :</asp:Label>
                                        </td>
                                        <td align="center" valign="center" style="padding-top: 15px; padding-right: 15px;">
                                            <telerik:RadTextBox ID="rtbEncryptedInputID" ReadOnly="false" runat="server" Width="450px" 
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                         <td colspan="8" align="center" style="padding-top:15px;">
                                            <telerik:RadButton ID="rbDecrypt" runat="server" Text="Decrypt" Width="100px" OnClientClicked="rbDecrypt_OnClientClicked" AutoPostBack="false">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr id="trDecryptedOutput" runat="server" style="display:none">
                                       <td colspan="8" align="center" style="padding-top:15px;">
                                            <asp:Label ID="lblDecIDVal" runat="server" Font-Bold="True"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfApplication" runat="server" />
            <asp:HiddenField ID="hfApp" runat="server" />
            <asp:HiddenField ID="hfPortSessID" runat="server" />
        </div>
    </form>
</body>
</html>
