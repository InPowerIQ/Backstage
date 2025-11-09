<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucCoverages.ascx.vb"
    Inherits="Tools_ucCoverages" %>
<asp:HiddenField ID="hfCvgPlnPartID" runat="server" />
<asp:HiddenField ID="hfCvgPlnID" runat="server" />
<asp:HiddenField ID="hfCvgPlnPrtEffDate" runat="server" />
<asp:HiddenField ID="hfCvgPlnPrtTermDate" runat="server" />
<asp:HiddenField ID="hfCvgEffError" runat="server" />
<asp:HiddenField ID="hfCvgTermError" runat="server" />
<asp:HiddenField ID="hfPrtCvgId" runat="server" />
<asp:HiddenField ID="hfCvgUserEdit" runat="server" />
<asp:HiddenField ID="hfCvgPlnTermDate" runat="server" />
<asp:HiddenField ID="hfVOlValidation" runat="server" />
<asp:HiddenField ID="hfCvgAncilaryPlan" runat="server" />
<telerik:RadScriptBlock ID="rsbCoverages" runat="server">
    <script language="javascript" type="text/javascript">
        var CvgEffFlag
        var CvgValFlag = "Y"
        var AgeRatedFlag = "Y"
        var cvgSaveAgeRated = "Y";
        var GetCvgFlag = "Y"
        var AlreadyFlag = "Y"
        var CvgTypFlag = "Y"
        function ucCoverages() {
            $find("<%=rgCoverages.clientID%>").get_masterTableView().rebind();
        }
        function rgCoverages_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var compareHt = window.innerHeight;
            if (130 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = (130 * 0.67) + "px";
            }
        }


        function rgVoluntary_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (250 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = (250 * 0.67) + "px";
            }
        }
        function rcbVoluntaryCoverage_OnClientDropDownOpened(sender, args) {
        }
        function rgVoluntary_OnBatchEditOpened(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgVoluntary.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgVoluntary.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgVoluntary.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "hidden";
                    else
                        break;
                }
            }

            if (args.get_columnUniqueName() === "VOL_VOLUME") {
                var VolCell = args.get_cell();
                var Voluntary = $telerik.findControl(VolCell, "rntbVolVolume")
                if (Voluntary != null) {
                    if (Voluntary.get_value() == "") {
                        Voluntary.set_value(0)
                    }
                }
            }
        }

        function rgVoluntary_OnBatchEditClosed(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgVoluntary.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgVoluntary.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgVoluntary.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "";
                    else
                        break;
                }
            }
        }
        function rgVoluntary_OnBatchEditOpening(sender, args) {
            rgVoluntary_OnGridCreated($find("<%= rgVoluntary.ClientID %>"), '')
        }
        function rcbVoluntaryCoverage_OnClientItemsRequesting(sender, args) {
            args.get_context()["PlnId"] = document.getElementById("<%= hfCvgPlnID.ClientID %>").value;
            args.get_context()["matchStr"] = sender.get_text();
        }

        function rcbVoluntaryCoverage_OnClientDropDownOpening(sender, args) {
            //sender.requestItems();
        }

        function rwVoluntarry_OnClientShow(sender, args) {
            rgVoluntary_OnGridCreated($find("<%= rgVoluntary.ClientID %>"), '')
        }
        function ucCoverage(PlnId) {

            document.getElementById("<%= hfCvgPlnID.ClientID %>").value = PlnId;
        }
        function rcbICoverag_OnClientDropDownOpening(sender, args) {
            CvgTypFlag = "N"
        }
        function rcbICoverag_OnClientItemsRequesting(sender, args) {
            args.get_context()["PlnId"] = document.getElementById("<%= hfCvgPlnID.ClientID %>").value;
            args.get_context()["matchStr"] = sender.get_text();

        }

        function rgCoverages_OnBatchEditOpening(sender, args) {
            rgCoverages_OnGridCreated(sender, '');
        }

        function ucCoverageTermDate(Termdate) {
            document.getElementById("<%= hfCvgPlnPrtTermDate.ClientID %>").value = Termdate;
        }
        function ucCoverageEffDate(EffDate) {
            document.getElementById("<%= hfCvgPlnPrtEffDate.ClientID %>").value = EffDate;
        }
        function rdpCvgEffDate_OnValueChanged(sender, args) {

            var CvgEffDate = sender.get_selectedDate();
            var CvgPlnPrtEffDate = document.getElementById("<%= hfCvgPlnPrtEffDate.clientID%>").value
            var CvgTermDate = $find(sender.get_id().replace("EFFECTIVE_DATE_rdpCvgEffDate_dateInput", "TERMINATION_DATE_rdpCvgTermDate")).get_selectedDate();

            var CvgUserEdit = document.getElementById("<%= hfCvgUserEdit.clientID%>").value
            var CvgPlnPrtTermDate
            var CvgPlnTermDate
            if (document.getElementById("<%= hfCvgPlnPrtTermDate.clientID%>").value != "") {
                CvgPlnPrtTermDate = document.getElementById("<%= hfCvgPlnPrtTermDate.clientID%>").value;
            }
            else {
                CvgPlnPrtTermDate = ""
            }
            if (document.getElementById("<%= hfCvgPlnTermDate.clientID%>").value != "") {
                CvgPlnTermDate = document.getElementById("<%= hfCvgPlnTermDate.clientID%>").value;
            }
            else {
                CvgPlnTermDate = ""
            }


            if ((CvgEffDate != "") || (CvgEffDate != null)) {
                if (CvgEffFlag == "Y") {
                    CvgEffFlag = "N";

                    if (CvgTermDate != null) {
                        if ((new Date(CvgTermDate)) < (new Date(CvgEffDate))) {
                            if (CvgUserEdit == "FALSE") {
                                alert("Can not enter date out of range of plan.  Please contact administrator");
                                document.getElementById("<%= hfCvgEffError.clientID%>").value = "Can not enter date out of range of plan.  Please contact administrator";

                            }

                            else {
                                if (CvgUserEdit == "TRUE") {
                                    document.getElementById("<%= hfCvgTermError.clientID %>").value = "";
                                    document.getElementById("<%= hfCvgEffError.clientID%>").value = "";
                                }
                            }
                        }
                        else if ((new Date(CvgEffDate)) < (new Date(CvgPlnPrtEffDate))) {
                            alert("The Coverage dates should be effective and termed with in the Participant dates");
                            document.getElementById("<%= hfCvgEffError.clientID %>").value = "The Coverage dates should be effective and termed with in the Participant dates"

                        }
                        else {
                            document.getElementById("<%= hfCvgTermError.clientID %>").value = "";
                            document.getElementById("<%= hfCvgEffError.clientID%>").value = "";
                            if (CvgPlnPrtTermDate != "") {
                                if ((new Date(CvgEffDate)) > (new Date(CvgPlnPrtTermDate))) {
                                    alert("The Coverage dates should be effective and termed with in the Participant dates");
                                    document.getElementById("<%= hfCvgEffError.clientID %>").value = "The Coverage dates should be effective and termed with in the Participant dates"

                                }
                            }
                            else {
                                if ((new Date(CvgEffDate)) > (new Date(CvgPlnTermDate))) {
                                    alert("The Coverage dates should be effective and termed with in the Participant dates");
                                    document.getElementById("<%= hfCvgEffError.clientID %>").value = "The Coverage dates should be effective and termed with in the Participant dates"

                                }
                            }

                        }
                    }
                    else if ((new Date(CvgEffDate)) < (new Date(CvgPlnPrtEffDate))) {
                        alert("The Coverage dates should be effective and termed with in the Participant dates");
                        document.getElementById("<%= hfCvgEffError.clientID %>").value = "The Coverage dates should be effective and termed with in the Participant dates"

                    }
                    else {
                        if (CvgPlnPrtTermDate != "") {
                            if ((new Date(CvgEffDate)) > (new Date(CvgPlnPrtTermDate))) {
                                alert("The Coverage dates should be effective and termed with in the Participant dates");
                                document.getElementById("<%= hfCvgEffError.clientID %>").value = "The Coverage dates should be effective and termed with in the Participant dates"

                            }

                        }
                        else {
                            if ((new Date(CvgEffDate)) > (new Date(CvgPlnTermDate))) {
                                alert("The Coverage dates should be effective and termed with in the Participant dates");
                                document.getElementById("<%= hfCvgEffError.clientID %>").value = "The Coverage dates should be effective and termed with in the Participant dates"

                            }
                            else {
                                document.getElementById("<%= hfCvgTermError.clientID %>").value = "";
                                document.getElementById("<%= hfCvgEffError.clientID%>").value = "";
                            }
                        }


                    }
                }
            }
        }
        function rdpCvgEffDate_OnPopupOpening(sender, args) {
            CvgEffFlag = "Y"
            document.getElementById("<%= hfCvgEffError.clientID %>").value = ""
        }
        function rdpCvgEffDate_OnKeyPress(sendr, args) {
            document.getElementById("<%= hfCvgEffError.clientID %>").value = ""
            CvgEffFlag = "Y"
        }


        function rdpCvgTermDate_OnPopupOpening(sender, args) {
            CvgValFlag = "Y"
            document.getElementById("<%= hfCvgTermError.clientID%>").value = ""
        }
        function rdpCvgTermDate_OnKeyPress(sender, args) {
            CvgValFlag = "Y"
            document.getElementById("<%= hfCvgTermError.clientID%>").value = ""
        }
        function rdpCvgTermDate_OnValueChanged(sender, args) {
            var senderID = sender.get_id();
            var CvgTermDate = sender.get_selectedDate();

            var cvgEff = senderID.replace("TERMINATION_DATE_rdpCvgTermDate", "EFFECTIVE_DATE_rdpCvgEffDate");
            var CvgEffDate = $find(cvgEff).get_selectedDate();
            var PlNID = document.getElementById("<%= hfCvgPlnID.clientID%>").value;
            var plnEffDate = document.getElementById("<%= hfCvgPlnPrtEffDate.clientID%>").value;
            var PlnTermDate
            if (document.getElementById("<%= hfCvgPlnPrtTermDate.clientID%>").value != "") {
                PlnTermDate = new Date(document.getElementById("<%= hfCvgPlnPrtTermDate.clientID%>").value).format("MM-dd-yyyy")
            }
            else {
                PlnTermDate = ""
            }

            if (CvgValFlag == "Y") {
                if (CvgTermDate != null) {
                    wsBackStage.validate_emp_cvg_dates(CvgTermDate.format("MM-dd-yyyy"), CvgEffDate.format("MM-dd-yyyy"), new Date(plnEffDate).format("MM-dd-yyyy"), PlnTermDate, PlNID, validate_emp_cvg_datesSuccess, validate_emp_cvg_datesFailure);
                }
            }

            function validate_emp_cvg_datesSuccess(result) {
                if (result == "SUCCESS") {
                    CvgValFlag = "N"
                    document.getElementById("<%= hfCvgEffError.clientID%>").value = ""
                    document.getElementById("<%= hfCvgTermError.clientID %>").value = ""
                }
                else {
                    alert(result);
                    CvgValFlag = "N"
                    document.getElementById("<%= hfCvgTermError.clientID%>").value = result;
                }
            }
            function validate_emp_cvg_datesFailure(result) {
                alert(result.get_message());
            }
        }


        function rgCoverages_OnRowClick(sender, args) {


            if (args.get_itemIndexHierarchical() != -1) {
                document.getElementById("<%= hfPrtCvgId.clientID%>").value = args.get_tableView().get_owner()._clientKeyValues[args.get_itemIndexHierarchical()].PRT_CVG_ID
                document.getElementById("<%= hfValCvgDep.clientID%>").value = args.get_tableView().get_owner()._clientKeyValues[args.get_itemIndexHierarchical()].CVG_DEPENDENTS

            }

        }


        function rtbAgerated_OnClientClicked(sender) {

            var masterTableView = $find("<%= rgAgeRated.ClientID %>").get_masterTableView();

            var PlnId = document.getElementById("<%= hfCvgPlnID.clientID%>").value;
            var CvgInsert = document.getElementById("<%= hfCvgInsert.clientID %>").value;
            var PrtCvgId = document.getElementById("<%= hfPrtCvgId.clientID%>").value;
            var ValCvgDep = document.getElementById("<%= hfValCvgDep.clientID%>").value;

            if (CvgInsert == "") {
                if (PrtCvgId == "") {
                    alert("Please select Coverage");
                    return false;
                }
            }
            if (PlnId != "") {
                if (AgeRatedFlag == "Y") {
                    wsBackStage.GetCoveragePlnRateType(PlnId, GetCoveragePlnRateTypeSuccess, GetCoveragePlnRateTypeFaliure);
                    return false;
                }

            } else {
                alert("Please select Coverage");
            }


            function GetCoveragePlnRateTypeSuccess(result) {

                if (result == "INDIVIDUAL") {
                    if (CvgInsert == "") {
                        if (ValCvgDep != "") {
                            if (GetCvgFlag == "Y") {
                                wsBackStage.GetCvgDepents(masterTableView.get_sortExpressions().toString(), PrtCvgId, GetCvgDepentsSuccess, GetCvgDepentsFaliure);
                                return false;
                            }
                        }
                        else {
                            BindAgeRated();

                        }
                    } else {
                        BindAgeRated();

                    }
                    var OldRecFlag
                    function GetCvgDepentsSuccess(resultValue) {

                        if (resultValue.length > 0) {
                            if (resultValue[0].ErrMsg == "SUCCESS") {
                                AlreadyFlag = "N"
                                masterTableView.hideColumn(0);
                                masterTableView.set_virtualItemCount(resultValue[0].RowCount);
                                masterTableView.set_dataSource(resultValue);
                                $find('<%= rgAgeRated.ClientID%>').clearSelectedItems();
                                masterTableView.dataBind();
                                OldRecFlag = "Y"

                                for (var Item = 0; Item < resultValue[0].RowCount; Item++) {
                                    var ChRow = $find('<%= rgAgeRated.ClientID%>').get_masterTableView().get_dataItems()[Item];
                                    ChRow.set_selected(false);
                                    var EffDpCtrl = ChRow.findControl("_rdpVolEffDate").get_id();

                                    $find(EffDpCtrl).set_visible(false);
                                    document.getElementById(ChRow.findElement("_lblValEffDate").id).innerHTML = resultValue[Item].EffDate
                                    if (resultValue[Item].Smoker == "Y") {
                                        document.getElementById(ChRow.findElement("_cbSmoker").id).checked = true
                                    }
                                    else {
                                        document.getElementById(ChRow.findElement("_cbSmoker").id).checked = false
                                    }

                                    document.getElementById(ChRow.findElement("_cbSmoker").id).disabled = true;
                                }
                                var CvgGrid = $find("<%=rgCoverages.clientID%>").get_masterTableView()
                                var SelectRow = CvgGrid.get_selectedItems()[0].get_itemIndex()
                                var CvgEffDate = new Date(document.getElementById($telerik.findElement(CvgGrid.get_dataItems()[SelectRow].get_cell("EFFECTIVE_DATE"), "lblEffDate").id).innerHTML).format("MM-dd-yyyy")
                                var CvgTermDate
                                if (document.getElementById($telerik.findElement(CvgGrid.get_dataItems()[SelectRow].get_cell("TERMINATION_DATE"), "lblCvgTermDate").id).innerHTML != "") {
                                    CvgTermDate = new Date(document.getElementById($telerik.findElement(CvgGrid.get_dataItems()[SelectRow].get_cell("TERMINATION_DATE"), "lblCvgTermDate").id).innerHTML).format("MM-dd-yyyy")
                                }
                                else {
                                    CvgTermDate = ""
                                }

                                if (CvgTermDate != "") {
                                    $find("<%=rwAgeRated.ClientID %>").set_title("Age Rated Dependants - Eff Date: " + CvgEffDate + " Term Date: " + CvgTermDate)
                                }
                                else {
                                    $find("<%=rwAgeRated.ClientID %>").set_title("Age Rated Dependants - Eff Date: " + CvgEffDate)
                                }

                                $find("<%=rwAgeRated.ClientID %>").show();
                            }
                            else {
                                alert(resultValue[0].ErrMsg);
                            }
                        }
                        else {
                            AgeRatedEmptyGrid();
                        }

                    }
                    function GetCvgDepentsFaliure(resultValue) {
                        alert(resultValue.get_message());
                    }

                    AgeRatedFlag = "Y";

                } else {
                    AgeRatedFlag = "N";
                    alert("You can use this option only for individual Age Rated Plans");
                    AgeRatedFlag = "Y";
                }

            }
            function GetCoveragePlnRateTypeFaliure(result) {
                alert(result.get_message());
            }

            return false;

        }

        function AgeRatedEmptyGrid() {
            $find("<%= rgAgeRated.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgAgeRated.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwAgeRated.ClientID %>").set_height(document.getElementById("<%= tblAgeRateds.ClientID %>").clientHeight + 50);
            $find("<%=rwAgeRated.ClientID %>").show();
        }


        function BindAgeRated() {
            var masterTableView = $find("<%= rgAgeRated.ClientID %>").get_masterTableView();
            var PartyID = document.getElementById("<%= hfCvgPtyID.clientID%>").value;
            var plnEffDate = new Date(document.getElementById("<%= hfCvgPlnPrtEffDate.clientID%>").value).format("MM-dd-yyyy");


            wsBackStage.GetAgeRatedCoverage(masterTableView.get_sortExpressions().toString(), PartyID, plnEffDate, GetAgeRatedCoverageSuccess, GetAgeRatedCoverageFailure);
            function GetAgeRatedCoverageSuccess(AgeRatedList) {


                var AgeRatedGrid = $find("<%= rgAgeRated.ClientID %>").get_masterTableView();
                if (AgeRatedList.length > 0) {
                    if (AgeRatedList[0].ErrMsg == "SUCCESS") {

                        AgeRatedGrid.showColumn(0);
                        AlreadyFlag = "Y"
                        AgeRatedGrid.set_virtualItemCount(AgeRatedList[0].RowCount);
                        AgeRatedGrid.set_dataSource(AgeRatedList);
                        AgeRatedGrid.dataBind();

                        for (var Item = 0; Item < AgeRatedList[0].RowCount; Item++) {

                            var row = AgeRatedGrid.get_dataItems()[Item];
                            AgeRatedGrid.get_dataItems()[Item].set_selected(true);
                            var EffCtrl = row.findControl("_rdpVolEffDate").get_id();
                            $find(EffCtrl).set_visible(true);
                            document.getElementById(row.findElement("_lblValEffDate").id).style.display = 'none';
                            $find(EffCtrl).set_selectedDate(new Date(AgeRatedList[Item].EffDate))
                            document.getElementById(row.findElement("_cbSmoker").id).checked = false
                            document.getElementById(row.findElement("_cbSmoker").id).disabled = false;
                            document.getElementById(row.findElement("_SelectColumnSelectCheckBox").id).checked = true;

                        }
                        document.getElementById("<%= rgAgeRated.ClientID%>" + "_ctl00_ctl02_ctl00_SelectColumnSelectCheckBox").checked = true;
                        var CvgGrid = $find("<%=rgCoverages.clientID%>").get_masterTableView()

                        var CvgEffDate = new Date($find($telerik.findControl(CvgGrid.get_dataItems()[0].get_cell("EFFECTIVE_DATE"), "rdpCvgEffDate").get_id()).get_selectedDate()).format("MM-dd-yyyy")
                        var CvgTermDate
                        if ($find($telerik.findControl(CvgGrid.get_dataItems()[0].get_cell("TERMINATION_DATE"), "rdpCvgTermDate").get_id()).get_selectedDate() != null) {
                            CvgTermDate = new Date($find($telerik.findControl(CvgGrid.get_dataItems()[0].get_cell("TERMINATION_DATE"), "rdpCvgTermDate").get_id()).get_selectedDate()).format("MM-dd-yyyy")
                        }
                        else {
                            CvgTermDate = ""
                        }
                        if (CvgTermDate != "") {
                            $find("<%=rwAgeRated.ClientID %>").set_title("Age Rated Dependants - Eff Date: " + CvgEffDate + " Term Date: " + CvgTermDate)
                        }
                        else {
                            $find("<%=rwAgeRated.ClientID %>").set_title("Age Rated Dependants - Eff Date: " + CvgEffDate)
                        }
                        $find("<%=rwAgeRated.ClientID %>").show();
                    }
                    else {
                        alert(AgeRatedList[0].ErrMsg);
                    }
                }
                else {
                    AgeRatedEmptyGrid();
                }
                return false;
            }
            function GetAgeRatedCoverageFailure(result) {
                alert("Problem in getting Age Rated list. Please contact administrator.");
            }

        }
        function rbOK_OnClientClicked(sender) {

            $find("<%=rwAgeRated.ClientID %>").close();
            var SelectCount = $find("<%= rgAgeRated.ClientID %>").get_masterTableView().get_selectedItems().length;
            if ((SelectCount != 0) && (AlreadyFlag == "Y")) {
                var CvgDependents = "";
                var l_ptyID = "";
                var l_relation = "";
                var l_birthDate = "";
                var l_smoker_flag = "";
                var l_age_deter = "";

                for (var Item = 0; Item < SelectCount; Item++) {
                    l_ptyID = $find("<%= rgAgeRated.ClientID %>").get_masterTableView().get_selectedItems()[Item].get_cell("pty_id").innerHTML;
                    l_relation = $find("<%= rgAgeRated.ClientID %>").get_masterTableView().get_selectedItems()[Item].get_cell("relationship").innerHTML;
                    l_birthDate = (new Date($find("<%= rgAgeRated.ClientID %>").get_masterTableView().get_selectedItems()[Item].get_cell("birth_date").innerHTML).format("dd-MMM-yyyy")).toString().toUpperCase();
                    if ($find("ucCoverages_rwAgeRated_C_rgAgeRated").get_masterTableView().get_selectedItems()[Item].findElement("_cbSmoker").checked == true) {
                        l_smoker_flag = "Y";
                    }
                    else {
                        l_smoker_flag = "N";
                    }


                    l_age_deter = new Date($find("ucCoverages_rwAgeRated_C_rgAgeRated").get_masterTableView().get_selectedItems()[Item].findControl("_rdpVolEffDate_dateInput").get_selectedDate()).format("dd-MMM-yyyy").toString().toUpperCase()

                    if ((CvgDependents != null) && (CvgDependents != "")) {
                        CvgDependents += "|";
                    }
                    CvgDependents += l_ptyID + "~" + l_relation + "~" + l_birthDate + "~" + l_smoker_flag + "~" + l_age_deter;
                }
                var CvgGrid = $find("<%= rgCoverages.ClientID %>")

                document.getElementById("<%= hfCvgDepents.clientID%>").value = CvgDependents;

                cvgSaveAgeRated = "N";
                document.getElementById("<%= hfAgeRatedRec.clientID%>").value = "N";

            }

        }



        var ValVolumeFlag = "N"
        function rntbVolume_OnKeyPress(sender, args) {
            ValVolumeFlag = "Y"
            document.getElementById("<%= hfVOlValidation.clientID%>").value = ""
        }
        var CvgOpenFlag = "N"
        function rcbICoverag_OnClientDropDownOpened(sender, args) {
            if (CvgOpenFlag == "Y") {
                sender.clearSelection();
            }
        }
        function rntbVolume_OnValueChanged(sender, args) {
            var VolVolume = sender.get_value();
            var PlnId = document.getElementById("<%= hfCvgPlnID.clientID%>").value;

            if (ValVolumeFlag == "Y") {
                ValVolumeFlag = "N";
                wsBackStage.GetCoveragePlnRateType(PlnId, GetCoveragePlnRateTypeSuccess, GetCoveragePlnRateTypeFaliure);
            }

            function GetCoveragePlnRateTypeSuccess(result) {


                if (result != "VOLUNTARY") {

                    if ((VolVolume != null) && (VolVolume != 0) && (VolVolume != "")) {
                        alert("You can enter volume only for a voluntary plan")
                        document.getElementById("<%= hfVOlValidation.clientID%>").value = "You can enter volume only for a voluntary plan"

                    }
                }

            }
            function GetCoveragePlnRateTypeFaliure(result) {
                alert(result.get_message());
            }
        }

        var CvgdivCount;
        function rgCoverages_OnBatchEditOpened(sender, args) {
            rgCoverages_OnGridCreated(sender, '');
            if (args.get_columnUniqueName() === "PLN_CVG_ID") {
                var PlnCell = args.get_cell();
                var PlnEnrTrm = $telerik.findControl(PlnCell, "rcbICoverage")
                if (PlnEnrTrm != null) {
                    if (CvgTypclear == "N") {
                        PlnEnrTrm.clearSelection();
                        CvgTypclear = "Y"
                    }
                }
            }
            if (args.get_columnUniqueName() === "VOLUNTARY_VOLUME") {
                var VolCell = args.get_cell();
                var Voluntary = $telerik.findControl(VolCell, "rntbVolume")
                if (Voluntary != null) {
                    if (Voluntary.get_value() == "") {
                        Voluntary.set_value(0)
                    }
                }
            }

            if (args.get_columnUniqueName() === "ANCILLARY_RATE") {
                var AnciCell = args.get_cell();
                var AncillaryRate = $telerik.findControl(AnciCell, "rntbAncillaryRate")
                if (AncillaryRate != null) {
                    if (AncillaryRate.get_value() == "") {
                        AncillaryRate.set_value(0)
                    }
                }
            }
            if ($telerik.findElement(args.get_cell(), "divCoverage") != null) {

                if (sender.MasterTableView._dataItems.length == 1) {
                    CvgdivCount = 1;
                }
                else {
                    CvgdivCount = 2;
                }

                if (CvgdivCount == 1) {
                    $telerik.findElement(args.get_cell(), "divCoverage").style.padding = "16px 1px 1px 1px";
                }
                else {
                    $telerik.findElement(args.get_cell(), "divCoverage").style.padding = "1px 1px 1px 1px";
                }

            }
            if ($telerik.findElement(args.get_cell(), "divCvgEff") != null) {

                if (sender.MasterTableView._dataItems.length == 1) {
                    CvgdivCount = 1;
                }
                else {
                    CvgdivCount = 2;
                }

                if (CvgdivCount == 1) {
                    $telerik.findElement(args.get_cell(), "divCvgEff").style.padding = "16px 1px 1px 1px";
                }
                else {
                    $telerik.findElement(args.get_cell(), "divCvgEff").style.padding = "1px 1px 1px 1px";
                }

            }

            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgCoverages.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgCoverages.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgCoverages.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "hidden";
                    else
                        break;
                }
            }


        }

        function rgCoverages_OnBatchEditClosed(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgCoverages.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgCoverages.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgCoverages.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "";
                    else
                        break;
                }
            }

        }

        function rcbICoverag_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("cvgtypcode"));
                }
            }
        }

        function rcbICoverag_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    var item = sender.findItemByValue(sender.get_value());
                    if (item != null) {
                        item.set_selected(true);
                        item.select();
                    }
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
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Problem in getting Coverages. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }
        1

        function cvCoverage_ClientValidationFunction(sender, args) {
            var rcbICoverage = $find(sender.id.replace("cvCoverage", "rcbICoverage"));
            if (rcbICoverage.get_value() == "") {
                args.IsValid = false;
            }
            else {
                args.IsValid = true;
            }
        }

        function ibCancelChanges_OnClientClick(sender) {
        }

        function InitInsertButton_Click(sender) {
            var VoluntaryGridGrid = $find("<%= rgVoluntary.ClientID %>")
            VoluntaryGridGrid.get_batchEditingManager().addNewRecord(VoluntaryGridGrid.get_masterTableView());
            return false;
        }

        function ibVolCancelCancelChanges_OnClientClick(sender) {

        }
    </script>
</telerik:RadScriptBlock>
<asp:HiddenField ID="hfCvgDepents" runat="server" />
<asp:HiddenField ID="hfValCvgDep" runat="server" />
<table id="tblCoverage" runat="server" cellpadding="0" cellspacing="0" width="100%"
    style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadGrid ID="rgCoverages" runat="server" DataSourceID="edsCoverage" CellPadding="0"
                CellSpacing="0" Width="100%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                AllowAutomaticUpdates="True">
                <ValidationSettings ValidationGroup="vgCoverage" />
                <ClientSettings>
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="1" />
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgCoverages_OnGridCreated" OnBatchEditOpening="rgCoverages_OnBatchEditOpening"
                        OnBatchEditOpened="rgCoverages_OnBatchEditOpened" OnRowClick="rgCoverages_OnRowClick"
                        OnBatchEditClosed="rgCoverages_OnBatchEditClosed" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="PRT_CVG_ID,PLN_CVG_ID,CVG_DEPENDENTS"
                    ClientDataKeyNames="PRT_CVG_ID,CVG_DEPENDENTS,VOLUNTARY_VOLUME,EFFECTIVE_DATE,ANCILLARY_RATE"
                    DataSourceID="edsCoverage" EditMode="Batch" BatchEditingSettings-EditType="Row"
                    BatchEditingSettings-OpenEditingEvent="MouseUp">
                    <CommandItemSettings AddNewRecordText="Add  Coverage" RefreshText="" />
                    <CommandItemTemplate>
                        <table width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        OnClientClick="return CvgInsert_Click(this);" />
                                </td>
                                <td style="width: 70px; white-space: nowrap">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add  Coverage" OnClientClick="return CvgInsert_Click(this);"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                        OnClientClick="return CoverageSave_Click(this)" />
                                </td>
                                <td style="width: 75px; white-space: nowrap;">
                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return CoverageSave_Click(this)"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                        OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                </td>
                                <td align="left" style="white-space: nowrap;">
                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" width="20px" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return RebindGridButton_onClientClick(this)" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridTemplateColumn DataField="PLN_CVG_ID" DataType="System.Int32" FilterControlAltText="Filter PLN_CVG_ID column"
                            HeaderText="Coverage" SortExpression="PLN_CVG_ID" UniqueName="PLN_CVG_ID">
                            <InsertItemTemplate>
                                <div id="divCoverage" runat="server" style="table-layout: fixed">
                                    <telerik:RadComboBox ID="rcbICoverage" runat="server" MarkFirstMatch="true" AutoPostBack="false"
                                        TabIndex="41" Width="90px" HighlightTemplatedItems="true" AppendDataBoundItems="true"
                                        EnableLoadOnDemand="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                        OnClientItemsRequested="rcbICoverag_OnClientItemsRequested" OnClientKeyPressing="rcbICoverag_OnClientKeyPressing"
                                        OnClientDropDownOpening="rcbICoverag_OnClientDropDownOpening" OnClientItemsRequesting="rcbICoverag_OnClientItemsRequesting">
                                        <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetCoverages">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblcvgImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvCoverage" runat="server" ControlToValidate="rcbICoverage"
                                        ErrorMessage="Please select Coverage" ForeColor="Red" ValidationGroup="vgCoverage"></asp:RequiredFieldValidator>
                                    <br />
                                    <asp:CustomValidator ID="cvCoverage" runat="server" ControlToValidate="rcbICoverage"
                                        Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select valid Coverage"
                                        ValidationGroup="vgCoverage" Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvCoverage_ClientValidationFunction"></asp:CustomValidator>
                                </div>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblcoverage" runat="server" Text='<%# Eval("PLAN_COVERAGE_TYPES.COVERAGE_TYPES.CVG_TYP_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCoverage" runat="server" Text='<%# Eval("PLAN_COVERAGE_TYPES.COVERAGE_TYPES.CVG_TYP_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="165px"
                                Wrap="False" />
                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="165px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                            UniqueName="EFFECTIVE_DATE">
                            <EditItemTemplate>
                                <div id="divCvgEff" runat="server" style="table-layout: fixed">
                                    <telerik:RadDatePicker ID="rdpCvgEffDate" runat="server" MinDate="01-01-1800" MaxDate="01-01-3000"
                                        DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>' Width="100px">
                                        <DateInput ID="diCvgEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                            TabIndex="42">
                                            <ClientEvents OnValueChanged="rdpCvgEffDate_OnValueChanged" OnKeyPress="rdpCvgEffDate_OnKeyPress" />
                                        </DateInput>
                                        <ClientEvents OnPopupOpening="rdpCvgEffDate_OnPopupOpening" />
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblEffDateImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpCvgEffDate"
                                        ForeColor="Red" ValidationGroup="vgCoverage" ErrorMessage="Please select Eff Date"></asp:RequiredFieldValidator>
                                </div>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px"
                                Wrap="False" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpCvgTermDate" runat="server" MinDate="01-01-1800" MaxDate="01-01-3000"
                                    DbSelectedDate='<%# Bind("TERMINATION_DATE") %>' Width="100px">
                                    <DateInput ID="diCvgTermDate" runat="server" DisplayDateFormat="MM-dd-yyyy" DateFormat="MM-dd-yyyy"
                                        TabIndex="43">
                                        <ClientEvents OnValueChanged="rdpCvgTermDate_OnValueChanged" OnKeyPress="rdpCvgTermDate_OnKeyPress" />
                                    </DateInput>
                                    <ClientEvents OnPopupOpening="rdpCvgTermDate_OnPopupOpening" />
                                </telerik:RadDatePicker>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCvgTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px"
                                Wrap="False" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="VOLUNTARY_VOLUME" DataType="System.Decimal"
                            FilterControlAltText="Filter VOLUNTARY_VOLUME column" HeaderText="Volume" SortExpression="VOLUNTARY_VOLUME"
                            UniqueName="VOLUNTARY_VOLUME">
                            <EditItemTemplate>
                                <asp:Label ID="lblEdVolume" runat="server" Text='<%# Eval("VOLUNTARY_VOLUME","{0:n2}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbVolume" runat="server" Text='<%# Bind("VOLUNTARY_VOLUME") %>'
                                    NumberFormat-DecimalDigits="2" NumberFormat-GroupSeparator="" MaxLength="12"
                                    EnabledStyle-HorizontalAlign="Right" Width="95%" TabIndex="44">
                                    <ClientEvents OnValueChanged="rntbVolume_OnValueChanged" OnKeyPress="rntbVolume_OnKeyPress" />
                                </telerik:RadNumericTextBox>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblVolume" runat="server" Text='<%# Eval("VOLUNTARY_VOLUME","{0:n2}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="130px"
                                Wrap="False" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ANCILLARY_RATE" DataType="System.Decimal"
                            FilterControlAltText="Filter ANCILLARY_RATE column" HeaderText="Ind Rate" SortExpression="ANCILLARY_RATE"
                            UniqueName="ANCILLARY_RATE">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditAncillaryrate" runat="server" SkinID="NoBold" Text='<%# Eval("ANCILLARY_RATE","{0:n2}") %>'></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbAncillaryRate" runat="server" Text='<%# Bind("ANCILLARY_RATE") %>'
                                    NumberFormat-DecimalDigits="2" NumberFormat-GroupSeparator="" MaxLength="12"
                                    TabIndex="5" EnabledStyle-HorizontalAlign="Right" Width="95%">
                                </telerik:RadNumericTextBox>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblAncillaryrate" runat="server" SkinID="NoBold" Text='<%# Eval("ANCILLARY_RATE","{0:n2}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="130px"
                                Wrap="False" />
                            <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="130px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CREATED_BY" FilterControlAltText="Filter CREATED_BY column"
                            HeaderText="Created By" SortExpression="CREATED_BY" UniqueName="CREATED_BY">
                            <ItemTemplate>
                                <asp:Label ID="lblCreatedBy" runat="server" Text='<%# Eval("CREATED_BY") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px"
                                Wrap="False" />
                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="90px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CREATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter CREATION_DATE column" HeaderText="Creation Date"
                            SortExpression="CREATION_DATE" UniqueName="CREATION_DATE">
                            <ItemTemplate>
                                <asp:Label ID="lblCreationDate" runat="server" Text='<%# Eval("CREATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="110px"
                                Wrap="False" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="LAST_UPDATED_BY" FilterControlAltText="Filter LAST_UPDATED_BY column"
                            HeaderText="Updated By" SortExpression="LAST_UPDATED_BY" UniqueName="LAST_UPDATED_BY">
                            <ItemTemplate>
                                <asp:Label ID="lblLastUpdate" runat="server" Text='<%# Eval("LAST_UPDATED_BY") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px"
                                Wrap="False" />
                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="90px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="LAST_UPDATE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter LAST_UPDATE_DATE column" HeaderText="Updated Date"
                            SortExpression="LAST_UPDATE_DATE" UniqueName="LAST_UPDATE_DATE">
                            <ItemTemplate>
                                <asp:Label ID="lblUpdatedDate" runat="server" Text='<%# Eval("LAST_UPDATE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px"
                                Wrap="False" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                            UniqueName="DeleteCommandColumn" ConfirmTextFields="PLN_CVG_ID" ConfirmTextFormatString="Are you sure want to delete - {0} ?">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                        </telerik:GridButtonColumn>
                    </Columns>
                    <EditFormSettings>
                        <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                        </EditColumn>
                    </EditFormSettings>
                    <BatchEditingSettings EditType="Row"></BatchEditingSettings>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsCoverage" runat="server" ConnectionString="name=EnrollPartyEntities"
                DefaultContainerName="EnrollPartyEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="PLAN_PARTICIPANT_COVERAGES"
                Include="PLAN_COVERAGE_TYPES.COVERAGE_TYPES" Where="it.PLN_PRT_ID=@PLN_PRT_ID"
                OrderBy="it.EFFECTIVE_DATE DESC,it.TERMINATION_DATE DESC">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfCvgPlnPartID" Name="PLN_PRT_ID" DbType="Int32"
                        PropertyName="Value" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfCvgPlnPartID" Name="PLN_PRT_ID" DbType="Int32"
                        PropertyName="Value" />
                    <asp:Parameter Name="CVG_DEPENDENTS" DbType="String" />
                </InsertParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
    <tr>
        <td align="right">
            <table width="100%">
                <tr>
                    <td align="right">
                        <telerik:RadButton ID="rtbAgerated" runat="server" Text="Age Rated Mem" AutoPostBack="false"
                            OnClientClicked="rtbAgerated_OnClientClicked">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rtbVolutartDep" runat="server" Text="Voluntary Dep" AutoPostBack="false"
                            OnClientClicked="rtbVolutartDep_OnClientClicked">
                        </telerik:RadButton>
                        <asp:Button ID="btnVolDep" runat="server" Style="display: none" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfCvgPtyID" runat="server" />
                        <asp:HiddenField ID="hfCvgInsert" runat="server" />
                        <asp:HiddenField ID="hfAgeRatedRec" runat="server" />
                        <asp:HiddenField ID="hfVolCvgID" runat="server" />
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<table id="tblAgeRated" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadWindow ID="rwAgeRated" runat="server" Title="Age Rated Dependents" Width="700px"
                VisibleStatusbar="false" Height="400px" Modal="true" Behaviors="Close,move,resize"
                EnableShadow="true" KeepInScreenBounds="true">
                <ContentTemplate>
                    <table id="tblAgeRateds" runat="server" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgAgeRated" runat="server" Width="100%" GroupPanelPosition="Top"
                                    AllowSorting="true" AllowPaging="false" AllowMultiRowSelection="true">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                        <ClientEvents OnCommand="function(){}" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center"
                                        HeaderStyle-Font-Bold="true" AllowMultiColumnSorting="true" CommandItemDisplay="None">
                                        <NoRecordsTemplate>
                                            <center>
                                                No Age Rated records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn UniqueName="SelectColumn" Display="true" EditFormHeaderTextFormat="Sele?"
                                                HeaderText="sel">
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="PtyID" DataType="System.Int32" FilterControlAltText="Filter pty_id column"
                                                HeaderText="pty_id" ReadOnly="True" SortExpression="pty_id" UniqueName="pty_id"
                                                Display="false">
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Relationship" FilterControlAltText="Filter relationship column"
                                                HeaderText="Relationship" SortExpression="relationship" UniqueName="relationship"
                                                AllowSorting="false">
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="LastName" FilterControlAltText="Filter name column"
                                                HeaderText="Last Name" SortExpression="name" UniqueName="name" AllowSorting="false">
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="FirstName" FilterControlAltText="Filter first_name column"
                                                HeaderText="First Name" SortExpression="first_name" UniqueName="first_name" AllowSorting="false">
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="DOB" FilterControlAltText="Filter birth_date column"
                                                HeaderText="DOB" SortExpression="birth_date" UniqueName="birth_date" AllowSorting="false">
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="Smoker?" UniqueName="Smoker" AllowSorting="false">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbSmoker" runat="server" />
                                                </ItemTemplate>
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="EffDate" DataType="System.DateTime" FilterControlAltText="Filter EffDate column"
                                                HeaderText="Age as of date" SortExpression="EffDate" UniqueName="EffDate" AllowSorting="false">
                                                <ItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpVolEffDate" runat="server" MinDate="01-01-1800" MaxDate="01-01-3000"
                                                        Width="100px">
                                                        <DateInput ID="diVolEffDate" runat="server" DisplayDateFormat="MM-dd-yyyy" DateFormat="MM-dd-yyyy">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblValEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EffDate") %>'></asp:Label>
                                                </ItemTemplate>
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td align="center">
                                <telerik:RadButton ID="rbOK" runat="server" Text="OK" AutoPostBack="false" OnClientClicked="rbOK_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
</table>
<table id="tblVol" runat="server" width="100%">
    <tr>
        <td>
            <telerik:RadWindow ID="rwVoluntarry" runat="server" Title="VoluntaryDependets" Width="700px"
                Height="400px" Behaviors="Move,Close,Resize" VisibleStatusbar="false" OnClientShow="rwVoluntarry_OnClientShow">
                <ContentTemplate>
                    <telerik:RadGrid ID="rgVoluntary" runat="server" CellSpacing="0" DataSourceID="edsVoluntryDep"
                        GridLines="None" AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true">
                        <ValidationSettings ValidationGroup="vgVoluntary" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgVoluntary_OnGridCreated" OnBatchEditOpening="rgVoluntary_OnBatchEditOpening"
                                OnBatchEditOpened="rgVoluntary_OnBatchEditOpened" OnBatchEditClosed="rgVoluntary_OnBatchEditClosed" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="VOL_DEP_CVG_ID" DataSourceID="edsVoluntryDep"
                            CommandItemDisplay="Top" EditMode="Batch" BatchEditingSettings-OpenEditingEvent="Click"
                            BatchEditingSettings-EditType="Row">
                            <CommandItemSettings AddNewRecordText="Add Voluntary Dependants" ShowSaveChangesButton="false" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick="return InitInsertButton_Click(this);" />
                                        </td>
                                        <td style="width: 70px; white-space: nowrap">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Voluntary Dependants"
                                                OnClientClick="return InitInsertButton_Click(this);"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                OnClientClick="return ibVolCancelCancelChanges_OnClientClick(this)" />
                                        </td>
                                        <td align="left" style="white-space: nowrap;">
                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibVolCancelCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return RebindGridButton_onClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn DataField="PLN_CVG_ID" DataType="System.Int32" FilterControlAltText="Filter PLN_CVG_ID column"
                                    HeaderText="Coverage" SortExpression="PLN_CVG_ID" UniqueName="PLN_CVG_ID">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbVoluntaryCoverage" runat="server" EmptyMessage="Select"
                                            AutoPostBack="false" EnableLoadOnDemand="true" Filter="StartsWith" TabIndex="1"
                                            nClientKeyPressing="rcbICoverag_OnClientKeyPressing" AllowCustomText="true" MarkFirstMatch="true"
                                            Width="100px" OnClientItemsRequesting="rcbVoluntaryCoverage_OnClientItemsRequesting"
                                            OnClientDropDownOpening="rcbVoluntaryCoverage_OnClientDropDownOpening" OnClientDropDownOpened="rcbVoluntaryCoverage_OnClientDropDownOpened">
                                            <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetCoverages">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblVolCvReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvVolCvg" runat="server" ControlToValidate="rcbVoluntaryCoverage"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgVoluntary" ErrorMessage="Please select Coverage"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblVolDepCoverage" runat="server" Text='<%# Eval("PLAN_COVERAGE_TYPES.COVERAGE_TYPES.CVG_TYP_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="VOL_RELATIONSHIP" FilterControlAltText="Filter VOL_RELATIONSHIP column"
                                    HeaderText="Dependant" SortExpression="VOL_RELATIONSHIP" UniqueName="VOL_RELATIONSHIP">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbDepentent" runat="server" Width="100px" MarkFirstMatch="true"
                                            Filter="StartsWith" SelectedValue='<%# Bind("VOL_RELATIONSHIP") %>'>
                                            <Items>
                                                <telerik:RadComboBoxItem Text="SPOUSE" Value="SPOUSE" />
                                                <telerik:RadComboBoxItem Text="CHILD" Value="CHILD" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDependent" runat="server" Text='<%# Eval("VOL_RELATIONSHIP") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="VOL_BIRTH_DATE" DataType="System.DateTime"
                                    FilterControlAltText="Filter VOL_BIRTH_DATE column" HeaderText="Vol Birth Date"
                                    SortExpression="VOL_BIRTH_DATE" UniqueName="VOL_BIRTH_DATE">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="radpvolBirthdate" runat="server" MinDate="01-01-1800"
                                            DbSelectedDate='<%# Bind("VOL_BIRTH_DATE") %>' MaxDate="01-01-3000" Width="100px">
                                            <DateInput ID="divolBirthdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblDOBReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvVolDOB" runat="server" ControlToValidate="radpvolBirthdate"
                                            Font-Bold="false" Display="Dynamic" ForeColor="Red" ValidationGroup="vgVoluntary"
                                            ErrorMessage="Please enter Birth Date"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblVolBirthDate" runat="server" Text='<%# Eval("VOL_BIRTH_DATE","{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                        Wrap="false" />
                                    <ItemStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="VOL_VOLUME" DataType="System.Decimal" FilterControlAltText="Filter VOL_VOLUME column"
                                    HeaderText="Vol Volume" SortExpression="VOL_VOLUME" UniqueName="VOL_VOLUME">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbVolVolume" runat="server" Text='<%# Bind("VOL_VOLUME") %>'
                                            Width="90%" NumberFormat-DecimalDigits="2" NumberFormat-GroupSeparator="" EnabledStyle-HorizontalAlign="Right"
                                            MaxLength="12">
                                        </telerik:RadNumericTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblVolume" runat="server" SkinID="NoBold" Text='<%# Eval("VOL_VOLUME","{0:n2}") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                    UniqueName="DeleteCommandColumn" ConfirmTextFormatString="Are you sure want to delete the Voluntary Dependents - {0}?"
                                    ConfirmTextFields="PLAN_COVERAGE_TYPES.COVERAGE_TYPES.CVG_TYP_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="EditCommandColumn" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsVoluntryDep" runat="server" ConnectionString="name=EnrollPartyEntities"
                        DefaultContainerName="EnrollPartyEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="VOLUNTARY_DEP_COVERAGES"
                        Include="PLAN_COVERAGE_TYPES.COVERAGE_TYPES" Where="it.PRT_CVG_ID=@PRT_CVG_ID">
                        <WhereParameters>
                            <asp:ControlParameter ControlID="hfVolCvgID" DbType="Int32" PropertyName="Value"
                                Name="PRT_CVG_ID" />
                        </WhereParameters>
                        <InsertParameters>
                            <asp:ControlParameter ControlID="hfVolCvgID" DbType="Int32" PropertyName="Value"
                                Name="PRT_CVG_ID" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
</table>
