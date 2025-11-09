<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucKAMSClients.ascx.vb" EnableViewState="true"  Inherits="Tools_ucKAMSClients" %>
<%@ Register Src="~/Tools/ucKAMSInsurance.ascx" TagName="ucKAMSInsurance" TagPrefix="UC" %> 
<%@ Register Src="~/Tools/ucKAMSInjury.ascx" TagName="ucKAMSInjury" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucICDGem.ascx" TagName="ucICDGem" TagPrefix="UC" %>
<telerik:RadAjaxLoadingPanel ID="ralpKAMSClient" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbSelectStudent" runat="server">
    <script type="text/javascript">   
        
        function ucKAMSQueueClientBind() {
            document.getElementById("<%= btnFire.ClientID%>").click();
        }

        function rbMore1_Click(sender, args) {
            $find("<%= ralpKAMSClient.ClientID%>").show("<%= tblKAMSClient.ClientID%>");
            if (document.getElementById("<%= trDx5to6.ClientID %>").style.display == "") {
                document.getElementById("<%= trDx9to10.ClientID %>").style.display = "";
                document.getElementById("<%= trDx11to12.ClientID %>").style.display = "";
                $find("<%= rbmore1.ClientID %>").set_visible(false);
            }
            else {
                document.getElementById("<%= trDx5to6.ClientID %>").style.display = "";
                document.getElementById("<%= trDx7to8.ClientID %>").style.display = "";
            }
            if ($find("<%= rcbDiagnosis5.ClientID %>") != null && $find("<%= rcbDiagnosis4.ClientID %>").get_value() != "") {
                $find("<%= rcbDiagnosis5.ClientID %>").enable();
            }

            if ($find("<%= rcbDiagnosis9.ClientID %>") != null && $find("<%= rcbDiagnosis8.ClientID %>").get_value() != "") {
                $find("<%= rcbDiagnosis9.ClientID %>").enable();
            }
            $find("<%= ralpKAMSClient.ClientID%>").hide("<%= tblKAMSClient.ClientID%>");
        }

        function rbComplete_OnClientClicked() {
            $find("<%= ralpKAMSClient.ClientID%>").show("<%= tblKAMSClient.ClientID%>");
            if ((document.getElementById("<%= hfTrmtId.ClientID %>").value != "") && $find("<%=rgBilling.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                wsPMSystem.getCompleteStatus(document.getElementById("<%= hfKamsId.ClientID %>").value, CompleteSuccess, CompleteFailure);
            }
            else {
                alert("Please enter Diagnosis code and Procedure code to complete the billing.")
            }
            return false;
        }

        function CompleteFailure(result) {
            $find("<%= ralpKAMSClient.ClientID%>").hide("<%= tblKAMSClient.ClientID%>");
            alert(result.get_message());
        }

        function CompleteSuccess(Result) {
            $find("<%= ralpKAMSClient.ClientID%>").hide("<%= tblKAMSClient.ClientID%>");
            if (Result == "SUCCESS") {               
                $find("<%= rwKAMSQueue.ClientID%>").close();
                ucKAMSClientBind();
            }
            else {
                alert(Result);
            }
        }

        function rwKAMSQueue_OnClientShow(sender, args) {
            $find("<%= rwKAMSQueue.ClientID%>").set_title("Clients for " + document.getElementById("<%= hfStudentName.ClientID %>").value);
            $find("<%= rcbSupervising.ClientID%>").requestItems();
            $find("<%= rcbDiagnosis1.ClientID%>").requestItems();
        }

        //------------------Diagnosis Codes---------------------------//
        var primaryflag = "N";
        var alertFlag = "YES";
        var dxCodeReq = "";
        var rcbDiagnosis1, rcbDiagnosis2, rcbDiagnosis3, rcbDiagnosis4, rcbDiagnosis5, rcbDiagnosis6, rcbDiagnosis7, rcbDiagnosis8, rcbDiagnosis9, rcbDiagnosis10, rcbDiagnosis11, rcbDiagnosis12;

        //To search primary diagnosis from main level table on button click
        function imgSearchDx_OnClientClick(dropDownID) {
            rcbDx = $find(dropDownID);
            if (rcbDx.get_text() == "" || rcbDx.get_text() == "Select") {
                alert("Please type diagnosis code or description");
            }
            else {
                rcbDx.get_attributes().setAttribute("dxMode", "d");
                dxCodeReq = "btnSelect";
                rcbDx.showDropDown();
            }
            return false;
        }

        //enable disable diagnosis codes combo boxes based on previous combo box values
        function Diagnosis_OnClientLoad(sender, args) {
            sender.get_attributes().setAttribute("dxMode", "f");
        }

        function rcbDx_OnClientItemsRequesting(sender, args) {
            args.get_context()["hc_id"] = document.getElementById("<%= hfHcId.ClientID %>").value;
            args.get_context()["Combo"] = sender.get_attributes().getAttribute("dxMode");
            args.get_context()["Type"] = document.getElementById("<%= hfICDType.ClientID %>").value;

            if (dxCodeReq != "btnSelect") {

                if (primaryflag == "Y") {
                    args.get_context()["Text"] = "Select";
                    primaryflag = "N";
                }

                else {
                    args.get_context()["Text"] = sender.get_text();
                }

            }
            else {
                args.get_context()["Text"] = sender.get_text();
            }
            if (sender.get_attributes().getAttribute("dxMode") == "d" && sender.get_text().length == 0) {
                args.set_cancel(true);
            }

        }

        function rcb_OnClientItemsRequested(sender, args) {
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
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("err_msg"));
                            sender.get_items().clear();
                            return false;
                        }
                    }
                }
            }
        }

        function rcbDx_OnClientItemsRequested(sender, args) {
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
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("err_msg"));
                            sender.get_items().clear();
                            return false;
                        }
                    }
                }
            }
            dxCodeReq = "";
        }

        function rcbDx_OnClientDropDownOpening(sender, args) {
            if (sender.get_attributes().getAttribute("dxMode") != "d") {
                primaryflag = "Y";
            }
            sender.requestItems();
        }

        //To enable/disable diagnosis code 
        function rcbDiagnosis1_IndexChanged(sender, args) {
            var ComboItem = sender.get_id().split("rcbDiagnosis")[1];
            var EnableItem = Number(ComboItem) + 1;
            if (sender.get_value() != "") {
                $find(sender.get_id().split("rcbDiagnosis")[0] + "rcbDiagnosis" + String(EnableItem)).enable();
            }
            else {
                for (var item = Number(ComboItem) + 1; item <= 12; item++) {
                    $find(sender.get_id().split("rcbDiagnosis")[0] + "rcbDiagnosis" + String(item)).disable();
                    $find(sender.get_id().split("rcbDiagnosis")[0] + "rcbDiagnosis" + String(item)).clearSelection();
                    $find(sender.get_id().split("rcbDiagnosis")[0] + "rcbDiagnosis" + String(item)).set_emptyMessage("Select");
                }
            }
        }

        function rdpAccidentDate_OnClientDateChanged(sender, args) {
            var chkAccident = document.getElementById("<%= chkAccident.ClientID %>");
            if (sender.get_selectedDate() == null) {
                chkAccident.checked = false;
            }
            else {
                chkAccident.checked = true;
            }
        }

        function rcbProcCode_OnClientBlur(sender, args) {
            if (sender.findItemByValue(sender.get_text()) != null)
                sender.findItemByValue(sender.get_text()).select();
        }

        function rcbSupervising_OnClientItemsRequesting(sender, args) {
            args.get_context()["grpid"] = document.getElementById("<%=hfProvGrpId.ClientID%>").value;
        }

        function rcbSupervising_OnClientItemsRequested(sender, args) {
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

        function rbSaveBilling_OnClientClicking(sender, args) {
            rcbDiagnosis1 = $find("<%= rcbDiagnosis1.ClientID %>");
            rcbDiagnosis2 = $find("<%= rcbDiagnosis2.ClientID %>");
            rcbDiagnosis3 = $find("<%= rcbDiagnosis3.ClientID %>");
            rcbDiagnosis4 = $find("<%= rcbDiagnosis4.ClientID %>");
            rcbDiagnosis5 = $find("<%= rcbDiagnosis5.ClientID %>");
            rcbDiagnosis6 = $find("<%= rcbDiagnosis6.ClientID %>");
            rcbDiagnosis7 = $find("<%= rcbDiagnosis7.ClientID %>");
            rcbDiagnosis8 = $find("<%= rcbDiagnosis8.ClientID %>");
            rcbDiagnosis9 = $find("<%= rcbDiagnosis9.ClientID %>");
            rcbDiagnosis10 = $find("<%= rcbDiagnosis10.ClientID %>");
            rcbDiagnosis11 = $find("<%= rcbDiagnosis11.ClientID %>");
            rcbDiagnosis12 = $find("<%= rcbDiagnosis12.ClientID %>");

            if (rcbDiagnosis1.get_value() == "" && rcbDiagnosis1.get_text() != "" && rcbDiagnosis1.get_text() != "Select") {
                alert("Please select valid Primary Diagnosis");
                args.set_cancel(true);
            }
            else if (rcbDiagnosis2.get_value() == "" && rcbDiagnosis2.get_text() != "" && rcbDiagnosis2.get_text() != "Select") {
                alert("Please select valid Diagnosis 2");
                args.set_cancel(true);
            }
            else if (rcbDiagnosis3.get_value() == "" && rcbDiagnosis3.get_text() != "" && rcbDiagnosis3.get_text() != "Select") {
                alert("Please select valid Diagnosis 3");
                args.set_cancel(true);
            }
            else if (rcbDiagnosis4.get_value() == "" && rcbDiagnosis4.get_text() != "" && rcbDiagnosis4.get_text() != "Select") {
                alert("Please select valid Diagnosis 4");
                args.set_cancel(true);
            }
            else if (rcbDiagnosis5.get_value() == "" && rcbDiagnosis5.get_text() != "" && rcbDiagnosis5.get_text() != "Select") {
                alert("Please select valid Diagnosis 5");
                args.set_cancel(true);
            }
            else if (rcbDiagnosis6.get_value() == "" && rcbDiagnosis6.get_text() != "" && rcbDiagnosis6.get_text() != "Select") {
                alert("Please select valid Diagnosis 6");
                args.set_cancel(true);
            }
            else if (rcbDiagnosis7.get_value() == "" && rcbDiagnosis7.get_text() != "" && rcbDiagnosis7.get_text() != "Select") {
                alert("Please select valid Diagnosis 7");
                args.set_cancel(true);
            }
            else if (rcbDiagnosis8.get_value() == "" && rcbDiagnosis8.get_text() != "" && rcbDiagnosis8.get_text() != "Select") {
                alert("Please select valid Diagnosis 8");
                args.set_cancel(true);
            }
            else if (rcbDiagnosis9.get_value() == "" && rcbDiagnosis9.get_text() != "" && rcbDiagnosis9.get_text() != "Select") {
                alert("Please select valid Diagnosis 9");
                args.set_cancel(true);
            }
            else if (rcbDiagnosis10.get_value() == "" && rcbDiagnosis10.get_text() != "" && rcbDiagnosis10.get_text() != "Select") {
                alert("Please select valid Diagnosis 10");
                args.set_cancel(true);
            }
            else if (rcbDiagnosis11.get_value() == "" && rcbDiagnosis11.get_text() != "" && rcbDiagnosis11.get_text() != "Select") {
                alert("Please select valid Diagnosis 11");
                args.set_cancel(true);
            }
            else if (rcbDiagnosis12.get_value() == "" && rcbDiagnosis12.get_text() != "" && rcbDiagnosis12.get_text() != "Select") {
                alert("Please select valid Diagnosis 12");
                args.set_cancel(true);
            }

            chkAccident = document.getElementById("<%= chkAccident.ClientID %>");
            rdpAccidentDate = $find("<%= rdpAccidentDate.ClientID %>");
            if (!(Page_ClientValidate("ValidateDiagnosisCode"))) {
                args.set_cancel(true);
            }
            else if (rdpAccidentDate.get_selectedDate() == null && chkAccident.checked == true) {
                alert("Please select accident date");
                args.set_cancel(true);
            }
            else if (rdpAccidentDate.get_selectedDate() != null && chkAccident.checked == false) {
                alert("Please select accident check box");
                args.set_cancel(true);
            }
        }

        //------------------Procedure Codes---------------------------//

        var prcCodeflag = "N"
        var procCode = "No";
        var rcbProcCode, cusDiagSeq, chkEdiExclude, rtbDiagSeq;
        var rcbModifier1, rcbModifier2, rcbModifier3, rcbModifier4;
        var rcbModifier1val, rcbModifier2val, rcbModifier3val, rcbModifier4val, chkAccident, rdpAccidentDate;

        function rcbProcCode_dropdownOpening(sender, args) {
            if (procCode != "Yes") {
                prcCodeflag = "Y"
            }
            sender.requestItems();
        }

        function imgSearchProcCode_OnClientClick(sender, args) {
            rcbProcCode = $find(sender.id.replace("imgSearchProcCode", "rcbProcCode"));

            if (rcbProcCode.get_text() == "" || rcbProcCode.get_text() == "Select") {
                alert("Please type procedure code or description");
            } else {
                procCode = "Yes";
                dxCodeReq = "btnSelect";
                rcbProcCode.showDropDown();
            }
            return false;
        }

        function rcbProcCode_OnClientItemsRequesting(sender, args) {
            args.get_context()["hc_id"] = document.getElementById("<%= hfHcId.ClientID %>").value;
            args.get_context()["ama_flag"] = document.getElementById("<%= hfNoShowFlag.ClientID %>").value;

            if (prcCodeflag == "Y") {
                args.get_context()["Text"] = "Select";
                prcCodeflag = "N";
            }
            else {
                args.get_context()["Text"] = sender.get_text();
            }

            if (procCode == "Yes")
                args.get_context()["procCode"] = "Yes";
            else {
                args.get_context()["procCode"] = "No";
            }

            if (procCode == "Yes" && sender.get_text().length < 1) {
                args.set_cancel(true);
            } else {
                args.set_cancel(false);
            }
        }

        function rcbProcCode_OnClientTextChange(sender, args) {
            if (sender.get_value() == "") {
                cusDiagSeq = document.getElementById(sender.get_id().replace("rcbProcCode", "cusDiagSeq"));
                rtbDiagSeq = $find(sender.get_id().replace("rcbProcCode", "rtbDiagSeq"));
                chkEdiExclude = document.getElementById(sender.get_id().replace("rcbProcCode", "chkEdiExclude"));
                chkEdiExclude.disabled = false;
                chkEdiExclude.checked = false;
                $find(sender.get_id().replace("rcbProcCode", "rntbCharge")).set_value("0");
                rtbDiagSeq._textBoxElement.readOnly = false;
                if (rtbDiagSeq.get_value() == "None") {
                    rtbDiagSeq.set_value("");
                }
                ValidatorEnable(cusDiagSeq, true);
                rcbModifier1.clearSelection();
                rcbModifier2.clearSelection();
                rcbModifier3.clearSelection();
                rcbModifier4.clearSelection();
                rcbModifier2.disable();
                rcbModifier3.disable();
                rcbModifier4.disable();
            }

        }

        // To set value for charge amount based on selected cpt code
        function rcbProcCode_IndexChanged(sender, args) {
            var code = sender.get_value();
            chkEdiExclude = document.getElementById(sender.get_id().replace("rcbProcCode", "chkEdiExclude"));
            rtbDiagSeq = $find(sender.get_id().replace("rcbProcCode", "rtbDiagSeq"));
            cusDiagSeq = document.getElementById(sender.get_id().replace("rcbProcCode", "cusDiagSeq"));

            if (sender.get_value() != "") {
                if (args.get_item() != null) {
                    $find(sender.get_id().replace("rcbProcCode", "rntbCharge")).set_value(args.get_item().get_attributes()._data.charge_amount);

                    if (args.get_item().get_attributes()._data.ama_flag == 'N') {
                        chkEdiExclude.checked = true;
                        chkEdiExclude.setAttribute("disabled", "true");
                        rtbDiagSeq.set_value("None");
                        rtbDiagSeq._textBoxElement.readOnly = true;
                        ValidatorEnable(cusDiagSeq, false);
                    }
                    else {
                        rtbDiagSeq._textBoxElement.readOnly = false;
                        ValidatorEnable(cusDiagSeq, true);
                        if (rtbDiagSeq.get_value() == "None") {
                            rtbDiagSeq.set_value("");
                        }
                        chkEdiExclude.removeAttribute("disabled");
                        chkEdiExclude.parentNode.removeAttribute("disabled");
                        chkEdiExclude.checked = false;
                    }
                    if (procCode == "No") {
                        rcbModifier1.clearSelection();
                        rcbModifier2.clearSelection();
                        rcbModifier3.clearSelection();
                        rcbModifier4.clearSelection();
                        if (args.get_item().get_attributes()._data.mod_code == "" || args.get_item().get_attributes()._data.mod_code == undefined) {
                            rcbModifier1.set_emptyMessage("Select");
                            rcbModifier2.disable();
                            rcbModifier3.disable();
                            rcbModifier4.disable();
                        }
                        else {
                            $find(sender.get_id().replace("rcbProcCode", "rcbModifier1")).set_text(args.get_item().get_attributes()._data.mod_code);
                            $find(sender.get_id().replace("rcbProcCode", "rcbModifier1")).set_value(args.get_item().get_attributes()._data.mod_code);
                            rcbModifier2.enable();
                        }

                        if (args.get_item().get_attributes()._data.mod_code_2 == "" || args.get_item().get_attributes()._data.mod_code_2 == undefined) {
                            rcbModifier2.set_emptyMessage("Select");
                            rcbModifier3.disable();
                            rcbModifier4.disable();
                        }
                        else {
                            $find(sender.get_id().replace("rcbProcCode", "rcbModifier2")).set_text(args.get_item().get_attributes()._data.mod_code_2);
                            $find(sender.get_id().replace("rcbProcCode", "rcbModifier2")).set_value(args.get_item().get_attributes()._data.mod_code_2);
                            rcbModifier3.enable();
                        }

                        if (args.get_item().get_attributes()._data.mod_code_3 == "" || args.get_item().get_attributes()._data.mod_code_3 == undefined) {
                            rcbModifier3.set_emptyMessage("Select");
                            rcbModifier4.disable();
                        }
                        else {
                            $find(sender.get_id().replace("rcbProcCode", "rcbModifier3")).set_text(args.get_item().get_attributes()._data.mod_code_3);
                            $find(sender.get_id().replace("rcbProcCode", "rcbModifier3")).set_value(args.get_item().get_attributes()._data.mod_code_3);
                            rcbModifier4.enable();
                        }

                        if (args.get_item().get_attributes()._data.mod_code_4 == "" || args.get_item().get_attributes()._data.mod_code_4 == undefined) {
                            rcbModifier4.set_emptyMessage("Select");
                        }
                        else {
                            $find(sender.get_id().replace("rcbProcCode", "rcbModifier4")).set_text(args.get_item().get_attributes()._data.mod_code_4);
                            $find(sender.get_id().replace("rcbProcCode", "rcbModifier4")).set_value(args.get_item().get_attributes()._data.mod_code_4);
                        }
                    }
                }
                else {
                    $find(sender.get_id().replace("rcbProcCode", "rntbCharge")).set_value("0");
                }
            }
            else {
                rcbModifier2.disable();
                rcbModifier3.disable();
                rcbModifier4.disable();
                rcbModifier1.clearSelection();
                rcbModifier1.set_emptyMessage("Select");
                rcbModifier2.clearSelection();
                rcbModifier2.set_emptyMessage("Select");
                rcbModifier3.clearSelection();
                rcbModifier3.set_emptyMessage("Select");
                rcbModifier4.clearSelection();
                rcbModifier4.set_emptyMessage("Select");
            }
        }

        //set cursor postion at first of cpt, modifiers combo box
        function ComboBox_DropDownClosing(sender, args) {
            var inputElement = sender.get_inputDomElement();
            if (inputElement.setSelectionRange)
                inputElement.setSelectionRange(0, 0);
            else {
                var textRange = inputElement.createTextRange();
                textRange.moveEnd('sentence', -100000);
                textRange.moveStart("character", 0);
                textRange.moveEnd("character", 0);
                textRange.select();
            }
            var Modifier1 = $telerik.findElement($find("<%=rgBilling.ClientID%>").get_masterTableView().get_element(), "rcbModifier1").value;
            var Modifier2 = $telerik.findElement($find("<%=rgBilling.ClientID%>").get_masterTableView().get_element(), "rcbModifier2").value;
            var Modifier3 = $telerik.findElement($find("<%=rgBilling.ClientID%>").get_masterTableView().get_element(), "rcbModifier3").value;
            if (Modifier1 == "") {
                rcbModifier2.disable();
                rcbModifier3.disable();
                rcbModifier4.disable();
                rcbModifier2.clearSelection();
                rcbModifier3.clearSelection();
                rcbModifier4.clearSelection();
            }
            else if (Modifier2 == "") {
                rcbModifier3.disable();
                rcbModifier4.disable();
                rcbModifier3.clearSelection();
                rcbModifier4.clearSelection();
            }
            else if (Modifier3 == "") {
                rcbModifier4.disable();
                rcbModifier4.clearSelection();
            }
        }

        var rtbDiagSeqKeyCode = "";
        function rtbDiagSeq_KeyDown(event, Sender) {
            if (Sender.readOnly == true) {
                if (navigator.userAgent.indexOf("MSIE") != -1) {
                    window.event.returnValue = (event.keyCode == 8 || event.keyCode == 46 || event.keyCode == 10 || event.keyCode == 13) ? false : true;
                } else {
                    if (event.keyCode == 8 || event.keyCode == 46 || event.keyCode == 10 || event.keyCode == 13) {
                        event.preventDefault();
                        event.stopPropagation();
                    }
                }
            }
            rtbDiagSeqKeyCode = event.keyCode;
        }

        function rtbDiagSeq_OnValueChanging(sender, args) {
            var textEntered = args.get_newValue();
            var rgBillingID = "<%= rgBilling.ClientID %>";

            var diagAlert = "N";
            if (textEntered.split(",").length > 4) {
                diagAlert = "Y";
                alert("Please, limit the pointer to four DX codes.");
                args.set_cancel(true);
            }

            if (diagAlert == "N") {
                for (var item = 0; item < textEntered.split(",").length; item++) {
                    if ((textEntered.split(",")[item] <= 12) && (textEntered.split(",")[item] > 0)) {
                        if ($find(rgBillingID.replace("rgBilling", "rcbDiagnosis" + textEntered.split(",")[item])) != null) {
                            if ($find(rgBillingID.replace("rgBilling", "rcbDiagnosis" + textEntered.split(",")[item])).get_value() == "") {
                                alert("Please select DX " + textEntered.split(",")[item]);
                                args.set_cancel(true);
                            }
                        }
                    }
                }
            }
        }

        function FindDXCodeExits(l_dxCodeArray, l_currentCode) {
            var result = false;
            for (var rowInd = 0; rowInd < l_dxCodeArray.length; rowInd++) {
                if (l_dxCodeArray[rowInd] == l_currentCode)
                    result = true;
            }
            return result;
        }

        //To check the format of diagnosis text box
        function rtbDiagSeq_clientValidateFunction(sender, args) {
            var cusFlag = true;
            var existItem = new Array();
            var DiagSeq = $find(sender.controltovalidate).get_value();

            if (DiagSeq.split(",").length > 12) {
                cusFlag = false;
            }
            else {
                for (var item = 0; item < DiagSeq.split(",").length; item++) {
                    if (!FindDXCodeExits(existItem, DiagSeq.split(",")[item])) {
                        if ((DiagSeq.split(",")[item] <= 12) && (DiagSeq.split(",")[item] > 0) && (DiagSeq.split(",")[item] % 1 === 0)) {
                            existItem.push(DiagSeq.split(",")[item]);
                        }
                        else {
                            cusFlag = false;
                        }
                    }
                    else {
                        cusFlag = false;
                    }
                }
            }
            if (cusFlag == false) {
                args.IsValid = false;
            }
            else {
                args.IsValid = true;
            }
        }


        function rcbModifier_OnClientItemsRequesting(sender, args) {
            args.get_context()["Text"] = sender.get_text();
        }

        function DoNotAllowToEdit(WarMsg, chkID) {
            return false;
        }

        function modifier1_SelectedIndexChanged(sender, args) {
            rcbModifier1 = $find(sender.get_id());
            rcbModifier2 = $find(sender.get_id().replace("rcbModifier1", "rcbModifier2"));
            rcbModifier3 = $find(sender.get_id().replace("rcbModifier1", "rcbModifier3"));
            rcbModifier4 = $find(sender.get_id().replace("rcbModifier1", "rcbModifier4"));

            rcbModifier1val = sender.get_value();
            rcbModifier2val = rcbModifier2.get_value();
            rcbModifier3val = rcbModifier3.get_value();
            rcbModifier4val = rcbModifier2.get_value();

            if (rcbModifier1val != 0 || rcbModifier1val != "") {
                rcbModifier2.enable();
            }
            else {
                rcbModifier2.disable();
                rcbModifier3.disable();
                rcbModifier4.disable();
                rcbModifier2.clearSelection();
                rcbModifier2.set_emptyMessage("Select");
                rcbModifier3.clearSelection();
                rcbModifier3.set_emptyMessage("Select");
                rcbModifier4.clearSelection();
                rcbModifier4.set_emptyMessage("Select");
            }

        }

        function modifier2_SelectedIndexChanged(sender, args) {
            rcbModifier2 = $find(sender.get_id());
            rcbModifier1 = $find(sender.get_id().replace("rcbModifier2", "rcbModifier1"));
            rcbModifier3 = $find(sender.get_id().replace("rcbModifier2", "rcbModifier3"));
            rcbModifier4 = $find(sender.get_id().replace("rcbModifier2", "rcbModifier4"));

            rcbModifier1val = rcbModifier1.get_value();
            rcbModifier2val = sender.get_value();
            rcbModifier3val = rcbModifier3.get_value();
            rcbModifier4val = rcbModifier2.get_value();

            if (rcbModifier2val != 0 || rcbModifier2val != "") {
                rcbModifier3.enable();
            }
            else {
                rcbModifier3.disable();
                rcbModifier4.disable();
                rcbModifier3.clearSelection();
                rcbModifier3.set_emptyMessage("Select");
                rcbModifier4.clearSelection();
                rcbModifier4.set_emptyMessage("Select");
            }
        }

        function chkEdiExclude_CheckBoxChecked(sender) {
            var rcbReasonCodes = $find(sender.id.replace("chkEdiExclude", "rcbReasonCodes"));
            if (sender.checked == true)  {
                rcbReasonCodes.enable();
            }
            else {
                rcbReasonCodes.disable();
                rcbReasonCodes.clearSelection();
                rcbReasonCodes.set_emptyMessage("Select");
            }
        }

        function modifier3_SelectedIndexChanged(sender, args) {
            rcbModifier3 = $find(sender.get_id());
            rcbModifier4 = $find(sender.get_id().replace("rcbModifier3", "rcbModifier4"));
            rcbModifier3val = sender.get_value();
            rcbModifier4val = rcbModifier4.get_value();

            if (rcbModifier3val != 0 || rcbModifier3val != "") {
                rcbModifier4.enable();
            }
            else {
                rcbModifier4.disable();
                rcbModifier4.clearSelection();
                rcbModifier4.set_emptyMessage("Select");
            }
        }

        function Modifier_OnClientLoad(sender, args) {
            rcbModifier1 = $find(sender.get_id());
            rcbModifier2 = $find(sender.get_id().replace("rcbModifier1", "rcbModifier2"));
            rcbModifier3 = $find(sender.get_id().replace("rcbModifier1", "rcbModifier3"));
            rcbModifier4 = $find(sender.get_id().replace("rcbModifier1", "rcbModifier4"));

            if (rcbModifier1 != null && rcbModifier2 != null && rcbModifier3 != null && rcbModifier4 != null) {
                rcbModifier1val = sender.get_value();
                rcbModifier2val = rcbModifier2.get_value();
                rcbModifier3val = rcbModifier3.get_value();
                rcbModifier4val = rcbModifier2.get_value();

                if (rcbModifier1val != "" && rcbModifier2val != "" && rcbModifier3val != "") {
                    rcbModifier2.enable();
                    rcbModifier3.enable();
                    rcbModifier4.enable();
                }

                else if (rcbModifier1val != "" && rcbModifier2val != "" && rcbModifier3val == "") {
                    rcbModifier2.enable();
                    rcbModifier3.enable();
                    rcbModifier4.disable();

                }
                else if (rcbModifier1val != "" && rcbModifier2val == "" && rcbModifier3val == "") {
                    rcbModifier2.enable();
                    rcbModifier3.disable();
                    rcbModifier4.disable();
                }

                else if (rcbModifier1val == "") {
                    rcbModifier2.disable();
                    rcbModifier3.disable();
                    rcbModifier4.disable();
                }
            }
        }

        function RestrictEnterKey(sender, args) {
            if (args.get_keyCode() == 13) {
                args.set_cancel(true);
            }
        }

        //to check the cpt codes are valid
        function imgBtnInsert_OnClientClick(sender, args) {
            rcbProcCode = $find(sender.id.replace("imgBtnInsert", "rcbProcCode"));
            chkAccident = document.getElementById("<%= chkAccident.ClientID %>");
            rcbReasonCodes = $find(sender.id.replace("imgBtnInsert", "rcbReasonCodes"));
            chkEdiExclude = document.getElementById(sender.id.replace("imgBtnInsert", "chkEdiExclude"));
            rdpAccidentDate = $find("<%= rdpAccidentDate.ClientID %>");

            if (!(Page_ClientValidate("ValidateBilling"))) {
                return false;
            }
            else if (rcbProcCode.get_value() == "" && rcbProcCode.get_text() != "" && rcbProcCode.get_text() != "Select") {
                alert("Please select valid CPT Code");
                return false;
            }
            else if (rdpAccidentDate.get_selectedDate() == null && chkAccident.checked == true) {
                alert("Please select accident date");
                return false;
            }
            else if (rdpAccidentDate.get_selectedDate() != null && chkAccident.checked == false) {
                alert("Please select accident check box");
                return false;
            }
            else if (chkEdiExclude.checked == true && rcbReasonCodes.get_value() == "") {
                alert("Please select Reason Code");
                return false;
            }
            else if ($find("<%= rcbSupervising.ClientID%>").get_value() == "") {
                alert("Please select the Supervising Provider");
                return false;
            }            
             else if ($find("<%= rcbDiagnosis1.ClientID%>").get_value() == "") {
                alert("Please select DX 1");
                return false;
            }
        }

        function imgInsurance_OnClientClick(sender) {
            $find("<%= rwInsurance.ClientID%>").show();
            $find("<%= rwInsurance.ClientID%>").set_title("Insurance Info for " + document.getElementById("<%= hfStudentName.ClientID %>").value);
            document.getElementById("<%= ucKAMSInsurance.ClientID %>" + "_hfBillStuId").value = document.getElementById("<%= hfBillStuId.ClientID %>").value;
            ucKAMSInsLoad(document.getElementById("<%= hfStudentName.ClientID %>").value);
            return false;
        }

        function imgInjury_OnClientClick(sender) {            
            $find("<%= rwInjuryDetails.ClientID%>").show();
            $find("<%= rwInjuryDetails.ClientID%>").set_title("Injury Details for " + document.getElementById("<%= hfStudentName.ClientID %>").value);
            document.getElementById("<%= ucKAMSInjury.ClientID %>" + "_hfBillStuId").value = document.getElementById("<%= hfBillStuId.ClientID %>").value;            
            ucKAMSInjDetailsLoad(document.getElementById("<%= hfStudentName.ClientID %>").value);
            return false;
        }

        function imgGem_OnClientClick(sender) {
            document.getElementById("ucKAMSClients_ucICDGem_hfHcIdBC").value = document.getElementById("<%= hfHcId.ClientID %>").value;
            document.getElementById("ucKAMSClients_ucICDGem_hfICDType").value = document.getElementById("<%= hfICDType.ClientID %>").value;
            ucICDGem();
            return false;
        }

        function BindCodes(hfSelICDValue, hfSelICDDesc) {
            var code = hfSelICDValue.split("|");
            var codedesc = hfSelICDDesc.split("|");
            rcbDiagnosis1 = $find("<%= rcbDiagnosis1.ClientID %>");
            rcbDiagnosis2 = $find("<%= rcbDiagnosis2.ClientID %>");
            rcbDiagnosis3 = $find("<%= rcbDiagnosis3.ClientID %>");
            rcbDiagnosis4 = $find("<%= rcbDiagnosis4.ClientID %>");
            rcbDiagnosis5 = $find("<%= rcbDiagnosis5.ClientID %>");
            rcbDiagnosis6 = $find("<%= rcbDiagnosis6.ClientID %>");
            rcbDiagnosis7 = $find("<%= rcbDiagnosis7.ClientID %>");
            rcbDiagnosis8 = $find("<%= rcbDiagnosis8.ClientID %>");
            rcbDiagnosis9 = $find("<%= rcbDiagnosis9.ClientID %>");
            rcbDiagnosis10 = $find("<%= rcbDiagnosis10.ClientID %>");
            rcbDiagnosis11 = $find("<%= rcbDiagnosis11.ClientID %>");
            rcbDiagnosis12 = $find("<%= rcbDiagnosis12.ClientID %>");

            for (var icdcount = 0; icdcount < code.length; icdcount++) {
                if (rcbDiagnosis1.get_value() == "") {
                    var icd1value = rcbDiagnosis1.findItemByValue(code[icdcount]);
                    if (icd1value == null) {
                        var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                        comboItem.set_value(code[icdcount]);
                        comboItem.set_text(codedesc[icdcount]);
                        rcbDiagnosis1.trackChanges();
                        rcbDiagnosis1.get_items().add(comboItem);
                        comboItem.select();
                        rcbDiagnosis1.commitChanges();
                    }
                    else {
                        icd1value.select();
                    }
                }

                else if (rcbDiagnosis2.get_value() == "") {
                    var icd2value = rcbDiagnosis2.findItemByValue(code[icdcount]);
                    if (icd2value == null) {
                        var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                        comboItem.set_value(code[icdcount]);
                        comboItem.set_text(codedesc[icdcount]);
                        rcbDiagnosis2.trackChanges();
                        rcbDiagnosis2.get_items().add(comboItem);
                        comboItem.select();
                        rcbDiagnosis2.commitChanges();
                    }
                    else {
                        icd2value.select();
                    }
                }
                else if (rcbDiagnosis3.get_value() == "") {
                    var icd3value = rcbDiagnosis3.findItemByValue(code[icdcount]);
                    if (icd3value == null) {
                        var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                        comboItem.set_value(code[icdcount]);
                        comboItem.set_text(codedesc[icdcount]);
                        rcbDiagnosis3.trackChanges();
                        rcbDiagnosis3.get_items().add(comboItem);
                        comboItem.select();
                        rcbDiagnosis3.commitChanges();
                    }
                    else {
                        icd3value.select();
                    }
                }
                else if (rcbDiagnosis4.get_value() == "") {
                    var icd4value = rcbDiagnosis4.findItemByValue(code[icdcount]);
                    if (icd4value == null) {
                        var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                        comboItem.set_value(code[icdcount]);
                        comboItem.set_text(codedesc[icdcount]);
                        rcbDiagnosis4.trackChanges();
                        rcbDiagnosis4.get_items().add(comboItem);
                        comboItem.select();
                        rcbDiagnosis4.commitChanges();
                    }
                    else {
                        icd4value.select();
                    }
                }
                else if (rcbDiagnosis5.get_value() == "") {
                    var icd5value = rcbDiagnosis5.findItemByValue(code[icdcount]);
                    if (icd5value == null) {
                        var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                        comboItem.set_value(code[icdcount]);
                        comboItem.set_text(codedesc[icdcount]);
                        rcbDiagnosis5.trackChanges();
                        rcbDiagnosis5.get_items().add(comboItem);
                        comboItem.select();
                        rcbDiagnosis5.commitChanges();
                        document.getElementById("<%= trDx5to6.ClientID %>").style.display = "";
                        document.getElementById("<%= trDx7to8.ClientID %>").style.display = "";
                    }
                    else {
                        icd5value.select();
                    }
                }
                else if (rcbDiagnosis6.get_value() == "") {
                    var icd6value = rcbDiagnosis6.findItemByValue(code[icdcount]);
                    if (icd6value == null) {
                        var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                        comboItem.set_value(code[icdcount]);
                        comboItem.set_text(codedesc[icdcount]);
                        rcbDiagnosis6.trackChanges();
                        rcbDiagnosis6.get_items().add(comboItem);
                        comboItem.select();
                        rcbDiagnosis6.commitChanges();
                    }
                    else {
                        icd6value.select();
                    }
                }
                else if (rcbDiagnosis7.get_value() == "") {
                    var icd7value = rcbDiagnosis7.findItemByValue(code[icdcount]);
                    if (icd7value == null) {
                        var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                        comboItem.set_value(code[icdcount]);
                        comboItem.set_text(codedesc[icdcount]);
                        rcbDiagnosis7.trackChanges();
                        rcbDiagnosis7.get_items().add(comboItem);
                        comboItem.select();
                        rcbDiagnosis7.commitChanges();
                    }
                    else {
                        icd7value.select();
                    }
                }
                else if (rcbDiagnosis8.get_value() == "") {
                    var icd8value = rcbDiagnosis8.findItemByValue(code[icdcount]);
                    if (icd8value == null) {
                        var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                        comboItem.set_value(code[icdcount]);
                        comboItem.set_text(codedesc[icdcount]);
                        rcbDiagnosis8.trackChanges();
                        rcbDiagnosis8.get_items().add(comboItem);
                        comboItem.select();
                        rcbDiagnosis8.commitChanges();
                    }
                    else {
                        icd8value.select();
                    }
                }
                else if (rcbDiagnosis9.get_value() == "") {
                    var icd9value = rcbDiagnosis9.findItemByValue(code[icdcount]);
                    if (icd9value == null) {
                        var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                        comboItem.set_value(code[icdcount]);
                        comboItem.set_text(codedesc[icdcount]);
                        rcbDiagnosis9.trackChanges();
                        rcbDiagnosis9.get_items().add(comboItem);
                        comboItem.select();
                        rcbDiagnosis9.commitChanges();
                        document.getElementById("<%= trDx9to10.ClientID %>").style.display = "";
                        document.getElementById("<%= trDx11to12.ClientID %>").style.display = "";
                    }
                    else {
                        icd9value.select();
                    }
                }
                else if (rcbDiagnosis10.get_value() == "") {
                    var icd10value = rcbDiagnosis10.findItemByValue(code[icdcount]);
                    if (icd10value == null) {
                        var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                        comboItem.set_value(code[icdcount]);
                        comboItem.set_text(codedesc[icdcount]);
                        rcbDiagnosis10.trackChanges();
                        rcbDiagnosis10.get_items().add(comboItem);
                        comboItem.select();
                        rcbDiagnosis10.commitChanges();
                    }
                    else {
                        icd10value.select();
                    }
                }
                else if (rcbDiagnosis11.get_value() == "") {
                    var icd11value = rcbDiagnosis11.findItemByValue(code[icdcount]);
                    if (icd11value == null) {
                        var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                        comboItem.set_value(code[icdcount]);
                        comboItem.set_text(codedesc[icdcount]);
                        rcbDiagnosis11.trackChanges();
                        rcbDiagnosis11.get_items().add(comboItem);
                        comboItem.select();
                        rcbDiagnosis11.commitChanges();
                    }
                    else {
                        icd11value.select();
                    }
                }
                else if (rcbDiagnosis12.get_value() == "") {
                    var icd12value = rcbDiagnosis12.findItemByValue(code[icdcount]);
                    if (icd12value == null) {
                        var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                        comboItem.set_value(code[icdcount]);
                        comboItem.set_text(codedesc[icdcount]);
                        rcbDiagnosis12.trackChanges();
                        rcbDiagnosis12.get_items().add(comboItem);
                        comboItem.select();
                        rcbDiagnosis12.commitChanges();
                    }
                    else {
                        icd12value.select();
                    }
                }

            }
        }

        function rwKAMSQueue_OnClientClose() {
            ucKAMSClientBind();
        }

    </script>
</telerik:RadScriptBlock>
<table id="tblKAMSClient" runat="server">
    <tr>
        <td>
            <telerik:RadWindow ID="rwKAMSQueue" runat="server" Modal="true" KeepInScreenBounds="true" EnableShadow="true" 
                Behaviors="Close, Move" VisibleStatusbar="false" OnClientShow="rwKAMSQueue_OnClientShow" OnClientClose="rwKAMSQueue_OnClientClose"
                Width="950px" Height="645px">
                <ContentTemplate>

                    <table id="tblKAMSClaim" style="font-family: Segoe UI; font-size: 9pt; vertical-align: top; padding-bottom: 2px; width: 100%" runat="server">
                        <tr>
                            <td width="85px" style="white-space: nowrap">
                                <asp:Label ID="lblStudent" runat="server" Text="Student : "></asp:Label>
                                <asp:Label ID="lblempty1" runat="server" Text="" Width="48px"></asp:Label>
                                <asp:Label ID="lblStuText" runat="server" SkinID="NoBold"> </asp:Label>
                                <asp:Label ID="lblempty2" runat="server" Text="" Width="10px"></asp:Label>
                                <asp:ImageButton ID="ins" runat="server" ImageUrl="~/Picture/InsuranceIcon.png" Width="20px" ImageAlign="Middle" 
                                    ToolTip="Search" Height="19px" Style="vertical-align: -6px" OnClientClick="return imgInsurance_OnClientClick(this);" />
                            </td>
                            <td width="65px" style="white-space: nowrap"></td>
                            <td width="20px" style="white-space: nowrap">
                                <asp:Label ID="lblDOB" runat="server" Text="DOB : "></asp:Label>
                                <asp:Label ID="lblempty3" runat="server" Text="" Width="20px"></asp:Label>
                            </td>
                            <td width="100px" style="white-space: nowrap;">
                                <asp:Label ID="lblStudentDOB" runat="server" SkinID="NoBold">
                                </asp:Label>
                            </td>
                            <td width="65px" style="white-space: nowrap"></td>
                            <td width="50px" style="white-space: nowrap;">
                                <asp:Label ID="lblStudentID" runat="server" Text="ID : ">
                                </asp:Label>
                            </td>
                            <td width="60px" style="white-space: nowrap; padding-right: 5px">
                                <asp:Label ID="lblID" runat="server" SkinID="NoBold">
                                </asp:Label>
                            </td>
                            <td>
                                <asp:ImageButton ID="imgAttachments" runat="server" ImageUrl="~/Picture/paper_clip.png" Width="20px"
                                    ImageAlign="Middle" ToolTip="Attachments" Height="18px" Style="vertical-align: -6px" OnClick="imgAttachments_OnClick" />
                            </td>
                        </tr>
                        <tr>
                            <td width="85px" style="white-space: nowrap">
                                <asp:Label ID="lblProvider" runat="server" Text="Provider : "></asp:Label>
                                <asp:Label ID="lblempty4" runat="server" Text="" Width="45px"></asp:Label>

                                <telerik:RadComboBox ID="rcbSupervising" runat="server"
                                    ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true" AutoPostBack="false"
                                    TabIndex="4" DataTextField="provider_name" Width="240px" EmptyMessage="Select" OnClientItemsRequesting="rcbSupervising_OnClientItemsRequesting"
                                    DataValueField="billing_pm_res_id" HighlightTemplatedItems="true" OnClientItemsRequested="rcbSupervising_OnClientItemsRequested">
                                    <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetSuprProviders">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblRFSupervising" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                            <td width="65px" style="white-space: nowrap"></td>

                            <td width="20px" style="white-space: nowrap">
                                <asp:Label ID="lblAppt" runat="server" Text="DOS : ">
                                    <asp:Label ID="lblempty5" runat="server" Text="" Width="20px"></asp:Label>
                                </asp:Label>
                            </td>
                            <td width="75px" style="white-space: nowrap; padding-right: 5px">
                                <asp:Label ID="lblApptDate" runat="server" SkinID="NoBold">
                                </asp:Label>
                            </td>
                            <td width="65px" style="white-space: nowrap"></td>
                            <td width="20px" style="white-space: nowrap">
                                <asp:Label ID="lblClaim" runat="server" Text="Claim #: ">
                                    <asp:Label ID="lblempty6" runat="server" Text="" Width="20px"></asp:Label>
                                </asp:Label>
                            </td>
                            <td width="55px" style="white-space: nowrap; padding-right: 5px">
                                <asp:Label ID="lblClaimNumber" runat="server" SkinID="NoBold">
                                </asp:Label>
                            </td>
                            <td>
                                <asp:ImageButton ID="imgInjurydetails" runat="server" ImageUrl="~/Picture/ImgInjDtls.png" Width="15px"
                                    ImageAlign="Middle" ToolTip="Injurydetails" Height="18px" Style="vertical-align: -6px"
                                    OnClientClick="return imgInjury_OnClientClick(this);" />
                            </td>
                        </tr>
                        <tr>
                            <td colspan="5">
                                <asp:RequiredFieldValidator ID="rfvSupervising" runat="server" ControlToValidate="rcbSupervising" ForeColor="Red"
                                                ValidationGroup="ValidateDiagnosisCode" ErrorMessage="Please select the Supervising Provider"
                                                Display="Dynamic" InitialValue=""></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td style="white-space: nowrap; width: 50px; float: left;">
                                <asp:Label ID="lblHCCaption" runat="server" Text="Health Center: "></asp:Label>
                                <asp:Label ID="lblNull" runat="server" Text="" Width="80px"></asp:Label>
                            </td>
                            <td style="width: 50px; float: left;"></td>
                            <td style="white-space: nowrap; width: 50px; float: left; display: inline-block;">
                                <asp:Label ID="lblHcName" runat="server" SkinID="NoBold"> </asp:Label>
                                <asp:Label ID="lblNull2" runat="server" Text="" Width="10px"></asp:Label>
                            </td>
                        </tr>
                    </table>
                    <table id="tblKAMSClientQueue" runat="server" style="width: 100%">
                        <tr>
                            <td>
                                <table style="font-family: Segoe UI; font-size: 9pt; vertical-align: top; padding-bottom: 2px; width: 100%;" runat="server">
                                    <tr style="background-color: Gray;">
                                        <td align="Center" id="tdBCodeHeader" runat="server" style="color: White;">
                                            <asp:Label ID="lblBCHeader" runat="server" Text="Billing Code"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding-left: 10px">
                                            <table id="tblAccident" runat="server" cellpadding="0" cellspacing="0" style="width: 100%; padding: 0px">
                                                <tr>
                                                    <td colspan="4" style="padding-bottom: 5px">
                                                        <asp:Label ID="lblAccidentTitle" runat="server" Text="If this claim is due to an accident, please check 'Accident' checkbox and document the accident date "></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="width: 70px; padding-top: 1px">
                                                        <asp:Label ID="lblAccident" runat="server" Text="Accident ? "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 300px">
                                                        <asp:CheckBox ID="chkAccident" runat="server" />
                                                    </td>
                                                    <td align="right" valign="top" style="width: 150px; padding-right: 15px; padding-top: 1px">
                                                        <asp:Label ID="lblAccidentDate" runat="server" Text="Accident Date :"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 290px">
                                                        <telerik:RadDatePicker ID="rdpAccidentDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                                            MinDate="01-01-1900" Width="100px">
                                                            <DateInput ID="diAccidentDate" OnClientDateChanged="rdpAccidentDate_OnClientDateChanged"
                                                                runat="server">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                                <table id="tblDiagnosisCodesHeader" style="width: 100%;" runat="server">
                                    <tr>
                                        <td align="center" id="tdDiagnosisCodeHeader" style="padding-top: 2px; font-family: Segoe UI; background-color: Gray;">
                                            <asp:Label ID="lblDiagnosisHeader" runat="server" Text="Diagnosis Codes" ForeColor="white"> </asp:Label>
                                        </td>
                                    </tr>

                                </table>
                                <table style="width: 100%" runat="server">
                                    <tr>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblPrimaryDiag" runat="server" Text="DX 1:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis1" runat="server" EnableVirtualScrolling="true"
                                                Width="270px" AutoPostBack="false" Height="300px" EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" EmptyMessage="Select" 
                                                OnClientDropDownOpening="rcbDx_OnClientDropDownOpening" OnClientLoad="Diagnosis_OnClientLoad"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                AllowCustomText="false" TabIndex="1" Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx1" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                ToolTip="Search" Height="21px" />
                                            <span style="vertical-align: top; padding-top: 2px">
                                                <asp:Label ID="lblManDiagnosisCode" runat="server" Text="*" ForeColor="Red" Style="vertical-align: top"></asp:Label>
                                            </span>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvDiagnosisCodes" runat="server" ControlToValidate="rcbDiagnosis1" ForeColor="Red"
                                                ValidationGroup="ValidateDiagnosisCode" ErrorMessage="Please select Diagnosis Code"
                                                Display="Dynamic" InitialValue=""></asp:RequiredFieldValidator>
                                        </td>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDiag2" runat="server" Text="DX 2:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis2" runat="server" Width="270px" Enabled="false"
                                                Height="300px" EnableVirtualScrolling="true" AutoPostBack="false"
                                                EnableLoadOnDemand="true" EmptyMessage="Select" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" AllowCustomText="false" TabIndex="2"
                                                Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx2" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                ToolTip="Search" Height="21px" />

                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDiag3" runat="server" Text="DX 3:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis3" runat="server" AutoPostBack="false"
                                                EnableVirtualScrolling="true" Width="270px" Height="300px" Enabled="false" EmptyMessage="Select"
                                                EnableLoadOnDemand="true" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" AllowCustomText="false" TabIndex="3"
                                                Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx3" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                ToolTip="Search" Height="21px" />

                                        </td>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDiag4" runat="server" Text="DX 4:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis4" runat="server" Width="270px" Height="300px"
                                                Enabled="false" EnableVirtualScrolling="true" AutoPostBack="false"
                                                EnableLoadOnDemand="true" EmptyMessage="Select" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" AllowCustomText="false" TabIndex="4"
                                                Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx4" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                ToolTip="Search" Height="21px" />

                                        </td>
                                    </tr>

                                    <tr id="trDx5to6" runat="server">
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDx5" runat="server" Text="DX 5:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis5" runat="server" AutoPostBack="false"
                                                EnableVirtualScrolling="true" Width="270px" Height="300px" Enabled="false" EmptyMessage="Select"
                                                EnableLoadOnDemand="true" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" AllowCustomText="false" TabIndex="5"
                                                Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx5" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                ToolTip="Search" Height="21px" />

                                        </td>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDx6" runat="server" Text="DX 6:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis6" runat="server" Width="270px" Enabled="false"
                                                Height="300px" EnableVirtualScrolling="true" AutoPostBack="false"
                                                EnableLoadOnDemand="true" EmptyMessage="Select" AllowCustomText="false" TabIndex="6"
                                                OnClientDropDownOpening="rcbDx_OnClientDropDownOpening" OnClientLoad="Diagnosis_OnClientLoad"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged" OnClientTextChange="rcbDiagnosis1_IndexChanged"
                                                Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx6" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                ToolTip="Search" Height="21px" />

                                        </td>
                                    </tr>
                                    <tr id="trDx7to8" runat="server">
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDx7" runat="server" Text="DX 7:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis7" runat="server" AutoPostBack="false"
                                                EnableVirtualScrolling="true" Width="270px" Height="300px" Enabled="false" EmptyMessage="Select"
                                                EnableLoadOnDemand="true" AllowCustomText="false" TabIndex="7" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx7" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                ToolTip="Search" Height="21px" />

                                        </td>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDx8" runat="server" Text="DX 8:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis8" runat="server" Width="270px" Height="300px"
                                                Enabled="false" EnableVirtualScrolling="true" AutoPostBack="false"
                                                EnableLoadOnDemand="true" EmptyMessage="Select" AllowCustomText="false" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" TabIndex="8" Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx8" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                ToolTip="Search" Height="21px" />

                                        </td>
                                    </tr>
                                    <tr id="trDx9to10" runat="server" style="display: none">
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDX9" runat="server" Text="DX 9:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis9" runat="server" AutoPostBack="false"
                                                EnableVirtualScrolling="true" Width="270px" Height="300px" Enabled="false" EmptyMessage="Select"
                                                EnableLoadOnDemand="true" AllowCustomText="false" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" TabIndex="9" Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx9" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                ToolTip="Search" Height="21px" />

                                        </td>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDX10" runat="server" Text="DX 10:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis10" runat="server" Width="270px" Enabled="false"
                                                Height="300px" EnableVirtualScrolling="true" AutoPostBack="false"
                                                EnableLoadOnDemand="true" EmptyMessage="Select" AllowCustomText="false" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" TabIndex="10" Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx10" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                ToolTip="Search" Height="21px" />

                                        </td>
                                    </tr>
                                    <tr id="trDx11to12" runat="server" style="display: none">
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDX11" runat="server" Text="DX 11:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis11" runat="server" AutoPostBack="false"
                                                EnableVirtualScrolling="true" Width="270px" Height="300px" Enabled="false" EmptyMessage="Select"
                                                EnableLoadOnDemand="true" AllowCustomText="false" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" TabIndex="11" Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx11" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                ToolTip="Search" Height="21px" />

                                        </td>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDX12" runat="server" Text="DX 12:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis12" runat="server" Width="270px" Height="300px"
                                                Enabled="false" EnableVirtualScrolling="true" AutoPostBack="false"
                                                EnableLoadOnDemand="true" EmptyMessage="Select" AllowCustomText="false" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" TabIndex="12" Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx12" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                ToolTip="Search" Height="21px" />

                                        </td>
                                    </tr>
                                    <tr id="trMore1" runat="server">
                                        <td colspan="4" align="right" style="padding-right: 25px">
                                            <table>
                                                <tr>
                                                    <td align="right">
                                                        <telerik:RadButton Width="120px" Text="Add More Dx Codes" runat="server" ID="rbMore1"
                                                            AutoPostBack="false" OnClientClicking="rbMore1_Click">
                                                        </telerik:RadButton>
                                                        <asp:ImageButton ID="imgGem1" runat="server" ImageUrl="~/Picture/gem.jpg" Width="20px"
                                                            Height="21px" ToolTip="GEM" OnClientClick="return imgGem_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>

                                </table>
                                <table>
                                    <tr id="trSaveCancel" runat="server">
                                        <td align="center" valign="top" style="width: 100%; padding-bottom: 5px;">
                                            <telerik:RadButton ID="rbSave" ToolTip="Save" runat="server" Text="Save " ValidationGroup="ValidateDiagnosisCode" CausesValidation="false"
                                                Width="70px" TabIndex="13" OnClientClicking="rbSaveBilling_OnClientClicking" Style="margin-left: 330px;">
                                            </telerik:RadButton>
                                            &nbsp;
                                            <telerik:RadButton ID="rbCancel" runat="server" ToolTip="Cancel" Text="Cancel " TabIndex="14" Width="70px">
                                            </telerik:RadButton>
                                            
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="center" valign="top">
                                            <table>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDxMessage" runat="server" SkinID="NoBold" Text="If you do not find diagnosis code in the listbox, please type diagnosis code or description and then click"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Image ID="imgSearchDxView" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                            Height="18px" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                                <table id="tblProcedureCode" runat="server" style="width: 100%">
                                    <tr>
                                        <td>
                                            <table id="tblrecommended" runat="server" style="width: 100%;">
                                                <tr>
                                                    <td align="center" style="padding-top: 2px; font-family: Segoe UI; background-color: Gray; color: White; width: 100%">
                                                        <asp:Label ID="lblBillingHeader" runat="server" Text="Procedure Codes">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 100%">
                                            <telerik:RadGrid ID="rgBilling" runat="server" AutoGenerateColumns="False"
                                                AllowSorting="True" DataSourceID="sdsBilling" CellSpacing="0" GridLines="None">
                                                <ValidationSettings CommandsToValidate="PerformInsert,Update" EnableValidation="true"
                                                    ValidationGroup="ValidateBilling" />
                                                <MasterTableView DataKeyNames="pm_visit_proc_id, dx_sequence" HeaderStyle-HorizontalAlign="Center"
                                                    HeaderStyle-Font-Bold="true" EditMode="EditForms" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                    ClientDataKeyNames="dx_sequence" TableLayout="Fixed">
                                                    <CommandItemSettings ShowAddNewRecordButton="true" AddNewRecordText="Add Procedure Code"
                                                        ShowRefreshButton="false" />
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            No Data Entered
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                            InsertText="Save" UpdateText="Update" CancelText="Cancel">
                                                            <ItemStyle HorizontalAlign="Center" Width="50px" Wrap="false" VerticalAlign="Top" />
                                                            <HeaderStyle Width="50px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn UniqueName="cpt" HeaderText="CPT Code" SortExpression="prcCode"
                                                            DataField="prcCode" ItemStyle-Wrap="false" EditFormHeaderTextFormat="" ReadOnly="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblCPTCode" runat="server" SkinID="NoBold" Text='<%#Bind("prcCode") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="300px" Wrap="true" />
                                                            <HeaderStyle HorizontalAlign="Center" Width="300px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn UniqueName="modifier" HeaderText="Modifier" HeaderStyle-Width="100px"
                                                            ItemStyle-Wrap="false" DataField="modCode" SortExpression="modCode" EditFormHeaderTextFormat=""
                                                            ReadOnly="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblModifier" runat="server" Text='<%#Bind("modCode") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="170px" Wrap="true" />
                                                            <HeaderStyle HorizontalAlign="Center" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn UniqueName="quantity" HeaderText="Units" HeaderStyle-Width="40px"
                                                            ItemStyle-Width="70px" ItemStyle-Wrap="false" DataField="units" SortExpression="units"
                                                            EditFormHeaderTextFormat="" ReadOnly="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblQuantity" Text='<%#Bind("units") %>' runat="server" SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn UniqueName="Charge" HeaderText="Charge" ItemStyle-HorizontalAlign="Right"
                                                            ItemStyle-VerticalAlign="Top" SortExpression="amount_charged" EditFormHeaderTextFormat=""
                                                            ReadOnly="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblCharge" runat="server" SkinID="NoBold" Text='<%#Bind("amount_charged", "${0:N2}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn UniqueName="Dxsequence" HeaderText="Diagnosis" DataField="dx_sequence"
                                                            SortExpression="dx_sequence" EditFormHeaderTextFormat="" ReadOnly="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDiagSeq" runat="server" SkinID="NoBold" Text='<%#Bind("dx_sequence") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="70px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" Width="70px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn UniqueName="ExcludeFlag" HeaderText="Excl?" DataField="exclude_flag"
                                                            EditFormHeaderTextFormat="" ReadOnly="true">
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkExcludeFlagDisp" runat="server" Checked='<%#IIf(Eval("exclude_flag") Is DBNull.Value, "False", Eval("exclude_flag")) %>'
                                                        onclick="return DoNotAllowToEdit('', this )" />
                                                            </ItemTemplate>
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ImageUrl="~/Picture/delete.ico"
                                                            Text="Delete" UniqueName="DeleteCommandColumn">
                                                            <HeaderStyle Width="50px" />
                                                            <ItemStyle Width="50px" VerticalAlign="Top" />
                                                        </telerik:GridButtonColumn>
                                                        <telerik:GridTemplateColumn Visible="false" EditFormHeaderTextFormat="" Display="false">
                                                            <EditItemTemplate>
                                                                <table id="tblEditBillingCode" runat="server" width="726px" style="padding-left: 0px;">
                                                                    <tr>
                                                                        <td style="width: 70px; height: 30px; padding-left: 5px" valign="top">
                                                                            <asp:Label ID="lblCPTCode1" runat="server" Text="CPT Code : ">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td style="width: 150px; height: 30px;" valign="top">
                                                                            <telerik:RadComboBox ID="rcbProcCode" runat="server" Height="300px" Width="130px" EmptyMessage="Select" Enabled="true"
                                                                                DropDownWidth="300px" Style="vertical-align: top" AutoPostBack="false" EnableLoadOnDemand="true"
                                                                                OnClientSelectedIndexChanged="rcbProcCode_IndexChanged" DataValueField="prc_code"
                                                                                OnClientTextChange="rcbProcCode_OnClientTextChange" OnClientItemsRequesting="rcbProcCode_OnClientItemsRequesting"
                                                                                OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientDropDownClosing="ComboBox_DropDownClosing"
                                                                                OnClientDropDownOpening="rcbProcCode_dropdownOpening" OnClientBlur="rcbProcCode_OnClientBlur">
                                                                                <ExpandAnimation Type="none" />
                                                                                <CollapseAnimation Type="none" />
                                                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetProcedureCodes" />
                                                                            </telerik:RadComboBox>
                                                                            <asp:ImageButton ID="imgSearchProcCode" runat="server" ImageUrl="~/Picture/view.jpg"
                                                                                Width="20px" Height="21px" ToolTip="Search" OnClientClick="return imgSearchProcCode_OnClientClick(this);" />
                                                                            <span style="vertical-align: top; padding-top: 2px">
                                                                                <asp:Label ID="lblManCPTCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            </span>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvProcCode" runat="server" ControlToValidate="rcbProcCode" ForeColor="Red"
                                                                                ValidationGroup="ValidateBilling" ErrorMessage="Please select CPT Code" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                        <td style="width: 70px; height: 30px; padding-left: 5px" valign="top">
                                                                            <asp:Label ID="lblModifiers" runat="server" Text="Modifiers : ">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td valign="top" style="height: 30px; width: 300px">
                                                                            <telerik:RadComboBox ID="rcbModifier1" runat="server" Width="70px" DropDownWidth="70px" DataTextField="mod_code" DataValueField="mod_code"
                                                                                EmptyMessage="Select" AutoPostBack="false" EnableLoadOnDemand="true" OnClientDropDownClosing="ComboBox_DropDownClosing"
                                                                                OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientItemsRequesting="rcbModifier_OnClientItemsRequesting"
                                                                                OnClientSelectedIndexChanged="modifier1_SelectedIndexChanged"
                                                                                OnClientLoad="Modifier_OnClientLoad" OnClientTextChange="modifier1_SelectedIndexChanged">
                                                                                <ExpandAnimation Type="none" />
                                                                                <CollapseAnimation Type="none" />
                                                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetBillingModifiers" />
                                                                            </telerik:RadComboBox>
                                                                            &nbsp;
                                                        <telerik:RadComboBox ID="rcbModifier2" runat="server" Width="70px" DropDownWidth="70px"
                                                            OnClientDropDownClosing="ComboBox_DropDownClosing" Enabled="false" DataTextField="mod_code" DataValueField="mod_code"
                                                            AutoPostBack="false" EnableLoadOnDemand="true" EmptyMessage="Select" OnClientItemsRequesting="rcbModifier_OnClientItemsRequesting"
                                                            OnClientSelectedIndexChanged="modifier2_SelectedIndexChanged"
                                                            OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientTextChange="modifier2_SelectedIndexChanged">
                                                            <ExpandAnimation Type="none" />
                                                            <CollapseAnimation Type="none" />
                                                            <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetBillingModifiers" />
                                                        </telerik:RadComboBox>
                                                                            &nbsp;
                                                        <telerik:RadComboBox ID="rcbModifier3" runat="server" Width="70px" DropDownWidth="70px"
                                                            OnClientDropDownClosing="ComboBox_DropDownClosing" DataTextField="mod_code" DataValueField="mod_code"
                                                            AutoPostBack="false" EnableLoadOnDemand="true" Enabled="false" OnClientTextChange="modifier3_SelectedIndexChanged"
                                                            EmptyMessage="Select" OnClientItemsRequesting="rcbModifier_OnClientItemsRequesting"
                                                            OnClientSelectedIndexChanged="modifier3_SelectedIndexChanged" OnClientItemsRequested="rcb_OnClientItemsRequested">
                                                            <ExpandAnimation Type="none" />
                                                            <CollapseAnimation Type="none" />
                                                            <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetBillingModifiers" />
                                                        </telerik:RadComboBox>
                                                                            &nbsp;
                                                        <telerik:RadComboBox ID="rcbModifier4" runat="server" Width="70px" AutoPostBack="false" Enabled="false"
                                                            EnableLoadOnDemand="true" EmptyMessage="Select" DropDownWidth="70px" OnClientItemsRequesting="rcbModifier_OnClientItemsRequesting"
                                                            DataTextField="mod_code" DataValueField="mod_code"
                                                            OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientDropDownClosing="ComboBox_DropDownClosing">
                                                            <ExpandAnimation Type="none" />
                                                            <CollapseAnimation Type="none" />
                                                            <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetBillingModifiers" />
                                                        </telerik:RadComboBox>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td style="width: 70px; height: 30px; padding-left: 5px" valign="top">
                                                                            <asp:Label ID="lblDiagnosis" runat="server" Text="Diagnosis : ">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td valign="top" style="width: 150px; height: 30px;">
                                                                            <telerik:RadTextBox ID="rtbDiagSeq" Width="130px" runat="server" onkeydown="rtbDiagSeq_KeyDown(event,this)"
                                                                                ClientEvents-OnValueChanging="rtbDiagSeq_OnValueChanging" ToolTip="Format : 1, 2, 3, 4"
                                                                                MaxLength="30" Text='<%#Bind("dx_sequence") %>'>
                                                                            </telerik:RadTextBox>
                                                                            <asp:Label ID="lblManDiagnosis" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvDxSequence" runat="server" ControlToValidate="rtbDiagSeq" ForeColor="Red"
                                                                                ValidationGroup="ValidateBilling" ErrorMessage="Please enter  Diagnosis" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                            <asp:CustomValidator ID="cusDiagSeq" runat="server" ControlToValidate="rtbDiagSeq" 
                                                                                ClientValidationFunction="rtbDiagSeq_clientValidateFunction" ValidationGroup="ValidateBilling"
                                                                                ForeColor="Red" Display="Dynamic" ErrorMessage="Please enter correct format">
                                                                            </asp:CustomValidator>
                                                                            <asp:Label ID="lblValidate" runat="server" ForeColor="Red" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 70px; height: 30px; padding-left: 5px" valign="top">
                                                                            <asp:Label ID="lblUnits" runat="server" Text="Units : ">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td valign="top" style="height: 30px; width: 300px">
                                                                            <telerik:RadNumericTextBox ID="rntbQuantity" runat="server" Type="Number" Width="100px"
                                                                                NumberFormat-DecimalDigits="0" MinValue="0" Text='<%#Bind("units") %>' MaxLength="4"
                                                                                NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey" ToolTip="Format : 1234">
                                                                            </telerik:RadNumericTextBox>
                                                                            <asp:Label ID="lblManQuantity" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvQuantity" runat="server" ControlToValidate="rntbQuantity" ForeColor="Red"
                                                                                ValidationGroup="ValidateBilling" ErrorMessage="Please enter Units" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                            <asp:RangeValidator ID="rvNumberofHours" runat="server" ControlToValidate="rntbQuantity" ForeColor="Red"
                                                                                ValidationGroup="ValidateBilling" ErrorMessage="Please enter valid units" MinimumValue="0"
                                                                                MaximumValue="9999" Display="Dynamic" Type="Double"></asp:RangeValidator>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td style="width: 70px; height: 40px; padding-left: 5px" valign="top">
                                                                            <asp:Label ID="lblEditCharge" runat="server" Text="Charge : ">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td valign="top" style="width: 150px; height: 40px;">
                                                                            <telerik:RadNumericTextBox ID="rntbCharge" Type="Currency" runat="server" Width="130px"
                                                                                MaxLength="13" Culture="en-US" NumberFormat-DecimalDigits="2" MinValue="0" Style="text-align: right"
                                                                                Value="0" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadNumericTextBox>
                                                                            <br />
                                                                            <asp:RangeValidator ID="rvCharge" runat="server" ControlToValidate="rntbCharge" ValidationGroup="ValidateBilling"
                                                                                ErrorMessage="Please enter valid Charge" MinimumValue="0" MaximumValue="9999999999.99"
                                                                                Display="Dynamic" Type="Double"></asp:RangeValidator>
                                                                            <asp:HiddenField ID="hfCharge" runat="server" Value='<%#Bind("amount_charged") %>' />
                                                                        </td>
                                                                        <td style="width: 70px; height: 40px; padding-left: 5px;" valign="top">
                                                                            <asp:Label ID="lblExclude" runat="server" Text="Exclude ?">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td style="height: 40px; width: 300px" valign="top" colspan="3">
                                                                            <asp:CheckBox ID="chkEdiExclude" runat="server" onclick="return chkEdiExclude_CheckBoxChecked(this);"
                                                                                Checked='<%#IIf(Eval("exclude_flag") Is DBNull.Value, "False", Eval("exclude_flag")) %>'></asp:CheckBox>
                                                                            &nbsp; &nbsp;
                                                                            <asp:HiddenField ID="hfAMAFlag" runat="server" Value='<%#Bind("ama_flag") %>' />

                                                                            <span style="vertical-align: top;">
                                                                                <asp:Label ID="lblReasonCodes" runat="server" Text="Reason Code:" SkinID="none" Font-Bold="true" Style="vertical-align: top; padding-bottom: 10px"></asp:Label>&nbsp;&nbsp;
                                                                            </span>
                                                                            <span style="vertical-align: top;">
                                                                                <telerik:RadComboBox ID="rcbReasonCodes" runat="server" DataSourceID="sdsReasonCodes"
                                                                                    HighlightTemplatedItems="true" EnableItemCaching="true" EmptyMessage="Select"
                                                                                    Height="350px" AllowCustomText="false" AppendDataBoundItems="true"
                                                                                    EnableVirtualScrolling="true" DataTextField="ALLOCATION_CODE" Enabled="false"
                                                                                    Width="150px" DataValueField="CLM_ALLOC_ID" DropDownWidth="250px" Style="vertical-align: top">
                                                                                    <Items>
                                                                                        <telerik:RadComboBoxItem Value="" Text="" Selected="true" />
                                                                                    </Items>
                                                                                    <HeaderTemplate>
                                                                                        <table>
                                                                                            <tr>
                                                                                                <td align="left" style="width: 100px; white-space: nowrap">
                                                                                                    <asp:Label ID="lblHdrAllocCode" runat="server" Text="Code"></asp:Label>
                                                                                                </td>
                                                                                                <td align="left" style="width: 200px;">
                                                                                                    <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                                                                </td>
                                                                                            </tr>
                                                                                        </table>
                                                                                    </HeaderTemplate>
                                                                                    <ItemTemplate>
                                                                                        <table>
                                                                                            <tr>
                                                                                                <td style="width: 100px;">
                                                                                                    <asp:Label ID="lblAllocationCode" runat="server" SkinID="NoBold" Text='<%# Eval("allocation_code") %>'></asp:Label>
                                                                                                </td>
                                                                                                <td style="width: 200px;">
                                                                                                    <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("Description") %>'></asp:Label>
                                                                                                </td>
                                                                                            </tr>
                                                                                        </table>
                                                                                    </ItemTemplate>
                                                                                </telerik:RadComboBox>
                                                                            </span>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td align="center" colspan="4" style="padding-top: 3px;">
                                                                            <asp:ImageButton ID="imgBtnInsert" runat="server" CommandName='<%# IIf((TypeOf (Container) Is GridEditFormInsertItem), "PerformInsert", "Update")%>'
                                                                                Height="15px" ImageUrl="~/Picture/Update.gif" ToolTip="Save" CausesValidation="true" OnClientClick="return imgBtnInsert_OnClientClick(this);" />
                                                                            <asp:ImageButton ID="imgBtnCancel" runat="server" CommandName='Cancel' Height="15px"
                                                                                ImageUrl="~/Picture/Cancel.Gif" ToolTip="Cancel" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </EditItemTemplate>
                                                            <ItemStyle VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                    <EditFormSettings CaptionFormatString="<b>Edit details for : {0}<b>" CaptionDataField="prcCode"
                                                        ColumnNumber="4">
                                                        <FormTableItemStyle Wrap="false" />
                                                        <FormCaptionStyle />
                                                        <FormMainTableStyle GridLines="None" CellSpacing="0" Width="100%" CellPadding="0"
                                                            Height="100%" />
                                                        <FormTableStyle CellSpacing="0" Height="100%" Width="100%" />
                                                        <FormTableAlternatingItemStyle Wrap="False"></FormTableAlternatingItemStyle>
                                                        <FormStyle Width="100%"></FormStyle>
                                                        <EditColumn UpdateText="Save" UniqueName="EditCommandColumn1" CancelText="Cancel"
                                                            ButtonType="ImageButton" Visible="false" Display="false">
                                                        </EditColumn>
                                                        <FormTableButtonRowStyle HorizontalAlign="Center" VerticalAlign="Top"></FormTableButtonRowStyle>
                                                    </EditFormSettings>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsBilling" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
                                        </td>
                                    </tr>
                                     <tr>
                                        <td style="align-items:center">
                                           <telerik:RadButton ID="rbComplete" ToolTip="Complete" runat="server" Text="Complete " AutoPostBack="false"
                                                Width="70px" TabIndex="13"  Style="margin-left: 400px;" OnClientClicked="rbComplete_OnClientClicked"  >
                                            </telerik:RadButton> 
                                        </td>
                                    </tr>
                                </table>
                                <table id="tblError" runat="server" style="vertical-align: top; width: 100%">
                                    <tr>
                                        <td align="center">
                                            <asp:Label ID="lblError" runat="server" ForeColor="Red" BackColor="White">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                                <asp:SqlDataSource ID="sdsReasonCodes" runat="server"  ProviderName="System.Data.OracleClient" 
                                    SelectCommand="SELECT
                                                    clm_alloc_id
                                                    , allocation_code
                                                    , description
                                                    , client_exclude_reason_flag
                                                    FROM
                                                    claim_allocation_codes
                                                    WHERE
                                                    client_exclude_reason_flag = 'Y'
                                            UNION ALL
                                                        SELECT
                                                        clm_alloc_id
                                                        , allocation_code
                                                        , description
                                                            , client_exclude_reason_flag
                                                    FROM
                                                            claim_allocation_codes cac
                                                            JOIN amd_claim_details acd    ON    ( acd.amd_writeoff_code = cac.allocation_code )
                                                    WHERE
                                                            acd.pm_visit_proc_id = :P_PM_VISIT_PROC_ID
                                                            AND client_exclude_reason_flag = 'N'  
                                                    ORDER BY
                                                    allocation_code">
                                    <SelectParameters>
                                        <asp:ControlParameter ControlID="hfPmVisitProcId" PropertyName="Value" Name="P_PM_VISIT_PROC_ID" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
    <tr>
        <td>
            <asp:HiddenField ID="hfProvGrpId" runat="server" />
            <asp:HiddenField ID="hfICDType" runat="server" />
            <asp:HiddenField ID="hfSourceKeyID" runat="server" />
            <asp:HiddenField ID="hfBillStuId" runat="server" />
            <asp:HiddenField ID="hfNutritionBillingFlag" runat="server" Value="N" />
            <asp:HiddenField ID="hfExcludeFlag" runat="server" />
            <asp:HiddenField ID="hfCounGrpAppt" runat="server" />
            <asp:HiddenField ID="hfHcId" runat="server" />
            <asp:HiddenField ID="hfKamsId" runat="server" />
            <asp:HiddenField ID="hfClaimId" runat="server" />
            <asp:HiddenField ID="hfDOB" runat="server" />
            <asp:HiddenField ID="hfNoShowFlag" runat="server" />
            <asp:HiddenField ID="hfPmVisitProcId" runat="server" />
            <asp:HiddenField ID="hfSelectedGrpID" runat="server" />
            <asp:HiddenField ID="hfptyid" runat="server" />
            <asp:HiddenField ID="hfattid" runat="server" />
            <asp:HiddenField ID="hfStudentName" runat="server" />
            <asp:HiddenField ID="hfTrmtId" runat="server" />
            <asp:HiddenField ID="hfStudentId" runat="server" />
            <asp:HiddenField ID="hfHcName" runat="server" />
            <asp:HiddenField ID="hfAssessDate" runat="server" />
            <asp:HiddenField ID="hfDxId" runat="server" />
            <asp:HiddenField ID="hfDxMode" runat="server" />
            <asp:HiddenField ID="hfKamsStatus" runat="server" />
        </td>
    </tr>
    <tr>
        <td style="width: 100%;">
            <telerik:RadWindow ID="rwInsurance" Title="Insurance Info" runat="server" Modal="true" KeepInScreenBounds="true"
                Behaviors="Close, Move" VisibleStatusbar="false" Width="1010px" Height="650px">
                <ContentTemplate>
                    <div id="divKAMSInsurance" runat="server">
                        <uc:uckamsinsurance id="ucKAMSInsurance" runat="server" />
                    </div>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
    <tr>
        <td style="width: 100%;">
            <telerik:RadWindow ID="rwInjuryDetails" runat="server" Modal="true" KeepInScreenBounds="true"
                Behaviors="Close, Move" VisibleStatusbar="false" Width="1100px" Height="660px">
                <ContentTemplate>
                    <div id="divInjury" runat="server">
                        <uc:uckamsinjury id="ucKAMSInjury" runat="server" />
                    </div>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
    <tr>
        <td style="width: 100%;">
            <div>
                <uc:ucicdgem id="ucICDGem" runat="server" />
            </div>

        </td>
    </tr>
    <tr>
        <td>
            <asp:Button ID="btnFire" runat="server" Style="display: none;" />
        </td>
    </tr>
</table>





