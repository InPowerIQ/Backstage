<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucBillingCodes.ascx.vb"
    Inherits="Tools_ucBillingCodes" %>
<telerik:RadScriptBlock ID="rsbBilling" runat="server">
    <script type="text/javascript">
        function rwBillingCodes_OnClientClose(sender, args) {
            document.getElementById("<%= hfHcIdBC.ClientID %>").value = "";
            document.getElementById("<%= hfAppSource.ClientID %>").value = "";
            document.getElementById("<%= hfSourceKeyID.ClientID %>").value = "";
            document.getElementById("<%= hfCounGrpAppt.ClientID %>").value = "";
            document.getElementById("<%= hfBillStuID.ClientID %>").value = "";
            document.getElementById("<%= hfNoShowFlag.ClientID %>").value = "";
            document.getElementById("<%= hfApptId.ClientID %>").value = "";
            sender.VisibleOnPageLoad = false;
        }
        var CbValue1 = "";
        var CbValue2 = "";
        var CbValue3 = "";
        var CbValue4 = "";
        var CbValue5 = "";
        var CbValue6 = "";
        var CbValue7 = "";
        var CbValue8 = "";
        var CbValue9 = "";
        var CbValue10 = "";
        var CbValue11 = "";
        var CbValue12 = "";

        function rbCancelBilling_OnClientClicked(sender, args) {
            $find("<%= rtbThisClaimNotes.ClientID %>").clear();
            $find("<%= rtbPayerControlnum.ClientID %>").clear();
            $find("<%= rtbBCCorrectedNotes.ClientID %>").clear();
            $find("<%= rtbClaimNotes.ClientID %>").clear();
            $find("<%= rcbBillAction.ClientID %>").clearSelection();
            $find("<%= rwBillingCodes.ClientID %>").close();

        }
        function rwBillingCodes_OnClientShow(sender, args) {
            CbValue1 = $find("<%= rcbDiagnosis1.ClientID %>").get_value();
            CbValue2 = $find("<%= rcbDiagnosis2.ClientID %>").get_value();
            CbValue2 = $find("<%= rcbDiagnosis3.ClientID %>").get_value();
            CbValue4 = $find("<%= rcbDiagnosis4.ClientID %>").get_value();
            CbValue5 = $find("<%= rcbDiagnosis5.ClientID %>").get_value();
            CbValue6 = $find("<%= rcbDiagnosis6.ClientID %>").get_value();
            CbValue7 = $find("<%= rcbDiagnosis7.ClientID %>").get_value();
            CbValue8 = $find("<%= rcbDiagnosis8.ClientID %>").get_value();
            CbValue9 = $find("<%= rcbDiagnosis9.ClientID %>").get_value();
            CbValue10 = $find("<%= rcbDiagnosis10.ClientID %>").get_value();
            CbValue11 = $find("<%= rcbDiagnosis11.ClientID %>").get_value();
            CbValue12 = $find("<%= rcbDiagnosis12.ClientID %>").get_value();
        }

        function imgSearchDx_OnClientClick(dropDownID) {
            rcbDx = $find(dropDownID);
            if (rcbDx.get_text() == "" || rcbDx.get_text() == "Select") {
                alert("Please type diagnosis code or description");
            }
            else {
                //                dxMode = "d";
                rcbDx.get_attributes().setAttribute("dxMode", "d");
                dxCodeReq = "btnSelect";
                rcbDx.showDropDown();
            }

            return false;
        }

        //------------------Diagnosis Codes---------------------------//
        var primary = "f";
        var dia2 = "f";
        var dia3 = "f";
        var dia4 = "f";
        var primaryflag = "N";
        var dia2flag = "N";
        var dia3flag = "N";
        var dia4flag = "N";

        var dxCodeReq = "";
        var rcbDiagnosis1, rcbDiagnosis2, rcbDiagnosis3, rcbDiagnosis4;
        var rcbDiagnosis1Val, rcbDiagnosis2val, rcbDiagnosis3val, rcbDiagnosis4val;

        //To search primary diagnosis from main level table on button click
        var dxMode = "f";



        //enable disable diagnosis codes combo boxes based on previous combo box values
        function Diagnosis_OnClientLoad(sender, args) {
            sender.get_attributes().setAttribute("dxMode", "f");
        }


        function rcbDx_OnClientItemsRequesting(sender, args) {

            args.get_context()["hc_id"] = document.getElementById("<%= hfHcIdBC.ClientID %>").value;
            args.get_context()["Combo"] = sender.get_attributes().getAttribute("dxMode");
            if (document.getElementById("<%= hfICDType.ClientID %>").value == "ICD09") {
                args.get_context()["Type"] = "ICD09";
            }
            else {
                args.get_context()["Type"] = "ICD10";
            }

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

        function rcbDx_OnClientItemsRequested(sender, args) {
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
            var oldCbValue = "CbValue" + ComboItem
            var InitalValue = window[oldCbValue];
            var EnableItem = Number(ComboItem) + 1;
            if (sender.get_value() != "") {
                $find(sender.get_id().split("rcbDiagnosis")[0] + "rcbDiagnosis" + String(EnableItem)).enable();
                var inputElement = sender.get_inputDomElement();
                if (InitalValue != sender.get_value()) {
                    inputElement.style.backgroundColor = "yellow";
                    // inputElement.style.textAlign = "center";
                }
                else {
                    inputElement.style.backgroundColor = "";
                    //   inputElement.style.textAlign = "center";
                }
            }
            else {
                for (var item = Number(ComboItem) + 1; item <= 12; item++) {
                    $find(sender.get_id().split("rcbDiagnosis")[0] + "rcbDiagnosis" + String(item)).disable();
                    $find(sender.get_id().split("rcbDiagnosis")[0] + "rcbDiagnosis" + String(item)).clearSelection();
                    $find(sender.get_id().split("rcbDiagnosis")[0] + "rcbDiagnosis" + String(item)).set_emptyMessage("Select");
                }
            }
        }

        //------------------Procedure Codes---------------------------//

        var prcCodeflag = "N"
        var procCode = "No";
        var rcbProcCode, cusDiagSeq, chkEdiExclude, rtbDiagSeq;
        var rcbModifier1, rcbModifier2, rcbModifier3, rcbModifier4;
        var rcbModifier1val, rcbModifier2val, rcbModifier3val, rcbModifier4val, chkAccident, rdpAccidentDate;



        //To validate the diagnosis text box in grid based on diagnosis code values


        function FindDXCodeExits(l_dxCodeArray, l_currentCode) {
            var result = false;
            for (var rowInd = 0; rowInd < l_dxCodeArray.length; rowInd++) {
                if (l_dxCodeArray[rowInd] == l_currentCode)
                    result = true;
            }
            return result;
        }

        //To check the format of diagnosis text box

        function RestrictEnterKey(sender, args) {

            if (args.get_keyCode() == 13) {
                args.set_cancel(true);
            }
        }




        //to check the diagnosis codes are valid on save button click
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

            if ($find("<%= rcbBillAction.ClientID %>").get_value() == "") {
                alert("Please Select Contact Method")
                args.set_cancel(true);
                return false;
            }
            if (($find("<%= rtbPayerControlnum.ClientID %>").get_value()).trim() == "") {
                alert("Please enter Payer Control #")
                args.set_cancel(true);
                return false;
            }
            if (($find("<%= rtbClaimNotes.ClientID %>").get_value()).trim() == "") {
                alert("Please enter Notes")
                args.set_cancel(true);
                return false;
            }


            if (!(Page_ClientValidate("ValidateDiagnosisCode"))) {
                args.set_cancel(true);
            }

        }


        function rcbProcCode_OnClientBlur(sender, args) {
            if (sender.findItemByValue(sender.get_text()) != null)
                sender.findItemByValue(sender.get_text()).select();
        }
        //Gem Rad Window

        function rbMore1_Click(sender, args) {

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
        }

        function imgGem_OnClientClick(sender) {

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
            args.get_context()["hc_id"] = document.getElementById("<%= hfHcIdBC.ClientID %>").value;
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
            }

        }

        // To set value for charge amount based on selected cpt code
        function rcbProcCode_IndexChanged(sender, args) {

            var code = sender.get_value();
            chkEdiExclude = document.getElementById(sender.get_id().replace("rcbProcCode", "chkEdiExclude"));
            rtbDiagSeq = $find(sender.get_id().replace("rcbProcCode", "rtbDiagSeq"));
            cusDiagSeq = document.getElementById(sender.get_id().replace("rcbProcCode", "cusDiagSeq"));
            //  sender.set_text(code);
            sender.set_value(code);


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
                        //                        if (args.get_item().get_attributes()._data.self_pay_discount != "0") {
                        //                            chkEdiExclude.checked = true;
                        //                        }
                        //                        else {
                        //                            chkEdiExclude.checked = false;
                        //                        }
                    }
                }
                else {
                    $find(sender.get_id().replace("rcbProcCode", "rntbCharge")).set_value("0");
                }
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
        }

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
        }

        function rtbDiagSeq_KeyPress(sender, args) {
            if ((args.get_keyCode() != 8) && (args.get_keyCode() != 9) && (args.get_keyCode() != 46)) {
                var textEntered = sender.get_value() + args.get_keyCharacter();

                var rgBillingID = "<%= rgBilling.ClientID %>";

                if (args.get_keyCode() == 44 && textEntered.split(",").length > 4) {
                    alert("Please, limit the pointer to four DX codes.");
                    args.set_cancel(true);
                }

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
                        if ((DiagSeq.split(",")[item] <= 12) && (DiagSeq.split(",")[item] > 0)) {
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

        function rcbModifier1_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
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



        function rgBilling_OnCommand(sender, args) {
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {

                if (!Page_ClientValidate("ValidateBilling")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }

        }

        function RestrictEnterKey(sender, args) {

            if (args.get_keyCode() == 13) {
                args.set_cancel(true);
            }
        }

        function cbBCCorrected_clicked(sender) {
            if (sender.checked == true) {
                document.getElementById("<%= tdCorrNoteslbl.ClientID %>").style.display = "";
                $find("<%= rtbBCCorrectedNotes.ClientID %>").set_visible(true);
            }
            else {
                document.getElementById("<%= tdCorrNoteslbl.ClientID %>").style.display = "none";
                $find("<%= rtbBCCorrectedNotes.ClientID %>").set_visible(false);
            }
            //            ResizeARWindow();
        }



        function rcbBillAction_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
        }


        function rcbBillAction_OnClientItemsRequesting(sender, args) {

            args.get_context()["pm_ar_queue_txn_id"] = document.getElementById("<%= hfARTxnID.ClientID %>").value;
        }

        ////////////////// ICD-Changes ////////////


        function ucICDGem() {
            icd = "f";
            if (document.getElementById("<%= hfICDType.ClientID %>").value == "ICD09") {
                document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[1].checked = true;
            }

            if (document.getElementById("<%= hfICDType.ClientID %>").value == "ICD10") {
                document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[0].checked = true;
            }
            $find("<%= rgICDGEM.ClientID %>").clearSelectedItems();
            $find("<%= rcbICD.ClientID %>").clearSelection();
            $find("<%= rcbICD.ClientID %>").set_emptyMessage("Select");
            document.getElementById("<%= trICDGEMGrid.ClientID %>").style.display = "none";

            $find("<%= rwGemClick.ClientID %>").show();

        }

        function imgICDSearch_OnClientClick(sender, args) {

            rcbICD = $find("<%=rcbICD.ClientID %>");

            if (rcbICD.get_text() == "" || rcbICD.get_text() == "Select") {
                alert("Please type diagnosis code or description");
            } else {
                icd = "d";
                dxCodeReq = "btnSelect";
                rcbICD.showDropDown();
            }

            return false;
        }

        function rbFindbtn_click(sender, args) {

            rcbICD = $find("<%=rcbICD.ClientID %>");

            if (rcbICD.get_text() == "" || rcbICD.get_text() == "Select") {
                alert("Please type diagnosis code or description");
            }

            var ICDType;
            if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[1].checked == true) {
                ICDType = "ICD10";
            }
            else {
                ICDType = "ICD09";
            }

            wsPreAuthQueue.GetMappedCodes($find("<%=rcbICD.ClientID %>").get_value(), ICDType, mappedCodeSuccess, mappedCodeFailure)
        }
        function mappedCodeSuccess(ICDlist) {
            var rgICDGEM = $find("<%= rgICDGEM.ClientID %>").get_masterTableView();
            if (ICDlist.length > 0) {
                if (ICDlist[0].ErrMsg == "SUCCESS") {
                    var rgICDGEM = $find("<%= rgICDGEM.ClientID %>").get_masterTableView();

                    if (document.getElementById("<%= hfICDType.ClientID %>").value == "ICD09") {
                        if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[1].checked == true) {
                            rgICDGEM.showColumn(0);
                        }

                        if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[0].checked == true) {
                            rgICDGEM.hideColumn(0);
                        }
                    }
                    if (document.getElementById("<%= hfICDType.ClientID %>").value == "ICD10") {
                        if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[1].checked == true) {
                            rgICDGEM.hideColumn(0);
                        }

                        if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[0].checked == true) {
                            rgICDGEM.showColumn(0);
                        }
                    }
                    rgICDGEM.set_dataSource(ICDlist);
                    rgICDGEM.dataBind();

                }
                else {
                    alert(ICDlist[0].ErrMsg);
                }
            }
            else {
                rgICDGEM.set_dataSource([]);
                rgICDGEM.dataBind();
                rgICDGEM_OnGridCreated()

            }


            document.getElementById("<%= trICDGEMGrid.ClientID %>").style.display = "";
            $find("<%= rwGemClick.ClientID %>").show();
            rgICDGEM_OnGridCreated();
        }
        function mappedCodeFailure(ICDlist) {
            alert(ICDlist[0].ErrMsg);
        }

        function rgICDGEM_OnGridCreated() {
            var scrollArea = $find("<%= rgICDGEM.ClientID %>").GridDataDiv;

            var dataHeight = $find("<%= rgICDGEM.ClientID %>").get_masterTableView().get_element().clientHeight;
            if (dataHeight < 500) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = "500px";
            }

        }

        function rgICDGEM_OnRowSelected(sender, args) {

            if (document.getElementById("<%= hfHcIdBC.ClientID %>").value != "Template") {
                var hfSelICDValue = args.getDataKeyValue("Code");
                var SelICDDesc = args.getDataKeyValue("Codedescription");

                $find("<%= rwGemClick.ClientID %>").close();
                BindCodes(hfSelICDValue, SelICDDesc);
            }

        }

        function GetRadioButtonListSelectedValue(radioButtonList) {
            icd = "f";
            var rgICDGEM = $find("<%= rgICDGEM.ClientID %>").get_masterTableView();
            if (document.getElementById("<%= hfICDType.ClientID %>").value == "ICD09") {
                if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[1].checked == true) {
                    rgICDGEM.showColumn(0);
                }

                if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[0].checked == true) {
                    rgICDGEM.hideColumn(0);
                }
            }
            if (document.getElementById("<%= hfICDType.ClientID %>").value == "ICD10") {
                if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[1].checked == true) {
                    rgICDGEM.hideColumn(0);
                }

                if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[0].checked == true) {
                    rgICDGEM.showColumn(0);
                }
            }
            $find("<%= rcbICD.ClientID %>").clearSelection();
            $find("<%= rcbICD.ClientID %>").set_emptyMessage("Select");
            rgICDGEM.set_dataSource([]);
            rgICDGEM.dataBind();
            // rgICDGEM_OnGridCreated()
        }
        function rcbICD_OnClientItemsRequested(sender, args) {
            dxCodeReq = "";
        }
        function rcbICD_OnClientDropDownOpening(sender, args) {
            if (icd != "d") {
                icdflag = "Y";
            }
            sender.trackChanges();
            sender.get_items().clear();
            sender.commitChanges();

            sender.requestItems();
        }

        function rcbICD_OnClientItemsRequesting(sender, args) {

            args.get_context()["hc_id"] = document.getElementById("<%= hfHcIdBC.ClientID %>").value;
            args.get_context()["Combo"] = icd;

            if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[1].checked == true) {
                args.get_context()["Type"] = "ICD10";
            }
            else {
                args.get_context()["Type"] = "ICD09";
            }

            if (dxCodeReq != "btnSelect") {

                if (icdflag == "Y") {
                    args.get_context()["Text"] = "Select";
                    icdflag = "N";
                }
                else {
                    if (sender.get_text().indexOf("-") > -1) {
                        args.get_context()["Text"] = sender.get_text().split(" - ")[1];
                    }
                    else {
                        args.get_context()["Text"] = sender.get_text();
                    }
                }
            }

            else {

                if (sender.get_text().indexOf("-") > -1) {
                    args.get_context()["Text"] = sender.get_text().split(" - ")[1];
                }
                else {
                    args.get_context()["Text"] = sender.get_text();
                }
            }

            if (icd == "d" && sender.get_text().length == 0) {
                args.set_cancel(true);
            }

        }

    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow ID="rwBillingCodes" runat="server" Behaviors="Move,Resize" Modal="true"
    Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true" OnClientShow="rwBillingCodes_OnClientShow"
    Width="800px" OnClientClose="rwBillingCodes_OnClientClose" VisibleOnPageLoad="false"
    Title="Billing Codes" Height="520px">
    <ContentTemplate>
        <table id="tblBillingCodes" runat="server" style="vertical-align: top; width: 726px">
            <tr id="trBilling" runat="server">
                <td colspan="2">
                    <table>
                        <tr>
                            <td valign="top">
                                <table id="tblDxCodesHeading" runat="server" width="732px">
                                    <tr>
                                        <td align="center" style="padding-top: 2px; font-family: Segoe UI; background-color: Gray;
                                            color: White; width: 732">
                                            <asp:Label ID="lblDiagnosisHeader" runat="server" Text="Diagnosis Codes">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table id="tblDxCodes" runat="server">
                                    <tr>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblPrimaryDiag" runat="server" Text="DX 1:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis1" runat="server" MarkFirstMatch="false" EnableVirtualScrolling="true"
                                                Width="270px" AutoPostBack="false" Height="300px" EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" EmptyMessage="Select" Enabled="true"
                                                OnClientDropDownOpening="rcbDx_OnClientDropDownOpening" OnClientLoad="Diagnosis_OnClientLoad"
                                                OnClientItemsRequested="rcbDx_OnClientItemsRequested" OnClientItemsRequesting="rcbDx_OnClientItemsRequesting"
                                                AllowCustomText="false" TabIndex="1" Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx1" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                ToolTip="Search" Height="21px" />
                                            <span style="vertical-align: top; padding-top: 2px">
                                                <asp:Label ID="lblManDiagnosisCode" runat="server" Text="*" ForeColor="Red" Style="vertical-align: top"></asp:Label>
                                            </span>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvDiagnosisCodes" runat="server" ControlToValidate="rcbDiagnosis1"
                                                ForeColor="Red" ValidationGroup="ValidateDiagnosisCode" ErrorMessage="Please select Diagnosis Code"
                                                Display="Dynamic" InitialValue=""></asp:RequiredFieldValidator>
                                        </td>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDiag2" runat="server" Text="DX 2:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis2" runat="server" Width="270px" Enabled="false"
                                                Height="300px" MarkFirstMatch="false" EnableVirtualScrolling="true" AutoPostBack="false"
                                                EnableLoadOnDemand="true" EmptyMessage="Select" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" AllowCustomText="false" TabIndex="2"
                                                Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx2" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                Height="21px" ToolTip="Search" />
                                        </td>
                                    </tr>
                                    <tr id="trVisitDiag1" runat="server">
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDiag3" runat="server" Text="DX 3:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis3" runat="server" AutoPostBack="false" MarkFirstMatch="false"
                                                EnableVirtualScrolling="true" Width="270px" Height="300px" Enabled="false" EmptyMessage="Select"
                                                EnableLoadOnDemand="true" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" AllowCustomText="false" TabIndex="3"
                                                Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx3" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                Height="21px" ToolTip="Search" />
                                        </td>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDiag4" runat="server" Text="DX 4:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis4" runat="server" Width="270px" Height="300px"
                                                Enabled="false" MarkFirstMatch="false" EnableVirtualScrolling="true" AutoPostBack="false"
                                                EnableLoadOnDemand="true" EmptyMessage="Select" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" AllowCustomText="false" TabIndex="4"
                                                Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx4" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                Height="21px" ToolTip="Search" />
                                        </td>
                                    </tr>
                                    <tr id="trDx5to6" runat="server" style="display: none">
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDx5" runat="server" Text="DX 5:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis5" runat="server" AutoPostBack="false" MarkFirstMatch="false"
                                                EnableVirtualScrolling="true" Width="270px" Height="300px" Enabled="false" EmptyMessage="Select"
                                                EnableLoadOnDemand="true" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" AllowCustomText="false" TabIndex="5"
                                                Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx5" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                Height="21px" ToolTip="Search" />
                                        </td>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDx6" runat="server" Text="DX 6:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis6" runat="server" Width="270px" Enabled="false"
                                                Height="300px" MarkFirstMatch="false" EnableVirtualScrolling="true" AutoPostBack="false"
                                                EnableLoadOnDemand="true" EmptyMessage="Select" AllowCustomText="false" TabIndex="6"
                                                OnClientDropDownOpening="rcbDx_OnClientDropDownOpening" OnClientLoad="Diagnosis_OnClientLoad"
                                                OnClientItemsRequested="rcbDx_OnClientItemsRequested" OnClientItemsRequesting="rcbDx_OnClientItemsRequesting"
                                                OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged" OnClientTextChange="rcbDiagnosis1_IndexChanged"
                                                Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx6" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                Height="21px" ToolTip="Search" />
                                        </td>
                                    </tr>
                                    <tr id="trDx7to8" runat="server" style="display: none">
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDx7" runat="server" Text="DX 7:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis7" runat="server" AutoPostBack="false" MarkFirstMatch="false"
                                                EnableVirtualScrolling="true" Width="270px" Height="300px" Enabled="false" EmptyMessage="Select"
                                                EnableLoadOnDemand="true" AllowCustomText="false" TabIndex="7" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx7" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                Height="21px" ToolTip="Search" />
                                        </td>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDx8" runat="server" Text="DX 8:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis8" runat="server" Width="270px" Height="300px"
                                                Enabled="false" MarkFirstMatch="false" EnableVirtualScrolling="true" AutoPostBack="false"
                                                EnableLoadOnDemand="true" EmptyMessage="Select" AllowCustomText="false" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" TabIndex="8" Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx8" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                Height="21px" ToolTip="Search" />
                                        </td>
                                    </tr>
                                    <tr id="trDx9to10" runat="server" style="display: none">
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDX9" runat="server" Text="DX 9:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis9" runat="server" AutoPostBack="false" MarkFirstMatch="false"
                                                EnableVirtualScrolling="true" Width="270px" Height="300px" Enabled="false" EmptyMessage="Select"
                                                EnableLoadOnDemand="true" AllowCustomText="false" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" TabIndex="9" Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx9" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                Height="21px" ToolTip="Search" />
                                        </td>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDX10" runat="server" Text="DX 10:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis10" runat="server" Width="270px" Enabled="false"
                                                Height="300px" MarkFirstMatch="false" EnableVirtualScrolling="true" AutoPostBack="false"
                                                EnableLoadOnDemand="true" EmptyMessage="Select" AllowCustomText="false" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" TabIndex="10" Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx10" runat="server" ImageUrl="~/Picture/view.jpg"
                                                Width="20px" Height="21px" ToolTip="Search" />
                                        </td>
                                    </tr>
                                    <tr id="trDx11to12" runat="server" style="display: none">
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDX11" runat="server" Text="DX 11:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis11" runat="server" AutoPostBack="false" MarkFirstMatch="false"
                                                EnableVirtualScrolling="true" Width="270px" Height="300px" Enabled="false" EmptyMessage="Select"
                                                EnableLoadOnDemand="true" AllowCustomText="false" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDiagnosis1_IndexChanged"
                                                OnClientTextChange="rcbDiagnosis1_IndexChanged" TabIndex="11" Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx11" runat="server" ImageUrl="~/Picture/view.jpg"
                                                Width="20px" Height="21px" ToolTip="Search" />
                                        </td>
                                        <td style="width: 65px" valign="top">
                                            <asp:Label ID="lblDX12" runat="server" Text="DX 12:">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 365px" valign="top">
                                            <telerik:RadComboBox ID="rcbDiagnosis12" runat="server" Width="270px" Height="300px"
                                                Enabled="false" MarkFirstMatch="false" EnableVirtualScrolling="true" AutoPostBack="false"
                                                EnableLoadOnDemand="true" EmptyMessage="Select" AllowCustomText="false" OnClientDropDownOpening="rcbDx_OnClientDropDownOpening"
                                                OnClientLoad="Diagnosis_OnClientLoad" OnClientItemsRequested="rcbDx_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbDx_OnClientItemsRequesting" TabIndex="12" Style="vertical-align: top">
                                                <ExpandAnimation Type="none" />
                                                <CollapseAnimation Type="none" />
                                                <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgSearchDx12" runat="server" ImageUrl="~/Picture/view.jpg"
                                                Width="20px" Height="21px" ToolTip="Search" />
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
                        <tr>
                            <td valign="top" align="left">
                                <table width="100%">
                                    <tr>
                                        <td align="left" valign="top" style="width: 10px">
                                            <asp:CheckBox ID="cbBCCorrected" runat="server" TabIndex="17" onclick="return cbBCCorrected_clicked(this)" />
                                        </td>
                                        <td valign="top" align="left" style="width: 80px">
                                            <asp:Label ID="lblBCCbCorrectd" runat="server" Text="Corrected?" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td id="tdCorrNoteslbl" runat="server" valign="top" style="width: 85px; display: none">
                                            <asp:Label ID="lblBCcorrNotes" runat="server" Text="Corrected Notes: " SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbBCCorrectedNotes" runat="server" Width="495px" MaxLength="80"
                                                Display="false" TabIndex="18" TextMode="MultiLine" Height="20px" SkinID="clsPreAuthrtbFont">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" align="left">
                                <table width="100%">
                                    <tr>
                                        <td align="left" valign="top" style="width: 75px">
                                            <asp:Label ID="lblContact" runat="server" Text="Contact Method" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td valign="top" align="left" style="width: 200px">
                                            <telerik:RadComboBox ID="rcbBillAction" runat="server" DataSourceID="sdsBillAction"
                                                EnableLoadOnDemand="true" MarkFirstMatch="true" DataTextField="description" DataValueField="ar_action_id"
                                                Width="193px" EmptyMessage="Select" SkinID="clsPreAuthrtbFont" TabIndex="15">
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblReqAction" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td id="tdPaynum" runat="server" align="left" valign="top" style="width: 80px;">
                                            <asp:Label ID="lblPayerCtrlnum" runat="server" Text="Payer Control #" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td align="left" style="width: 254px;" valign="top">
                                            <telerik:RadTextBox ID="rtbPayerControlnum" runat="server" Width="240px" MaxLength="38"
                                                TabIndex="16" SkinID="clsPreAuthrtbFont">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblReqPayctrlNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" align="left">
                                <table width="100%">
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblClaimNotes" runat="server" Text="Notes" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbClaimNotes" runat="server" TextMode="MultiLine" MaxLength="4000"
                                                Width="250px" Height="50px" SkinID="clsPreAuthrtbFont">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblReqnotes" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblThisClaimNotes" runat="server" Text="This Claim Notes" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td align="left">
                                            <telerik:RadTextBox ID="rtbThisClaimNotes" runat="server" TextMode="MultiLine" MaxLength="4000"
                                                Width="270px" Height="50px" SkinID="clsPreAuthrtbFont">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr id="trSaveCancel" runat="server">
                            <td align="center" valign="top" style="width: 100%; padding-bottom: 5px">
                                <telerik:RadButton ID="rbSave" ToolTip="Save" runat="server" Text="Save" ValidationGroup="ValidateDiagnosisCode"
                                    Width="70px" TabIndex="13" OnClientClicking="rbSaveBilling_OnClientClicking">
                                </telerik:RadButton>
                                &nbsp;
                                <telerik:RadButton ID="rbCancel" runat="server" ToolTip="Close" AutoPostBack="false"
                                    OnClientClicked="rbCancelBilling_OnClientClicked" Text="Close" TabIndex="14"
                                    Width="70px">
                                </telerik:RadButton>
                                <asp:HiddenField ID="hfDxId" runat="server" />
                                <asp:HiddenField ID="hfDxMode" runat="server" />
                                <asp:HiddenField ID="hfHcIdBC" runat="server" />
                                <asp:HiddenField ID="hfApptId" runat="server" />
                                <asp:HiddenField ID="hfClmIdTxnIdRespID" runat="server" />
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <table runat="server" width="732px" id="tblProcCodes" style="padding-top: 2px">
                                    <tr>
                                        <td align="center" style="padding-top: 2px; font-family: Segoe UI; background-color: Gray;
                                            color: White; width: 100%">
                                            <asp:Label ID="lblBillingHeader" runat="server" Text="Procedure Codes">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" style="width: 100%">
                                <telerik:RadGrid ID="rgBilling" runat="server" Width="726px" AutoGenerateColumns="False"
                                    AllowSorting="True" DataSourceID="sdsBilling" CellSpacing="0" GridLines="None">
                                    <ValidationSettings CommandsToValidate="PerformInsert,Update" EnableValidation="true"
                                        ValidationGroup="ValidateBilling" />
                                    <ClientSettings>
                                        <ClientEvents OnCommand="rgBilling_OnCommand" />
                                    </ClientSettings>
                                    <MasterTableView Width="726px" DataKeyNames="pm_visit_proc_id, dx_sequence,amount_charged,units"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" EditMode="EditForms"
                                        CommandItemDisplay="Top" AllowMultiColumnSorting="true" ClientDataKeyNames="dx_sequence">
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
                                                <ItemStyle HorizontalAlign="Center" Width="5px" Wrap="false" VerticalAlign="Top" />
                                                <HeaderStyle Width="5px" />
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
                                                    <asp:CheckBox ID="chkExcludeFlagDisp" runat="server" Checked='<%#IIF(Eval("exclude_flag")is DBNull.Value,"False",Eval("exclude_flag")) %>'
                                                        onclick="return DoNotAllowToEdit('', this )" />
                                                </ItemTemplate>
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                <HeaderStyle HorizontalAlign="Center" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ImageUrl="~/Picture/delete.ico"
                                                Text="Delete" UniqueName="DeleteCommandColumn">
                                                <HeaderStyle Width="5px" />
                                                <ItemStyle Width="5px" VerticalAlign="Top" />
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
                                                                <telerik:RadComboBox ID="rcbProcCode" runat="server" MarkFirstMatch="false" EnableVirtualScrolling="true"
                                                                    Height="300px" Width="130px" OnClientItemsRequesting="rcbProcCode_OnClientItemsRequesting"
                                                                    AutoPostBack="false" EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbProcCode_IndexChanged"
                                                                    OnClientTextChange="rcbProcCode_OnClientTextChange" EmptyMessage="Select" Enabled="true"
                                                                    DropDownWidth="300px" OnClientDropDownClosing="ComboBox_DropDownClosing" AllowCustomText="false"
                                                                    OnClientDropDownOpening="rcbProcCode_dropdownOpening" OnClientBlur="rcbProcCode_OnClientBlur"
                                                                    Style="vertical-align: top">
                                                                    <ExpandAnimation Type="none" />
                                                                    <CollapseAnimation Type="none" />
                                                                    <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetProcedureCodes" />
                                                                </telerik:RadComboBox>
                                                                <asp:ImageButton ID="imgSearchProcCode" runat="server" ImageUrl="~/Picture/view.jpg"
                                                                    Width="20px" Height="21px" ToolTip="Search" OnClientClick="return imgSearchProcCode_OnClientClick(this);" />
                                                                <span style="vertical-align: top; padding-top: 2px">
                                                                    <asp:Label ID="lblManCPTCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                </span>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvProcCode" runat="server" ControlToValidate="rcbProcCode"
                                                                    ForeColor="Red" ValidationGroup="ValidateBilling" ErrorMessage="Please select CPT Code"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td style="width: 70px; height: 30px; padding-left: 5px" valign="top">
                                                                <asp:Label ID="lblModifiers" runat="server" Text="Modifiers : ">
                                                                </asp:Label>
                                                            </td>
                                                            <td valign="top" style="height: 30px; width: 300px">
                                                                <telerik:RadComboBox ID="rcbModifier1" runat="server" Width="70px" DropDownWidth="70px"
                                                                    MarkFirstMatch="true" OnClientDropDownClosing="ComboBox_DropDownClosing" AllowCustomText="false"
                                                                    AutoPostBack="false" EnableLoadOnDemand="true" EnableVirtualScrolling="true"
                                                                    EmptyMessage="Select" OnClientItemsRequesting="rcbModifier_OnClientItemsRequesting"
                                                                    OnClientDropDownOpening="rcbModifier1_OnClientDropDownOpening" OnClientSelectedIndexChanged="modifier1_SelectedIndexChanged"
                                                                    OnClientLoad="Modifier_OnClientLoad" OnClientTextChange="modifier1_SelectedIndexChanged">
                                                                    <ExpandAnimation Type="none" />
                                                                    <CollapseAnimation Type="none" />
                                                                    <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetBillingModifiers" />
                                                                </telerik:RadComboBox>
                                                                &nbsp;
                                                                <telerik:RadComboBox ID="rcbModifier2" runat="server" Width="70px" DropDownWidth="70px"
                                                                    MarkFirstMatch="true" OnClientDropDownClosing="ComboBox_DropDownClosing" AllowCustomText="false"
                                                                    AutoPostBack="false" EnableLoadOnDemand="true" EnableVirtualScrolling="true"
                                                                    EmptyMessage="Select" OnClientItemsRequesting="rcbModifier_OnClientItemsRequesting"
                                                                    OnClientDropDownOpening="rcbModifier1_OnClientDropDownOpening" Enabled="false"
                                                                    OnClientSelectedIndexChanged="modifier2_SelectedIndexChanged" OnClientTextChange="modifier2_SelectedIndexChanged">
                                                                    <ExpandAnimation Type="none" />
                                                                    <CollapseAnimation Type="none" />
                                                                    <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetBillingModifiers" />
                                                                </telerik:RadComboBox>
                                                                &nbsp;
                                                                <telerik:RadComboBox ID="rcbModifier3" runat="server" Width="70px" DropDownWidth="70px"
                                                                    MarkFirstMatch="true" OnClientDropDownClosing="ComboBox_DropDownClosing" AllowCustomText="false"
                                                                    AutoPostBack="false" EnableLoadOnDemand="true" EnableVirtualScrolling="true"
                                                                    EmptyMessage="Select" OnClientItemsRequesting="rcbModifier_OnClientItemsRequesting"
                                                                    OnClientDropDownOpening="rcbModifier1_OnClientDropDownOpening" Enabled="false"
                                                                    OnClientSelectedIndexChanged="modifier3_SelectedIndexChanged" OnClientTextChange="modifier3_SelectedIndexChanged">
                                                                    <ExpandAnimation Type="none" />
                                                                    <CollapseAnimation Type="none" />
                                                                    <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetBillingModifiers" />
                                                                </telerik:RadComboBox>
                                                                &nbsp;
                                                                <telerik:RadComboBox ID="rcbModifier4" runat="server" Width="70px" AutoPostBack="false"
                                                                    EnableLoadOnDemand="true" EnableVirtualScrolling="true" EmptyMessage="Select"
                                                                    OnClientItemsRequesting="rcbModifier_OnClientItemsRequesting" OnClientDropDownOpening="rcbModifier1_OnClientDropDownOpening"
                                                                    DropDownWidth="70px" MarkFirstMatch="true" OnClientDropDownClosing="ComboBox_DropDownClosing"
                                                                    AllowCustomText="false" Enabled="false">
                                                                    <ExpandAnimation Type="none" />
                                                                    <CollapseAnimation Type="none" />
                                                                    <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetBillingModifiers" />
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
                                                                    ClientEvents-OnKeyPress="rtbDiagSeq_KeyPress" ToolTip="Format : 1, 2, 3, 4" MaxLength="30"
                                                                    Text='<%# Bind("dx_sequence") %>'>
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblManDiagnosis" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvDxSequence" runat="server" ControlToValidate="rtbDiagSeq"
                                                                    ForeColor="Red" ValidationGroup="ValidateBilling" ErrorMessage="Please enter  Diagnosis"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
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
                                                                    NumberFormat-DecimalDigits="0" MinValue="0" Text='<%# Bind("units") %>' MaxLength="4"
                                                                    NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey" ToolTip="Format : 1234">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblManQuantity" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvQuantity" runat="server" ControlToValidate="rntbQuantity"
                                                                    ForeColor="Red" ValidationGroup="ValidateBilling" ErrorMessage="Please enter Units"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                                <asp:RangeValidator ID="rvNumberofHours" runat="server" ControlToValidate="rntbQuantity"
                                                                    ValidationGroup="ValidateBilling" ErrorMessage="Please enter valid units" MinimumValue="0"
                                                                    MaximumValue="9999" Display="Dynamic" Type="Double"></asp:RangeValidator>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td style="width: 70px; height: 30px; padding-left: 5px" valign="top">
                                                                <asp:Label ID="lblEditCharge" runat="server" Text="Charge : ">
                                                                </asp:Label>
                                                            </td>
                                                            <td valign="top" style="width: 150px; height: 30px;">
                                                                <telerik:RadNumericTextBox ID="rntbCharge" Type="Currency" runat="server" Width="130px"
                                                                    MaxLength="13" Culture="en-US" NumberFormat-DecimalDigits="2" MinValue="0" Style="text-align: right"
                                                                    Text='<%# Eval("amount_charged") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadNumericTextBox>
                                                                <br />
                                                                <asp:RangeValidator ID="rvCharge" runat="server" ControlToValidate="rntbCharge" ValidationGroup="ValidateBilling"
                                                                    ErrorMessage="Please enter valid Charge" MinimumValue="0" MaximumValue="9999999999.99"
                                                                    Display="Dynamic" Type="Double"></asp:RangeValidator>
                                                                <%--<asp:HiddenField ID="hfCharge" runat="server" Value= />--%>
                                                            </td>
                                                            <td style="width: 70px; height: 30px; padding-left: 5px" valign="top">
                                                                <asp:Label ID="lblExclude" runat="server" Text="Exclude ?">
                                                                </asp:Label>
                                                            </td>
                                                            <td style="height: 30px; width: 300px" valign="top" colspan="3">
                                                                <asp:CheckBox ID="chkEdiExclude" runat="server" Checked='<%# IIF(Eval("exclude_flag")is DBNull.Value,"False",Eval("exclude_flag")) %>'>
                                                                </asp:CheckBox>
                                                                <asp:HiddenField ID="hfAMAFlag" runat="server" Value='<%# Bind("ama_flag") %>' />
                                                            </td>
                                                        </tr>
                                                        <%--<tr>
                                                            <td align="center" colspan="4" style="padding-top: 3px;">
                                                                <asp:ImageButton ID="imgBtnInsert" runat="server" CommandName='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "PerformInsert", "Update")%>'
                                                                    Height="15px" ImageUrl="~/Picture/Update.gif" ToolTip="Save" ValidationGroup="ValidateBilling"
                                                                    OnClientClick="return imgBtnInsert_OnClientClick(this);" CausesValidation="true" />
                                                                <asp:ImageButton ID="imgBtnCancel" runat="server" CommandName="Cancel" Height="15px"
                                                                    ImageUrl="~/Picture/Cancel.Gif" ToolTip="Cancel" />
                                                            </td>
                                                        </tr>--%>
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
                                                ButtonType="ImageButton" Visible="true" Display="false">
                                            </EditColumn>
                                            <FormTableButtonRowStyle HorizontalAlign="Center" VerticalAlign="Top"></FormTableButtonRowStyle>
                                        </EditFormSettings>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:ValidationSummary ID="vsDiagnosisCode" runat="server" Font-Bold="True" Font-Names="Verdana"
                                    Font-Size="8pt" Style="text-align: justify" ValidationGroup="ValidateDiagnosisCode"
                                    ForeColor="Red" Visible="false" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:SqlDataSource ID="sdsBillAction" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
     ara.ar_action_id
      , ara.description
FROM   
      ar_actions ara
      JOIN pm_ar_queue_txns paqt ON (paqt.pm_ar_cat_id = ara.pm_ar_cat_id)
WHERE 
      paqt.pm_ar_queue_txn_id = :P_TXN_ID
      AND ara.display_flag = 'Y'
ORDER BY
      ara.description ">
                        <SelectParameters>
                            <asp:Parameter Name="P_TXN_ID" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                    <asp:HiddenField ID="hfAppSource" runat="server" />
                    <asp:HiddenField ID="hfSourceKeyID" runat="server" />
                    <asp:HiddenField ID="hfCounGrpAppt" runat="server" />
                    <asp:HiddenField ID="hfCounUserEdit" runat="server" Value="False" />
                    <asp:HiddenField ID="hfBillStuId" runat="server" />
                    <asp:HiddenField ID="hfICDType" runat="server" />
                    <asp:HiddenField ID="hfNoShowFlag" runat="server" />
                    <asp:HiddenField ID="hfARTxnID" runat="server" />
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<asp:HiddenField ID="hfAction" runat="server" />
<asp:SqlDataSource ID="sdsBilling" runat="server" ProviderName="System.Data.OracleClient">
</asp:SqlDataSource>
<table id="tblIcdMapping" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadWindow EnableShadow="true" Skin="Web20" Behaviors="Move, Close, Resize"
                KeepInScreenBounds="true" ID="rwGemClick" Title="General Equivalence Mapping"
                Opacity="100" VisibleStatusbar="false" DestroyOnClose="true" Width="635px" Height="470px"
                runat="server" Modal="true">
                <ContentTemplate>
                    <table runat="server" cellpadding="0" cellspacing="0" id="tblGemICD">
                        <tr>
                            <td colspan="3">
                                <table>
                                    <tr>
                                        <td style="padding-left: 27px;">
                                            <asp:Label ID="lblGEMConvert" Text="Source : " runat="server"></asp:Label>
                                        </td>
                                        <td>
                                            <asp:RadioButtonList ID="rblICDType" runat="server" AutoPostBack="false" RepeatDirection="Horizontal"
                                                EnableTheming="True" SkinID="rdolBold" Font-Bold="False" onclick="GetRadioButtonListSelectedValue(this);">
                                                <asp:ListItem Value="ICD09">ICD-09</asp:ListItem>
                                                <asp:ListItem Value="ICD10">ICD-10</asp:ListItem>
                                            </asp:RadioButtonList>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="3">
                                <table>
                                    <tr>
                                        <td style="padding-left: 27px; width: 57px">
                                            <asp:Label ID="lblICDtxt" runat="server" Text="ICD Code:"></asp:Label>
                                        </td>
                                        <td style="width: 275px" valign="top">
                                            <telerik:RadComboBox ID="rcbICD" runat="server" MarkFirstMatch="false" EnableVirtualScrolling="true"
                                                Width="250px" OnClientItemsRequesting="rcbICD_OnClientItemsRequesting" AutoPostBack="false"
                                                EnableLoadOnDemand="true" EmptyMessage="Select" Enabled="true" OnClientDropDownOpening="rcbICD_OnClientDropDownOpening"
                                                OnClientItemsRequested="rcbICD_OnClientItemsRequested" AllowCustomText="false"
                                                EnableItemCaching="false" Style="vertical-align: top">
                                                <WebServiceSettings Path="../wsPreAuthQueue.asmx" Method="GetDiagnosis" />
                                            </telerik:RadComboBox>
                                            <asp:ImageButton ID="imgICDSearch" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                                ToolTip="Search" OnClientClick="return imgICDSearch_OnClientClick()" Height="21px" />
                                        </td>
                                        <td valign="top">
                                            <telerik:RadButton ID="rbFindbtn" runat="server" Text="Find Mappings" AutoPostBack="false"
                                                OnClientClicked="rbFindbtn_click">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr id="trICDGEMGrid" runat="server" style="display: none">
                            <td colspan="3" style="padding-left: 20px">
                                <telerik:RadGrid ID="rgICDGEM" runat="server" Width="550px" AutoGenerateColumns="false"
                                    HeaderStyle-Font-Bold="true" AllowPaging="false">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                        <ClientEvents OnCommand="function(){}" />
                                    </ClientSettings>
                                    <MasterTableView Width="550px" DataKeyNames="Code" CommandItemDisplay="None" ExpandCollapseColumn-Display="false"
                                        AllowSorting="false" ClientDataKeyNames="Code,codedesc,Codedescription" AlternatingItemStyle-BackColor="#DCDCDC">
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                There are no records to display</div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn HeaderText="Sel?" UniqueName="select">
                                                <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <HeaderStyle Width="50px" HorizontalAlign="Center" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn UniqueName="code" HeaderText="Code" DataField="Code" HeaderStyle-HorizontalAlign="Center"
                                                Display="false" ItemStyle-HorizontalAlign="Left" ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn UniqueName="description" DataField="codedesc" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" ItemStyle-VerticalAlign="Top" HeaderText="Target ICD code">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="3" style="text-align: center">
                                <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
</table>
