<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucReverseClaims.ascx.vb"
    Inherits="Tools_ucReverseClaims" %>
<telerik:RadAjaxLoadingPanel ID="ralpReverseClaims" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbReverseClaims" runat="server">
    <script type="text/javascript">
        var rgReverseAllocationCodes, ReverseClaimDetID, rgReverseJournal;
        var rgRevAllocationCodes, RevClaimDetID, rgRevJournal;
        var RevgrpUsgGridMode = "", RevPreviousRowType;
        var rgReverseClaimsScrollArea, rgReverseClaimsdataHeight, rgReverseClaimsHeaderDiv;
        var rgReverseExcessAmount, rgRevExcessAmount, RevExcAmtGridMode = "";

        function RestrictEnterKeyInRev(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function PreventBackSpaceInRev(sender, e) {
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

        function rtbRevClaims_OnKeyPress(sender, args) {
            if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                if (sender.get_textBoxValue() == "" && ($find("<%= rcbRevStudent.ClientID %>").get_text() == "" || $find("<%= rcbRevStudent.ClientID %>").get_text() == "Select Student")) {
                    document.getElementById("<%= hfRevStuID.ClientID %>").value = "";
                    alert("Please enter Claim # or select student");
                } else {
                    $find("<%= rbRevFindClaims.ClientID %>").click();
                }
                args.set_cancel(true);
            }
        }

        function rbRevFindClaims_OnClientClicking(sender, args) {
            if ($find("<%= rtbRevClaims.ClientID %>").get_textBoxValue() == "" && ($find("<%= rcbRevStudent.ClientID %>").get_text() == "" || $find("<%= rcbRevStudent.ClientID %>").get_text() == "Select Student")) {
                document.getElementById("<%= hfRevStuID.ClientID %>").value = "";
                alert("Please enter Claim # or select student");
                args.set_cancel(true);
            }
        }

        var revalertFlag = "YES";
        function imgRevFindStu_OnClientClick(sender, e) {
            if (document.getElementById("<%= hfOpenRevStudentWindowFlag.ClientID %>").value == "Y") {
                EmptyRevStudentGrid();
                $find("<%= rwRevStudents.ClientID %>").show();
                rgRevStudents_OnGridCreated($find("<%= rgRevStudents.ClientID %>"), "");
                $find("<%= rcbRevSearchStudents.ClientID %>").get_inputDomElement().focus()
            }
            else {
                document.getElementById("<%= hfOpenRevStudentWindowFlag.ClientID %>").value = "Y";
            }
            return false;
        }

        function lnkRevFind_ClientClick(sender, args) {
            BindRevStudentsGrid();
            return false;
        }

        // To bind Student grid after paging, sorting
        function rgRevStudents_OnCommand(sender, args) {
            if (args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize") {
                BindRevStudentsGrid();
                args.set_cancel(true)
            }
        }

        var revRadwindowClose = "";
        // After selecting the student in grid, show that student in combobox
        function revselStudent(sender, args) {
            ucRevSelectedStudentDetails(args.get_item().get_dataItem()["StuID"]);
            $find("<%= rwRevStudents.ClientID %>").close();

            return false;
        }


        function ucRevSelStudentWindowClose() {

        }

        function ucRevSelectedStudentDetails(SelStuID) {
            document.getElementById("<%= hfRevStuID.ClientID %>").value = SelStuID;
            wsPMSystem.GetStudentName(SelStuID,
                                 function GetRevStudentNameSuccess(result) {
                                     if (result.split("|")[0] == "SUCCESS") {
                                         $find("<%= rcbRevStudent.ClientID %>").set_text(result.split("|")[1]);
                                         $find("<%= rcbRevStudent.ClientID %>").requestItems();
                                     }
                                     else
                                         alert("Problem in getting Student Name. Please contact administrator");
                                 },
                                  function GetRevStudentNameFailure() {
                                      alert("Problem in getting Student Name. Please contact administrator");
                                  });
            return false;
        }

        //To close student radwindow
        function CloseRevStudentWindow(sender, args) {
            $find("<%= rtbRevLastName.ClientID %>").set_value("");
            $find("<%= rtbRevFirstName.ClientID %>").set_value("");
            $find("<%= rtbRevStudID.ClientID %>").set_value("");
            $find("<%= rgRevStudents.ClientID %>").get_masterTableView().set_currentPageIndex(0, true);
            $find("<%= rcbRevSearchStudents.ClientID %>").get_items().clear();
            $find("<%= rcbRevSearchStudents.ClientID %>").clearSelection();
            $find("<%= rcbRevSearchStudents.ClientID %>").hideDropDown();
            document.getElementById("<%= chkRevShowAll.ClientID %>").checked = false;
            if (revRadwindowClose != "True") {
                ucRevSelStudentWindowClose();
            }
            revRadwindowClose = "";
        }

        // To display students based on filter conditions
        function BindRevStudentsGrid() {
            $find("<%= ralpReverseClaims.ClientID %>").show("<%= rgRevStudents.ClientID %>");
            var revfilterCond = "";
            var revmasterTableView = $find("<%= rgRevStudents.ClientID %>").get_masterTableView();
            if ($find("<%= rtbRevLastName.ClientID %>").get_value() != "") {
                revfilterCond = revfilterCond + " AND LastName like '" + $find("<%= rtbRevLastName.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbRevFirstName.ClientID %>").get_value() != "") {
                revfilterCond = revfilterCond + " AND FirstName like '" + $find("<%= rtbRevFirstName.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbRevStudID.ClientID %>").get_value() != "") {
                revfilterCond = revfilterCond + " AND StudentID like '" + $find("<%= rtbRevStudID.ClientID %>").get_value() + "%'";
            }

            if (document.getElementById("<%= hfRevRecpGrpID.ClientID %>").value != "") {
                revfilterCond = revfilterCond + " AND GrpID = " + document.getElementById("<%= hfRevRecpGrpID.ClientID %>").value;
            }

            revmasterTableView.clearSelectedItems();
            if ((revfilterCond != "")) {
                $find("<%= rcbRevSearchStudents.ClientID %>").set_text("");
                $find("<%= rcbRevSearchStudents.ClientID %>").get_items().clear();
                $find("<%= rcbRevSearchStudents.ClientID %>").clearSelection();
                $find("<%= rcbRevSearchStudents.ClientID %>").set_emptyMessage("Select");
                wsBackStage.GetStudentList(revmasterTableView.get_currentPageIndex(), revmasterTableView.get_sortExpressions().toString(), revfilterCond, document.getElementById("<%= chkRevShowAll.ClientID %>").checked, "", GetRevStudentsListSuccess, GetRevStudentsListFailure);
            }
            else {
                EmptyRevStudentGrid();
                $find("<%= ralpReverseClaims.ClientID %>").hide("<%= rgRevStudents.ClientID %>");
            }
            return false;
        }

        // To bind students record in grid
        function GetRevStudentsListSuccess(revstudList) {
            var rgRevStudents = $find("<%= rgRevStudents.ClientID %>").get_masterTableView();
            if (revstudList.length > 0) {
                if (revstudList[0].ErrMsg == "SUCCESS") {
                    rgRevStudents.set_dataSource(revstudList)
                    rgRevStudents.dataBind();
                }
                else {
                    alert(revstudList[0].ErrMsg);
                }
            }
            else {
                EmptyRevStudentGrid();
            }

            rgRevStudents_OnGridCreated($find("<%= rgRevStudents.ClientID %>"), "");
            $find("<%= rwRevStudents.ClientID %>").set_height(document.getElementById("<%= tblRevStudents.ClientID %>").clientHeight + 50);

            $find("<%= rtbRevLastName.ClientID %>").focus();
            $find("<%= ralpReverseClaims.ClientID %>").hide("<%= rgRevStudents.ClientID %>")
        }

        function GetRevStudentsListFailure(result) {
            alert(result.get_message());
        }

        function RevTextBoxKeyEvent(sender, event, NextCtrl, PrevCtrl) {
            if (event.keyCode == 13 || event.keyCode == 10) { // While Pressing Enter Key

                if ($find(sender) != null) {
                    $find(sender).set_value($find(sender).get_textBoxValue());
                }
                BindRevStudentsGrid();
                return false;
            }
            else if ((event.shiftKey) && (event.keyCode == 9)) { // While Pressing Shift and Tab Key
                if (PrevCtrl == document.getElementById("<%= lnkRevFind.ClientID %>").id) {
                    document.getElementById("<%= lnkRevFind.ClientID %>").focus();
                }
                else {
                    $find(PrevCtrl).focus();
                }
                return false;
            }
            else if (event.keyCode == 9) { // While Pressing Tab Key
                if (NextCtrl == document.getElementById("<%= lnkRevFind.ClientID %>").id) {
                    document.getElementById("<%= lnkRevFind.ClientID %>").focus();
                }
                else {
                    $find(NextCtrl).focus();
                }
                return false;
            }
        }

        function RevLoadStudentsDate(sender, event, NextCtrl, PrevCtrl) {
            if (event.keyCode == 13 || event.keyCode == 10) { // While Pressing Enter Key
                BindRevStudentsGrid();
                return false;
            }
            else if ((event.shiftKey) && (event.keyCode == 9)) { // While Pressing Shift + Tab Key
                $find(PrevCtrl).focus();
                return false;
            }
            else if (event.keyCode == 9) { // While Pressing Tab Key
                if (NextCtrl == document.getElementById("<%= lnkRevFind.ClientID %>").id) {
                    document.getElementById("<%= lnkRevFind.ClientID %>").focus();
                } else {
                    $find(NextCtrl).focus();
                }
                return false;
            }
        }

        function rdpRevBirthDate_OnClientDateChanged(sender, args) {
            BindRevStudentsGrid();
        }

        function EmptyRevStudentGrid() {
            $find("<%= rgRevStudents.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            $find("<%= rgRevStudents.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgRevStudents.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwRevStudents.ClientID %>").set_height(300);
        }

        function rcbRevSearchStudents_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["ShowAll"] = document.getElementById("<%= chkRevShowAll.ClientID %>").checked;
            args.get_context()["GrpID"] = document.getElementById("<%= hfRevRecpGrpID.ClientID %>").value;
        }

        function rcbRevSearchStudents_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    var item = sender.get_items().getItem(0);
                }
                else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                    sender.get_items().clear();
                    sender.hideDropDown();
                    if (revalertFlag == "YES") {
                        revalertFlag = "NO";
                        alert("Session Expired");
                        return false;
                    }
                }
                else {
                    if (sender.get_items().getItem(0).get_text() == "Error") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (revalertFlag == "YES") {
                            revalertFlag = "NO";
                            alert("Problem in getting students. Please contact administrator");
                            return false;
                        }
                    }
                }
            }

        }

        function rcbRevSearchStudents_OnClientSelectedIndexChanged(sender, args) {
            ucRevSelectedStudentDetails($find("<%= rcbRevSearchStudents.ClientID %>").get_value());
            $find("<%= rwRevStudents.ClientID %>").close();
        }

        function rgRevStudents_OnGridCreated(sender, args) {

            var revscrollArea = sender.GridDataDiv;
            var revdataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (revscrollArea != null) {
                if (200 > revdataHeight) {
                    revscrollArea.style.height = revdataHeight + 17 + "px";
                }
                else {
                    revscrollArea.style.height = 200 + "px";
                }
            }
        }


        function rcbRevStudent_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["ShowAll"] = true;
            args.get_context()["GrpID"] = document.getElementById("<%= hfRevRecpGrpID.ClientID %>").value;
        }

        function rcbRevStudent_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    var item = sender.get_items().getItem(0);
                }
                else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                    sender.get_items().clear();
                    sender.hideDropDown();
                    if (revalertFlag == "YES") {
                        revalertFlag = "NO";
                        alert("Session Expired");
                        return false;
                    }
                }
                else {
                    if (sender.get_items().getItem(0).get_text() == "Error") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (revalertFlag == "YES") {
                            revalertFlag = "NO";
                            alert("Problem in getting students. Please contact administrator");
                            return false;
                        }
                    }
                }
            }

        }

        function rcbRevStudent_OnClientSelectedIndexChanged(sender, args) {
            if ($find("<%= rtbRevClaims.ClientID %>").get_textBoxValue() == "" && ($find("<%= rcbRevStudent.ClientID %>").get_text() == "" || $find("<%= rcbRevStudent.ClientID %>").get_text() == "Select Student")) {
                document.getElementById("<%= hfOpenRevStudentWindowFlag.ClientID %>").value = "N";
                document.getElementById("<%= hfRevStuID.ClientID %>").value = "";
                alert("Please enter Claim # or select student");
            } else {
                document.getElementById("<%= hfOpenRevStudentWindowFlag.ClientID %>").value = "N";
                document.getElementById("<%= hfRevStuID.ClientID %>").value = sender.get_value();
                $find("<%= rbRevFindClaims.ClientID %>").click();
            }
        }

        function rcbRevStudent_OnClientFocus(sender, args) {
            if (sender.get_text() == "" || sender.get_text() == "Select Student") {
                document.getElementById("<%= hfRevStuID.ClientID %>").value = "";
                sender.set_emptyMessage("");
            }

        }

        function rcbRevStudent_OnClientBlur(sender, args) {
            if (sender.get_text() == "" || sender.get_text() == "Select Student") {
                document.getElementById("<%= hfRevStuID.ClientID %>").value = "";
                sender.set_emptyMessage("Select Student");
            }
        }

        var btnRevReverseClaimDtls = "";

        function imgRevReverseClaim_OnClientClick(RevClmHdrID, itemIndex, studentName) {
            btnRevReverseClaimDtls = "";
            document.getElementById("<%=hfRevClmHdrID.ClientID %>").value = RevClmHdrID;
            document.getElementById("<%=hfRevExpClaimIndex.ClientID %>").value = itemIndex;
            document.getElementById("<%=lblRevClaimValue.ClientID %>").innerHTML = RevClmHdrID;
            document.getElementById("<%=lblRevStuNameValue.ClientID %>").innerHTML = studentName;
            document.getElementById("<%=lblRevProcedureCode.ClientID %>").style.display = "none";
            document.getElementById("<%=lblRevProcedureCodeValue.ClientID %>").style.display = "none";

            $find("<%= rtbRevNotes.ClientID %>").set_value("");
            $find("<%= rwReverseNotes.ClientID %>").show();
            return false;
        }

        function imgRevReverseClaimDet_OnClientClick(sender) {
            btnRevReverseClaimDtls = document.getElementById(sender.id.replace("imgRevReverseClaimDet", "btnRevReverseClaimDtls"));
            document.getElementById("<%=lblRevClaimValue.ClientID %>").innerHTML = document.getElementById("<%= hfRevClmHdrID.ClientID %>").value;
            document.getElementById("<%=lblRevStuNameValue.ClientID %>").innerHTML = document.getElementById("<%= hfRevStudentName.ClientID %>").value;
            document.getElementById("<%=lblRevProcedureCode.ClientID %>").style.display = "";
            document.getElementById("<%=lblRevProcedureCodeValue.ClientID %>").style.display = "";
            document.getElementById("<%=lblRevProcedureCodeValue.ClientID %>").innerHTML = document.getElementById(sender.id.replace("imgRevReverseClaimDet", "lblReverseLegProcCode")).innerHTML;

            $find("<%= rtbRevNotes.ClientID %>").set_value("");
            $find("<%= rwReverseNotes.ClientID %>").show();
            return false;
        }


        function rbRevOK_OnClientClicked(sender, args) {
            if ($find("<%= rtbRevNotes.ClientID %>").get_value() == "") {
                alert("Please enter Notes");
            } else {
                $find("<%= rwReverseNotes.ClientID %>").close();
                if (btnRevReverseClaimDtls == "") {
                    document.getElementById("<%= btnRevReverseClaim.ClientID %>").click();
                }
                else {
                    btnRevReverseClaimDtls.click();
                }
            }
        }

        function rbRevCncl_OnClientClicked(sender, args) {
            btnRevReverseClaimDtls = "";
            $find("<%= rtbRevNotes.ClientID %>").set_value("");
            $find("<%= rwReverseNotes.ClientID %>").close();
        }

        function rwRevReverseClaim_OnClientShow(sender, args) {
            ResizeRevWindow();
        }

        function ResizeRevWindow() {
            var browserWinHeight, browserWinWidth;

            if (typeof (window.innerWidth) == 'number') {
                //Non-IE                  
                browserWinHeight = window.innerHeight;
                browserWinWidth = window.innerWidth;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'                   
                browserWinHeight = document.documentElement.clientHeight;
                browserWinWidth = document.documentElement.clientWidth;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                browserWinHeight = document.body.clientHeight;
                browserWinWidth = document.body.clientWidth;
            }

            if ($find("<%= rwRevReverseClaim.ClientID%>") != null) {
                $find("<%= rwRevReverseClaim.ClientID%>").set_width(browserWinWidth - 100);
                $find("<%= rwRevReverseClaim.ClientID%>").set_height(browserWinHeight - 100);
            }

            if ((document.getElementById("<%= divPostAfterRev.ClientID %>") != undefined) && ($find("<%= rwRevReverseClaim.ClientID%>") != null)) {

                if (document.getElementById("<%= divPostAfterRev.ClientID %>").clientHeight == 0 || (document.getElementById("<%= divPostAfterRev.ClientID %>").clientHeight > $find("<%= rwRevReverseClaim.ClientID%>").get_height())) {
                    divPostAfterRevMaxHeight = $find("<%= rwRevReverseClaim.ClientID%>").get_height() - 107;
                }
                else {
                    divPostAfterRevMaxHeight = document.getElementById("<%= divPostAfterRev.ClientID %>").clientHeight;
                    $find("<%= rwRevReverseClaim.ClientID%>").set_height(divPostAfterRevMaxHeight + 110);
                }


                var dlRevClaimDetails = document.getElementById("<%= dlRevClaimDetails.ClientID %>");
                if (dlRevClaimDetails.rows.length != 0) {
                    for (var i = 0; i < dlRevClaimDetails.rows.length; i++) {
                        var rgReversedPymts = $telerik.findControl(dlRevClaimDetails.rows[i], "rgReversedPymts");
                        rgReversedPymts_OnGridCreated(rgReversedPymts, '');
                    }
                }

                if (divPostAfterRevMaxHeight > document.getElementById("<%= divPostAfterRev.ClientID %>").clientHeight) {
                    document.getElementById("<%= divPostAfterRev.ClientID %>").style.height = document.getElementById("<%= divPostAfterRev.ClientID %>").clientHeight + 'px';
                }
                else {
                    document.getElementById("<%= divPostAfterRev.ClientID %>").style.height = divPostAfterRevMaxHeight + 'px';
                }

                $find("<%= rwRevReverseClaim.ClientID%>").set_height(parseInt(document.getElementById("<%= divPostAfterRev.ClientID %>").style.height.split('px')[0]) + 130);
            }

            if ($find("<%= rwRevReverseClaim.ClientID%>") != null)
                $find("<%= rwRevReverseClaim.ClientID%>").center();
        }


        function rgReversedPymts_OnGridCreated(sender, args) {
            var rgReversedPymtsGridHt = $find("<%= rwRevReverseClaim.ClientID%>").get_height() * 0.2;
            var rgReversedPymtsScrollArea = sender.GridDataDiv;
            var rgReversedPymtsdataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (rgReversedPymtsScrollArea != null) {
                if (rgReversedPymtsGridHt > rgReversedPymtsdataHeight) {
                    rgReversedPymtsScrollArea.style.height = rgReversedPymtsdataHeight + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    rgReversedPymtsScrollArea.style.height = rgReversedPymtsGridHt + "px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }
        }


        // Bind Journal Grid - Begin
        function lnkReverseJournal_OnClientClick(sender) {
            if (sender.innerHTML == "Journal") {
                sender.innerHTML = "Hide Journal";
                rgReverseJournal = $find(sender.id.replace("lnkReverseJournal", "rgReverseJournal"));
                $find(rgReverseJournal.get_id()).get_element().style.display = "";
                ReverseClaimDetID = document.getElementById(sender.id.replace("lnkReverseJournal", "hfReverseClaimDetID")).value;

                BindReverseJournalGrid(RevClaimDetID);
            } else {
                sender.innerHTML = "Journal";
                rgReverseJournal = $find(sender.id.replace("lnkReverseJournal", "rgReverseJournal"));
                EmptyReverseJournalGrid();
                $find(rgReverseJournal.get_id()).get_element().style.display = "none";
                rgReverseClaims_OnGridCreated($find("<%= rgReverseClaims.ClientID %>"), '');
            }
            return false;
        }

        function lnkRevJournal_OnClientClick(sender) {
            if (sender.innerHTML == "Journal") {
                sender.innerHTML = "Hide Journal";
                rgRevJournal = $find(sender.id.replace("lnkRevJournal", "rgRevJournal"));
                $find(rgRevJournal.get_id()).get_element().style.display = "";
                RevClaimDetID = document.getElementById(sender.id.replace("lnkRevJournal", "hfRevClaimDetID")).value;

                BindRevJournalGrid(RevClaimDetID);
            } else {
                sender.innerHTML = "Journal";
                rgRevJournal = $find(sender.id.replace("lnkRevJournal", "rgRevJournal"));
                EmptyRevJournalGrid();
                $find(rgRevJournal.get_id()).get_element().style.display = "none";
            }
            return false;
        }

        function BindReverseJournalGrid() {
            $find("<%= ralpReverseClaims.ClientID %>").show(rgReverseJournal.get_id());
            wsPMSystem.GetJournalList(ReverseClaimDetID, GetReverseJournalSuccess, GetReverseJournalFailure);
        }

        function BindRevJournalGrid() {
            $find("<%= ralpReverseClaims.ClientID %>").show(rgRevJournal.get_id());
            wsPMSystem.GetJournalList(RevClaimDetID, GetRevJournalSuccess, GetRevJournalFailure);
        }

        function GetReverseJournalSuccess(RevjournalList) {
            var masterTableView = rgReverseJournal.get_masterTableView();
            if (RevjournalList.length > 0) {
                if (RevjournalList[0].ErrMsg == "SUCCESS") {
                    masterTableView.set_dataSource(RevjournalList);
                    masterTableView.dataBind();
                }
                else {
                    alert(RevjournalList[0].ErrMsg);
                }
            }
            else {
                EmptyReverseJournalGrid();
            }
            rgReverseJournal_OnGridCreated($find(rgReverseJournal.get_id()), '');
            $find("<%= ralpReverseClaims.ClientID %>").hide(rgReverseJournal.get_id());
            return false;
        }

        function GetRevJournalSuccess(RevjournalList) {
            var masterTableView = rgRevJournal.get_masterTableView();
            if (RevjournalList.length > 0) {
                if (RevjournalList[0].ErrMsg == "SUCCESS") {
                    masterTableView.set_dataSource(RevjournalList);
                    masterTableView.dataBind();
                }
                else {
                    alert(RevjournalList[0].ErrMsg);
                }
            }
            else {
                EmptyRevJournalGrid();
            }
            rgRevJournal_OnGridCreated($find(rgRevJournal.get_id()), '');
            $find("<%= ralpReverseClaims.ClientID %>").hide(rgRevJournal.get_id());
            return false;
        }

        function GetReverseJournalFailure(result) {
            alert(result.get_message());
        }

        function GetRevJournalFailure(result) {
            alert(result.get_message());
        }

        function EmptyReverseJournalGrid() {
            $find(rgReverseJournal.get_id()).get_masterTableView().set_dataSource(new Array());
            $find(rgReverseJournal.get_id()).get_masterTableView().dataBind();
        }

        function EmptyRevJournalGrid() {
            $find(rgRevJournal.get_id()).get_masterTableView().set_dataSource(new Array());
            $find(rgRevJournal.get_id()).get_masterTableView().dataBind();
        }

        function rgReverseJournal_OnGridCreated(sender, args) {
            var ReversebrowserWinHeight;
            if (typeof (window.innerWidth) == 'number') {
                //Non-IE                  
                ReversebrowserWinHeight = window.innerHeight;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'                   
                ReversebrowserWinHeight = document.documentElement.clientHeight;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                ReversebrowserWinHeight = document.body.clientHeight;
            }


            var ReverseJournalGridHt = ReversebrowserWinHeight * 0.25;
            var ReverseJournalScrollArea = sender.GridDataDiv;
            var ReverseJournaldataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (ReverseJournalScrollArea != null) {
                if (ReverseJournalGridHt > ReverseJournaldataHeight) {
                    ReverseJournalScrollArea.style.height = ReverseJournaldataHeight + 20 + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    ReverseJournalScrollArea.style.height = ReverseJournalGridHt + "px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                rgReverseClaims_OnGridCreated($find("<%= rgReverseClaims.ClientID %>"), '');
            }
        }

        function rgRevJournal_OnGridCreated(sender, args) {
            var RevbrowserWinHeight;
            if (typeof (window.innerWidth) == 'number') {
                //Non-IE                  
                RevbrowserWinHeight = window.innerHeight;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'                   
                RevbrowserWinHeight = document.documentElement.clientHeight;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                RevbrowserWinHeight = document.body.clientHeight;
            }

            var RevJournalGridHt = RevbrowserWinHeight * 0.25;
            var RevJournalScrollArea = sender.GridDataDiv;
            var RevJournaldataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (RevJournalScrollArea != null) {
                if (RevJournalGridHt > RevJournaldataHeight) {
                    RevJournalScrollArea.style.height = RevJournaldataHeight + 20 + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    RevJournalScrollArea.style.height = RevJournalGridHt + "px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

            }
        }
        // Bind Journal Grid - End

        //Bind Allocation code for Reverse claims - Begin  

        function lnkReverseAddAllocationCodes_OnClientClick(sender) {
            if (sender.innerHTML == "Allocation Codes") {
                sender.innerHTML = "Hide Allocation Codes";
                rgReverseAllocationCodes = $find(sender.id.replace("lnkReverseAddAllocationCodes", "rgReverseAllocationCodes"));
                $find(rgReverseAllocationCodes.get_id()).get_element().style.display = "";
                ReverseClaimDetID = document.getElementById(sender.id.replace("lnkReverseAddAllocationCodes", "hfReverseClaimDetID")).value;

                BindReverseAllocationCodes(ReverseClaimDetID);
            } else {
                sender.innerHTML = "Allocation Codes";
                rgReverseAllocationCodes = $find(sender.id.replace("lnkReverseAddAllocationCodes", "rgReverseAllocationCodes"));
                EmptyReverseAllocGrid();
                $find(rgReverseAllocationCodes.get_id()).get_element().style.display = "none";
                rgReverseClaims_OnGridCreated($find("<%= rgReverseClaims.ClientID %>"), '');
            }
            return false;
        }

        function BindReverseAllocationCodes() {
            $find("<%= ralpReverseClaims.ClientID %>").show(rgReverseAllocationCodes.get_id());
            var revReceiptID = document.getElementById("<%= hfRevReceiptID.ClientID %>").value;
            wsPMSystem.GetAllocationCodeList(ReverseClaimDetID, GetReverseAllocationCodeListSuccess, GetReverseAllocationCodeListFailure)
        }

        function GetReverseAllocationCodeListSuccess(allocList) {
            var masterTableView = rgReverseAllocationCodes.get_masterTableView();
            if (allocList.length > 0) {
                if (allocList[0].ErrMsg == "SUCCESS") {
                    masterTableView.set_dataSource(allocList);
                    masterTableView.dataBind();
                }
                else {
                    alert(allocList[0].ErrMsg);
                }
            }
            else {
                EmptyReverseAllocGrid();
            }
            rgReverseAllocationCodes_OnGridCreated($find(rgReverseAllocationCodes.get_id()), '');
            $find("<%= ralpReverseClaims.ClientID %>").hide(rgReverseAllocationCodes.get_id());
            return false;
        }

        function GetReverseAllocationCodeListFailure(result) {
            alert(result.get_message());
        }

        function EmptyReverseAllocGrid() {
            $find(rgReverseAllocationCodes.get_id()).get_masterTableView().set_dataSource(new Array());
            $find(rgReverseAllocationCodes.get_id()).get_masterTableView().dataBind();
        }

        function rgReverseAllocationCodes_OnGridCreated(sender, args) {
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

            var ReverseAllocCodeGridHt = browserWinHeight * 0.1;
            var ReverseAllocCodeScrollArea = sender.GridDataDiv;
            var ReverseAllocCodedataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (ReverseAllocCodeScrollArea != null) {
                if (ReverseAllocCodeGridHt > ReverseAllocCodedataHeight) {
                    ReverseAllocCodeScrollArea.style.height = ReverseAllocCodedataHeight + 20 + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    ReverseAllocCodeScrollArea.style.height = ReverseAllocCodeGridHt + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%"; ;
                }
                rgReverseClaims_OnGridCreated($find("<%= rgReverseClaims.ClientID %>"), '');
            }
        }

        function lnkRevAddAllocationCodes_OnClientClick(sender) {
            if (sender.innerHTML == "Allocation Codes") {
                sender.innerHTML = "Hide Allocation Codes";
                rgRevAllocationCodes = $find(sender.id.replace("lnkRevAddAllocationCodes", "rgRevAllocationCodes"));
                $find(rgRevAllocationCodes.get_id()).get_element().style.display = "";
                RevClaimDetID = document.getElementById(sender.id.replace("lnkRevAddAllocationCodes", "hfRevClaimDetID")).value;

                EmptyRevAllocGrid();
                rgRevAllocationCodes_OnGridCreated($find(rgRevAllocationCodes.get_id()), '');
                $find("<%= ralpReverseClaims.ClientID %>").hide(rgRevAllocationCodes.get_id());

            } else {
                if (rgRevAllocationCodes.get_batchEditingManager().hasChanges(rgRevAllocationCodes.get_masterTableView())) {
                    alert("There are unsaved changes. Please save or cancel the changes.");
                } else {
                    sender.innerHTML = "Allocation Codes";
                    rgRevAllocationCodes = $find(sender.id.replace("lnkRevAddAllocationCodes", "rgRevAllocationCodes"));
                    EmptyRevAllocGrid();
                    $find(rgRevAllocationCodes.get_id()).get_element().style.display = "none";
                }
            }
            return false;
        }

        function EmptyRevAllocGrid() {
            $find(rgRevAllocationCodes.get_id()).get_masterTableView().set_dataSource(new Array());
            $find(rgRevAllocationCodes.get_id()).get_masterTableView().dataBind();
        }

        function rgRevAllocationCodes_OnGridCreated(sender, args) {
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

            var RevAllocCodeGridHt = browserWinHeight * 0.1;
            var RevAllocCodeScrollArea = sender.GridDataDiv;
            var RevAllocCodedataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (RevAllocCodeScrollArea != null) {
                if (RevAllocCodeGridHt > RevAllocCodedataHeight) {
                    RevAllocCodeScrollArea.style.height = RevAllocCodedataHeight + 20 + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    RevAllocCodeScrollArea.style.height = RevAllocCodeGridHt + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%"; ;
                }
            }
        }

        function revAllocInsert_Click(sender) {
            rgRevAllocationCodes = $find(sender.id.split("rgRevAllocationCodes")[0] + "rgRevAllocationCodes");
            RevgrpUsgGridMode = "Insert";
            rgRevAllocationCodes.get_batchEditingManager().addNewRecord(rgRevAllocationCodes.get_masterTableView());
            return false;
        }

        function RevCancelChanges_OnClientClick(sender) {
            rgRevAllocationCodes = $find(sender.id.split("rgRevAllocationCodes")[0] + "rgRevAllocationCodes");
            if (rgRevAllocationCodes.get_masterTableView() != null) {
                if (rgRevAllocationCodes != null) {
                    if (rgRevAllocationCodes.get_masterTableView().get_dataItems().length != 0) {
                        for (var i = rgRevAllocationCodes.get_masterTableView().get_dataItems().length - 1; i < rgRevAllocationCodes.get_masterTableView().get_dataItems().length; i--) {
                            if (rgRevAllocationCodes.get_masterTableView().get_dataItems().length != 0) {
                                var revrow = rgRevAllocationCodes.get_masterTableView().get_dataItems()[i];
                                var rev_amdRecClmDetID_Cell = revrow.get_cell("amdRecClmDetID");
                                var rev_amdRecClmDetID_CellValue = rgRevAllocationCodes.get_batchEditingManager().getCellValue(rev_amdRecClmDetID_Cell);
                                if (rev_amdRecClmDetID_CellValue == "") {
                                    rgRevAllocationCodes.get_masterTableView().deleteItem(revrow.get_element());
                                }
                            } else
                                break;
                        }

                        //Added by Balkis on 12-31-2015 - To calculate claim and procedure open amount while cancel changes click                       

                        var revchargeAmt, revDiscount, revInsPaid, revCopay, revDeductibles, revCoIns, revprocOpen;

                        var rntRevChargeAmt = $find(rgRevAllocationCodes.get_id().replace("rgRevAllocationCodes", "rntRevChargeAmt"));
                        var rntRevDiscount = $find(rgRevAllocationCodes.get_id().replace("rgRevAllocationCodes", "rntRevDiscount"));
                        var rntRevInsPaid = $find(rgRevAllocationCodes.get_id().replace("rgRevAllocationCodes", "rntRevInsPaid"));
                        var rntRevCopay = $find(rgRevAllocationCodes.get_id().replace("rgRevAllocationCodes", "rntRevCopay"));
                        var rntRevDeduction = $find(rgRevAllocationCodes.get_id().replace("rgRevAllocationCodes", "rntRevDeduction"));
                        var rntRevCoIns = $find(rgRevAllocationCodes.get_id().replace("rgRevAllocationCodes", "rntRevCoIns"));
                        //var rgRevAllocationCodes = rgRevAllocationCodes;
                        var lblRevProcOpenValue = document.getElementById(rgRevAllocationCodes.get_id().replace("rgRevAllocationCodes", "lblRevProcOpenValue"));
                        var lblRevProcOpenValueToCalc = document.getElementById(rgRevAllocationCodes.get_id().replace("rgRevAllocationCodes", "lblRevProcOpenValueToCalc"));
                        var rntRevProcOpenValue = $find(rgRevAllocationCodes.get_id().replace("rgRevAllocationCodes", "rntRevProcOpenValue"));
                        var revaddAllocAmt = 0;

                        if (rntRevChargeAmt.get_value() != "")
                            revchargeAmt = rntRevChargeAmt.get_value();
                        else
                            revchargeAmt = 0;

                        if (rntRevDiscount.get_value() != "")
                            revDiscount = rntRevDiscount.get_value();
                        else
                            revDiscount = 0;

                        if (rntRevInsPaid.get_value() != "")
                            revInsPaid = rntRevInsPaid.get_value();
                        else
                            revInsPaid = 0;

                        if (rntRevCopay.get_value() != "")
                            revCopay = rntRevCopay.get_value();
                        else
                            revCopay = 0;

                        if (rntRevDeduction.get_value() != "")
                            revDeductibles = rntRevDeduction.get_value();
                        else
                            revDeductibles = 0;

                        if (rntRevCoIns.get_value() != "")
                            revCoIns = rntRevCoIns.get_value();
                        else
                            revCoIns = 0;

                        if (rgRevAllocationCodes != null) {
                            if (rgRevAllocationCodes.get_masterTableView().get_dataItems().length != 0) {
                                for (var i = 0; i < rgRevAllocationCodes.get_masterTableView().get_dataItems().length; i++) {
                                    var row = rgRevAllocationCodes.get_masterTableView().get_dataItems()[i];
                                    var rev_amount_cell = row.get_cell("Amount");
                                    var rev_amount_CellValue = rgRevAllocationCodes.get_batchEditingManager().getCellValue(rev_amount_cell);
                                    revaddAllocAmt = parseFloat(revaddAllocAmt) + parseFloat(rev_amount_CellValue);
                                }
                            }
                        }

                        revprocOpen = parseFloat(rntRevProcOpenValue.get_value()) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));

                        lblRevProcOpenValue.innerHTML = parseFloat(revprocOpen).toLocaleString('en-US');
                        lblRevProcOpenValueToCalc.innerHTML = parseFloat(revprocOpen);

                        var dlRevClaimDetails = document.getElementById(rgRevAllocationCodes.get_id().split("dlRevClaimDetails")[0] + "dlRevClaimDetails");
                        var lblRevClaimOpenAmtValue = document.getElementById(dlRevClaimDetails.id.replace("dlRevClaimDetails", "lblRevClaimOpenAmtValue"));

                        var revClaimOpenAmt = 0;
                        for (var i = 0; i < dlRevClaimDetails.rows.length; i++) {
                            revClaimOpenAmt = parseFloat(revClaimOpenAmt) + parseFloat($telerik.findElement(dlRevClaimDetails.rows[i], "lblRevProcOpenValueToCalc").innerHTML); ;
                        }

                        lblRevClaimOpenAmtValue.innerHTML = parseFloat(revClaimOpenAmt).toLocaleString('en-US');

                        if (lblRevClaimOpenAmtValue.innerHTML == 0)
                            lblRevClaimOpenAmtValue.style.color = "green";
                        else if (lblRevClaimOpenAmtValue.innerHTML > 0)
                            lblRevClaimOpenAmtValue.style.color = "black";
                        else if (lblRevClaimOpenAmtValue.innerHTML < 0)
                            lblRevClaimOpenAmtValue.style.color = "red";


                        if (lblRevProcOpenValue.innerHTML == 0)
                            lblRevProcOpenValue.style.color = "green";
                        else if (lblRevProcOpenValue.innerHTML > 0)
                            lblRevProcOpenValue.style.color = "black";
                        else if (lblRevProcOpenValue.innerHTML < 0)
                            lblRevProcOpenValue.style.color = "red";
                        /////////////////////////////////////////////////////////////////////////////////////////////////////////

                    }
                }
            }

            EmptyRevAllocGrid();
            rgRevAllocationCodes_OnGridCreated($find(rgRevAllocationCodes.get_id()), '');
            $find("<%= ralpReverseClaims.ClientID %>").hide(rgRevAllocationCodes.get_id());
            return false;
        }

        function rgRevAllocationCodes_OnRowClick(sender, args) {
            if (args.get_itemIndexHierarchical() > -1)
                RevgrpUsgGridMode = "Edit";
            else
                RevgrpUsgGridMode = "Insert";
        }

        function rgRevAllocationCodes_OnBatchEditOpening(sender, args) {
            if (RevgrpUsgGridMode == "Edit") {
                args.set_cancel(true);
            }
            if (args.get_columnUniqueName() == "DocNum") {
                args.set_cancel(true);
            }
        }

        function rgRevAllocationCodes_OnBatchEditOpened(sender, args) {
            if (args.get_columnUniqueName() == "AllocCode") {
                rcbRevAllocCodes = $telerik.findElement(args.get_cell(), "rcbRevAllocCodes");
                if (rcbRevAllocCodes) {
                    if ($find(rcbRevAllocCodes.id).get_text() != "") {

                        var comboItem = $find(rcbRevAllocCodes.id).findItemByValue($find(rcbRevAllocCodes.id).get_text());
                        if (comboItem == null) {
                            var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                            comboItem.set_text($find(rcbRevAllocCodes.id).get_text());
                            comboItem.set_value($find(rcbRevAllocCodes.id).get_text());
                            $find(rcbRevAllocCodes.id).trackChanges();
                            $find(rcbRevAllocCodes.id).get_items().add(comboItem);
                            comboItem.select();
                            $find(rcbRevAllocCodes.id).commitChanges();
                        }
                        else {
                            comboItem.select();
                        }
                    }
                }

                if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                    for (var i = 0; i < $find(sender.get_id()).get_masterTableView().get_dataItems().length; i++) {
                        var revallocrow = $find(sender.get_id()).get_masterTableView().get_dataItems()[i];
                        if (revallocrow.get_itemIndexHierarchical().indexOf("-") != -1)
                            $find(sender.get_id()).get_masterTableView().getCellByColumnUniqueName(revallocrow, "revDeleteAllocCodes").style.visibility = "hidden";
                        else
                            break;
                    }
                }
            }
            if (args.get_columnUniqueName() == "Amount") {
                rntRevAmount = $telerik.findElement(args.get_cell(), "rntRevAmount");
                if ($find(rntRevAmount.id).get_value() == "")
                    $find(rntRevAmount.id).set_value(0);
                rgRevAllocationCodes_OnGridCreated($find(sender.get_id()), '');
            }
        }


        function rgRevAllocationCodes_OnBatchEditClosing(sender, args) {

            if (args.get_columnUniqueName() == "AllocCode") {
                rcbRevAllocCodes = $telerik.findElement(args.get_cell(), "rcbRevAllocCodes");
                if (rcbRevAllocCodes) {
                    if ($find(rcbRevAllocCodes.id).get_selectedItem() != null)
                        $find(rcbRevAllocCodes.id).get_selectedItem().get_attributes().setAttribute("allocType", undefined);
                }
            }

            if (args.get_columnUniqueName() == "AllocType") {
                lblRevEditAllocType = $telerik.findElement(args.get_cell(), "lblRevEditAllocType");
                if (lblRevEditAllocType) {
                    RevPreviousRowType = lblRevEditAllocType.innerHTML
                }
            }
        }

        function rgRevAllocationCodes_OnBatchEditClosed(sender, args) {
            if (args.get_columnUniqueName() == "AllocType") {
                lblRevEditAllocType = $telerik.findElement(args.get_cell(), "lblRevEditAllocType");
                if (lblRevEditAllocType) {
                    lblRevEditAllocType.innerHTML = RevPreviousRowType;
                }

                if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                    for (var i = 0; i < $find(sender.get_id()).get_masterTableView().get_dataItems().length; i++) {
                        var revallocrow = $find(sender.get_id()).get_masterTableView().get_dataItems()[i];
                        if (revallocrow.get_itemIndexHierarchical().indexOf("-") != -1)
                            $find(sender.get_id()).get_masterTableView().getCellByColumnUniqueName(revallocrow, "revDeleteAllocCodes").style.visibility = "";
                        else
                            break;
                    }
                }
            }
            if (args.get_columnUniqueName() == "Amount") {
                rgRevAllocationCodes_OnGridCreated($find(sender.get_id()), '');
            }
        }

        function rgRevAllocationCodes_OnRowDeleted(sender, args) {
            rgRevAllocationCodes_OnGridCreated($find(sender.get_id()), '');

            //Added by Balkis on 12-31-2015 - To calculate claim and procedure open amount while Delete                      

            var revchargeAmt, revDiscount, revInsPaid, revCopay, revDeductibles, revCoIns, revprocOpen;

            var rntRevChargeAmt = $find(sender.get_id().replace("rgRevAllocationCodes", "rntRevChargeAmt"));
            var rntRevDiscount = $find(sender.get_id().replace("rgRevAllocationCodes", "rntRevDiscount"));
            var rntRevInsPaid = $find(sender.get_id().replace("rgRevAllocationCodes", "rntRevInsPaid"));
            var rntRevCopay = $find(sender.get_id().replace("rgRevAllocationCodes", "rntRevCopay"));
            var rntRevDeduction = $find(sender.get_id().replace("rgRevAllocationCodes", "rntRevDeduction"));
            var rntRevCoIns = $find(sender.get_id().replace("rgRevAllocationCodes", "rntRevCoIns"));
            var rgRevAllocationCodes = sender;
            var lblRevProcOpenValue = document.getElementById(sender.get_id().replace("rgRevAllocationCodes", "lblRevProcOpenValue"));
            var lblRevProcOpenValueToCalc = document.getElementById(sender.get_id().replace("rgRevAllocationCodes", "lblRevProcOpenValueToCalc"));
            var rntRevProcOpenValue = $find(sender.get_id().replace("rgRevAllocationCodes", "rntRevProcOpenValue"));
            var revaddAllocAmt = 0;

            if (rntRevChargeAmt.get_value() != "")
                revchargeAmt = rntRevChargeAmt.get_value();
            else
                revchargeAmt = 0;

            if (rntRevDiscount.get_value() != "")
                revDiscount = rntRevDiscount.get_value();
            else
                revDiscount = 0;

            if (rntRevInsPaid.get_value() != "")
                revInsPaid = rntRevInsPaid.get_value();
            else
                revInsPaid = 0;

            if (rntRevCopay.get_value() != "")
                revCopay = rntRevCopay.get_value();
            else
                revCopay = 0;

            if (rntRevDeduction.get_value() != "")
                revDeductibles = rntRevDeduction.get_value();
            else
                revDeductibles = 0;

            if (rntRevCoIns.get_value() != "")
                revCoIns = rntRevCoIns.get_value();
            else
                revCoIns = 0;

            if (rgRevAllocationCodes != null) {
                if (rgRevAllocationCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgRevAllocationCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgRevAllocationCodes.get_masterTableView().get_dataItems()[i];
                        var rev_amount_cell = row.get_cell("Amount");
                        var rev_amount_CellValue = rgRevAllocationCodes.get_batchEditingManager().getCellValue(rev_amount_cell);
                        revaddAllocAmt = parseFloat(revaddAllocAmt) + parseFloat(rev_amount_CellValue);
                    }
                }
            }

            revprocOpen = parseFloat(rntRevProcOpenValue.get_value()) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));

            lblRevProcOpenValue.innerHTML = parseFloat(revprocOpen).toLocaleString('en-US');
            lblRevProcOpenValueToCalc.innerHTML = parseFloat(revprocOpen);

            var dlRevClaimDetails = document.getElementById(rgRevAllocationCodes.get_id().split("dlRevClaimDetails")[0] + "dlRevClaimDetails");
            var lblRevClaimOpenAmtValue = document.getElementById(dlRevClaimDetails.id.replace("dlRevClaimDetails", "lblRevClaimOpenAmtValue"));

            var revClaimOpenAmt = 0;
            for (var i = 0; i < dlRevClaimDetails.rows.length; i++) {
                revClaimOpenAmt = parseFloat(revClaimOpenAmt) + parseFloat($telerik.findElement(dlRevClaimDetails.rows[i], "lblRevProcOpenValueToCalc").innerHTML); ;
            }

            lblRevClaimOpenAmtValue.innerHTML = parseFloat(revClaimOpenAmt).toLocaleString('en-US');

            if (lblRevClaimOpenAmtValue.innerHTML == 0)
                lblRevClaimOpenAmtValue.style.color = "green";
            else if (lblRevClaimOpenAmtValue.innerHTML > 0)
                lblRevClaimOpenAmtValue.style.color = "black";
            else if (lblRevClaimOpenAmtValue.innerHTML < 0)
                lblRevClaimOpenAmtValue.style.color = "red";


            if (lblRevProcOpenValue.innerHTML == 0)
                lblRevProcOpenValue.style.color = "green";
            else if (lblRevProcOpenValue.innerHTML > 0)
                lblRevProcOpenValue.style.color = "black";
            else if (lblRevProcOpenValue.innerHTML < 0)
                lblRevProcOpenValue.style.color = "red";
            /////////////////////////////////////////////////////////////////////////////////////////////////////////
        }

        function rgReverseAllocationCodes_OnRowDataBound(sender, args) {
            args.get_item().get_cell("AllocCode").title = args.get_dataItem()["AllocDesc"];
        }

        function rgRevAllocationCodes_OnRowDataBound(sender, args) {
            args.get_item().get_cell("AllocCode").title = args.get_dataItem()["AllocDesc"];
        }

        function rcbRevAllocCodes_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
        }

        function rcbRevAllocCodes_OnClientItemsRequested(sender, args) {

            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                }
                else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                    sender.get_items().clear();
                    sender.hideDropDown();
                    if (revalertFlag == "YES") {
                        revalertFlag = "NO";
                        alert("Session Expired");
                        return false;
                    }
                }
                else {
                    if (sender.get_items().getItem(0).get_text() == "Error") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (revalertFlag == "YES") {
                            revalertFlag = "NO";
                            alert("Problem in getting Allocation Codes. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }

        function rcbRevAllocCodes_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
        }

        function rcbRevAllocCodes_OnClientSelectedIndexChanged(sender, args) {
            if (args.get_item() != null) {
                if (args.get_item().get_attributes().getAttribute("allocType") != undefined)
                    document.getElementById(sender.get_id().replace("AllocCode_rcbRevAllocCodes", "AllocType_lblRevEditAllocType")).innerHTML = args.get_item().get_attributes().getAttribute("allocType");
            }
        }
        // Bind Allocation code for Reverse claims - End        

        function rntRevAllwdAmt_OnBlur(sender, args) {
            if (sender.get_value().toString() == "")
                sender.set_value(0);

            var revchargeAmt, revDiscount, revInsPaid, revCopay, revDeductibles, revCoIns, revprocOpen;

            var rntRevChargeAmt = $find(sender.get_id().replace("rntRevAllwdAmt", "rntRevChargeAmt"));
            var rntRevDiscount = $find(sender.get_id().replace("rntRevAllwdAmt", "rntRevDiscount"));
            var rntRevInsPaid = $find(sender.get_id().replace("rntRevAllwdAmt", "rntRevInsPaid"));
            var rntRevCopay = $find(sender.get_id().replace("rntRevAllwdAmt", "rntRevCopay"));
            var rntRevDeduction = $find(sender.get_id().replace("rntRevAllwdAmt", "rntRevDeduction"));
            var rntRevCoIns = $find(sender.get_id().replace("rntRevAllwdAmt", "rntRevCoIns"));
            var rgRevAllocationCodes = $find(sender.get_id().replace("rntRevAllwdAmt", "rgRevAllocationCodes"));
            var lblRevProcOpenValue = document.getElementById(sender.get_id().replace("rntRevAllwdAmt", "lblRevProcOpenValue"));
            var lblRevProcOpenValueToCalc = document.getElementById(sender.get_id().replace("rntRevAllwdAmt", "lblRevProcOpenValueToCalc"));
            var rntRevProcOpenValue = $find(sender.get_id().replace("rntRevAllwdAmt", "rntRevProcOpenValue"));
            var revaddAllocAmt = 0;

            rntRevDiscount.set_value(parseFloat(rntRevProcOpenValue.get_value()) - parseFloat(sender.get_value()));

            if (rntRevChargeAmt.get_value() != "")
                revchargeAmt = rntRevChargeAmt.get_value();
            else
                revchargeAmt = 0;

            if (rntRevDiscount.get_value() != "")
                revDiscount = rntRevDiscount.get_value();
            else
                revDiscount = 0;

            if (rntRevInsPaid.get_value() != "")
                revInsPaid = rntRevInsPaid.get_value();
            else
                revInsPaid = 0;

            if (rntRevCopay.get_value() != "")
                revCopay = rntRevCopay.get_value();
            else
                revCopay = 0;

            if (rntRevDeduction.get_value() != "")
                revDeductibles = rntRevDeduction.get_value();
            else
                revDeductibles = 0;

            if (rntRevCoIns.get_value() != "")
                revCoIns = rntRevCoIns.get_value();
            else
                revCoIns = 0;

            if (rgRevAllocationCodes != null) {
                if (rgRevAllocationCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgRevAllocationCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgRevAllocationCodes.get_masterTableView().get_dataItems()[i];
                        var rev_amount_cell = row.get_cell("Amount");
                        var rev_amount_CellValue = rgRevAllocationCodes.get_batchEditingManager().getCellValue(rev_amount_cell);
                        revaddAllocAmt = parseFloat(revaddAllocAmt) + parseFloat(rev_amount_CellValue);
                    }
                }
            }

            // revprocOpen = parseFloat(revchargeAmt) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));
            revprocOpen = parseFloat(rntRevProcOpenValue.get_value()) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));

            lblRevProcOpenValue.innerHTML = parseFloat(revprocOpen).toLocaleString('en-US');
            lblRevProcOpenValueToCalc.innerHTML = parseFloat(revprocOpen);
            // rntRevProcOpenValue.set_value(parseFloat(revprocOpen));

            var dlRevClaimDetails = document.getElementById(sender.get_id().split("dlRevClaimDetails")[0] + "dlRevClaimDetails");
            var lblRevClaimOpenAmtValue = document.getElementById(dlRevClaimDetails.id.replace("dlRevClaimDetails", "lblRevClaimOpenAmtValue"));

            var revClaimOpenAmt = 0;
            for (var i = 0; i < dlRevClaimDetails.rows.length; i++) {
                revClaimOpenAmt = parseFloat(revClaimOpenAmt) + parseFloat($telerik.findElement(dlRevClaimDetails.rows[i], "lblRevProcOpenValueToCalc").innerHTML);
            }

            lblRevClaimOpenAmtValue.innerHTML = parseFloat(revClaimOpenAmt).toLocaleString('en-US');

            if (lblRevClaimOpenAmtValue.innerHTML == 0)
                lblRevClaimOpenAmtValue.style.color = "green";
            else if (lblRevClaimOpenAmtValue.innerHTML > 0)
                lblRevClaimOpenAmtValue.style.color = "black";
            else if (lblRevClaimOpenAmtValue.innerHTML < 0)
                lblRevClaimOpenAmtValue.style.color = "red";


            if (lblRevProcOpenValue.innerHTML == 0)
                lblRevProcOpenValue.style.color = "green";
            else if (lblRevProcOpenValue.innerHTML > 0)
                lblRevProcOpenValue.style.color = "black";
            else if (lblRevProcOpenValue.innerHTML < 0)
                lblRevProcOpenValue.style.color = "red";

        }

        function rntRevDiscount_OnBlur(sender, args) {
            if (sender.get_value().toString() == "")
                sender.set_value(0);

            var revchargeAmt, revDiscount, revInsPaid, revCopay, revDeductibles, revCoIns, revprocOpen;

            var rntRevChargeAmt = $find(sender.get_id().replace("rntRevDiscount", "rntRevChargeAmt"));
            var rntRevAllwdAmt = $find(sender.get_id().replace("rntRevDiscount", "rntRevAllwdAmt"));
            var rntRevDiscount = $find(sender.get_id().replace("rntRevDiscount", "rntRevDiscount"));
            var rntRevInsPaid = $find(sender.get_id().replace("rntRevDiscount", "rntRevInsPaid"));
            var rntRevCopay = $find(sender.get_id().replace("rntRevDiscount", "rntRevCopay"));
            var rntRevDeduction = $find(sender.get_id().replace("rntRevDiscount", "rntRevDeduction"));
            var rntRevCoIns = $find(sender.get_id().replace("rntRevDiscount", "rntRevCoIns"));
            var rgRevAllocationCodes = $find(sender.get_id().replace("rntRevDiscount", "rgRevAllocationCodes"));
            var lblRevProcOpenValue = document.getElementById(sender.get_id().replace("rntRevDiscount", "lblRevProcOpenValue"));
            var lblRevProcOpenValueToCalc = document.getElementById(sender.get_id().replace("rntRevDiscount", "lblRevProcOpenValueToCalc"));
            var rntRevProcOpenValue = $find(sender.get_id().replace("rntRevDiscount", "rntRevProcOpenValue"));
            var revaddAllocAmt = 0;

            rntRevAllwdAmt.set_value(parseFloat(rntRevProcOpenValue.get_value()) - parseFloat(sender.get_value()));

            if (rntRevChargeAmt.get_value() != "")
                revchargeAmt = rntRevChargeAmt.get_value();
            else
                revchargeAmt = 0;

            if (rntRevDiscount.get_value() != "")
                revDiscount = rntRevDiscount.get_value();
            else
                revDiscount = 0;

            if (rntRevInsPaid.get_value() != "")
                revInsPaid = rntRevInsPaid.get_value();
            else
                revInsPaid = 0;

            if (rntRevCopay.get_value() != "")
                revCopay = rntRevCopay.get_value();
            else
                revCopay = 0;

            if (rntRevDeduction.get_value() != "")
                revDeductibles = rntRevDeduction.get_value();
            else
                revDeductibles = 0;

            if (rntRevCoIns.get_value() != "")
                revCoIns = rntRevCoIns.get_value();
            else
                revCoIns = 0;

            if (rgRevAllocationCodes != null) {
                if (rgRevAllocationCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgRevAllocationCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgRevAllocationCodes.get_masterTableView().get_dataItems()[i];
                        var rev_amount_cell = row.get_cell("Amount");
                        var rev_amount_CellValue = rgRevAllocationCodes.get_batchEditingManager().getCellValue(rev_amount_cell);
                        revaddAllocAmt = parseFloat(revaddAllocAmt) + parseFloat(rev_amount_CellValue);
                    }
                }
            }

            // revprocOpen = parseFloat(revchargeAmt) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));
            revprocOpen = parseFloat(rntRevProcOpenValue.get_value()) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));

            lblRevProcOpenValue.innerHTML = parseFloat(revprocOpen).toLocaleString('en-US');
            lblRevProcOpenValueToCalc.innerHTML = parseFloat(revprocOpen);
            //rntRevProcOpenValue.set_value(parseFloat(revprocOpen));

            var dlRevClaimDetails = document.getElementById(sender.get_id().split("dlRevClaimDetails")[0] + "dlRevClaimDetails");
            var lblRevClaimOpenAmtValue = document.getElementById(dlRevClaimDetails.id.replace("dlRevClaimDetails", "lblRevClaimOpenAmtValue"));

            var revClaimOpenAmt = 0;
            for (var i = 0; i < dlRevClaimDetails.rows.length; i++) {
                revClaimOpenAmt = parseFloat(revClaimOpenAmt) + parseFloat($telerik.findElement(dlRevClaimDetails.rows[i], "lblRevProcOpenValueToCalc").innerHTML);
            }

            lblRevClaimOpenAmtValue.innerHTML = parseFloat(revClaimOpenAmt).toLocaleString('en-US');

            if (lblRevClaimOpenAmtValue.innerHTML == 0)
                lblRevClaimOpenAmtValue.style.color = "green";
            else if (lblRevClaimOpenAmtValue.innerHTML > 0)
                lblRevClaimOpenAmtValue.style.color = "black";
            else if (lblRevClaimOpenAmtValue.innerHTML < 0)
                lblRevClaimOpenAmtValue.style.color = "red";

            if (lblRevProcOpenValue.innerHTML == 0)
                lblRevProcOpenValue.style.color = "green";
            else if (lblRevProcOpenValue.innerHTML > 0)
                lblRevProcOpenValue.style.color = "black";
            else if (lblRevProcOpenValue.innerHTML < 0)
                lblRevProcOpenValue.style.color = "red";
        }

        function rntRevInsPaid_OnBlur(sender, args) {
            if (sender.get_value().toString() == "")
                sender.set_value("0");

            var revchargeAmt, revDiscount, revInsPaid, revCopay, revDeductibles, revCoIns, revprocOpen;

            var rntRevChargeAmt = $find(sender.get_id().replace("rntRevInsPaid", "rntRevChargeAmt"));
            var rntRevDiscount = $find(sender.get_id().replace("rntRevInsPaid", "rntRevDiscount"));
            var rntRevInsPaid = $find(sender.get_id().replace("rntRevInsPaid", "rntRevInsPaid"));
            var rntRevCopay = $find(sender.get_id().replace("rntRevInsPaid", "rntRevCopay"));
            var rntRevDeduction = $find(sender.get_id().replace("rntRevInsPaid", "rntRevDeduction"));
            var rntRevCoIns = $find(sender.get_id().replace("rntRevInsPaid", "rntRevCoIns"));
            var rgRevAllocationCodes = $find(sender.get_id().replace("rntRevInsPaid", "rgRevAllocationCodes"));
            var lblRevProcOpenValue = document.getElementById(sender.get_id().replace("rntRevInsPaid", "lblRevProcOpenValue"));
            var lblRevProcOpenValueToCalc = document.getElementById(sender.get_id().replace("rntRevInsPaid", "lblRevProcOpenValueToCalc"));
            var rntRevProcOpenValue = $find(sender.get_id().replace("rntRevInsPaid", "rntRevProcOpenValue"));
            var revaddAllocAmt = 0;

            if (rntRevChargeAmt.get_value() != "")
                revchargeAmt = rntRevChargeAmt.get_value();
            else
                revchargeAmt = 0;

            if (rntRevDiscount.get_value() != "")
                revDiscount = rntRevDiscount.get_value();
            else
                revDiscount = 0;

            if (rntRevInsPaid.get_value() != "")
                revInsPaid = rntRevInsPaid.get_value();
            else
                revInsPaid = 0;

            if (rntRevCopay.get_value() != "")
                revCopay = rntRevCopay.get_value();
            else
                revCopay = 0;

            if (rntRevDeduction.get_value() != "")
                revDeductibles = rntRevDeduction.get_value();
            else
                revDeductibles = 0;

            if (rntRevCoIns.get_value() != "")
                revCoIns = rntRevCoIns.get_value();
            else
                revCoIns = 0;

            if (rgRevAllocationCodes != null) {
                if (rgRevAllocationCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgRevAllocationCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgRevAllocationCodes.get_masterTableView().get_dataItems()[i];
                        var rev_amount_cell = row.get_cell("Amount");
                        var rev_amount_CellValue = rgRevAllocationCodes.get_batchEditingManager().getCellValue(rev_amount_cell);
                        revaddAllocAmt = parseFloat(revaddAllocAmt) + parseFloat(rev_amount_CellValue);
                    }
                }
            }

            // revprocOpen = parseFloat(revchargeAmt) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));
            revprocOpen = parseFloat(rntRevProcOpenValue.get_value()) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));

            lblRevProcOpenValue.innerHTML = parseFloat(revprocOpen).toLocaleString('en-US');
            lblRevProcOpenValueToCalc.innerHTML = parseFloat(revprocOpen);
            //rntRevProcOpenValue.set_value(parseFloat(revprocOpen));


            var dlRevClaimDetails = document.getElementById(sender.get_id().split("dlRevClaimDetails")[0] + "dlRevClaimDetails");
            var lblRevClaimOpenAmtValue = document.getElementById(dlRevClaimDetails.id.replace("dlRevClaimDetails", "lblRevClaimOpenAmtValue"));

            var revClaimOpenAmt = 0;
            for (var i = 0; i < dlRevClaimDetails.rows.length; i++) {
                revClaimOpenAmt = parseFloat(revClaimOpenAmt) + parseFloat($telerik.findElement(dlRevClaimDetails.rows[i], "lblRevProcOpenValueToCalc").innerHTML); ;
            }

            lblRevClaimOpenAmtValue.innerHTML = parseFloat(revClaimOpenAmt).toLocaleString('en-US');

            if (lblRevClaimOpenAmtValue.innerHTML == 0)
                lblRevClaimOpenAmtValue.style.color = "green";
            else if (lblRevClaimOpenAmtValue.innerHTML > 0)
                lblRevClaimOpenAmtValue.style.color = "black";
            else if (lblRevClaimOpenAmtValue.innerHTML < 0)
                lblRevClaimOpenAmtValue.style.color = "red";


            if (lblRevProcOpenValue.innerHTML == 0)
                lblRevProcOpenValue.style.color = "green";
            else if (lblRevProcOpenValue.innerHTML > 0)
                lblRevProcOpenValue.style.color = "black";
            else if (lblRevProcOpenValue.innerHTML < 0)
                lblRevProcOpenValue.style.color = "red";
        }

        function rntRevCopay_OnBlur(sender, args) {
            if (sender.get_value().toString() == "")
                sender.set_value(0);

            var revchargeAmt, revDiscount, revInsPaid, revCopay, revDeductibles, revCoIns, revprocOpen;

            var rntRevChargeAmt = $find(sender.get_id().replace("rntRevCopay", "rntRevChargeAmt"));
            var rntRevDiscount = $find(sender.get_id().replace("rntRevCopay", "rntRevDiscount"));
            var rntRevInsPaid = $find(sender.get_id().replace("rntRevCopay", "rntRevInsPaid"));
            var rntRevCopay = $find(sender.get_id().replace("rntRevCopay", "rntRevCopay"));
            var rntRevDeduction = $find(sender.get_id().replace("rntRevCopay", "rntRevDeduction"));
            var rntRevCoIns = $find(sender.get_id().replace("rntRevCopay", "rntRevCoIns"));
            var rgRevAllocationCodes = $find(sender.get_id().replace("rntRevCopay", "rgRevAllocationCodes"));
            var lblRevProcOpenValue = document.getElementById(sender.get_id().replace("rntRevCopay", "lblRevProcOpenValue"));
            var lblRevProcOpenValueToCalc = document.getElementById(sender.get_id().replace("rntRevCopay", "lblRevProcOpenValueToCalc"));
            var rntRevProcOpenValue = $find(sender.get_id().replace("rntRevCopay", "rntRevProcOpenValue"));
            var revaddAllocAmt = 0;

            if (rntRevChargeAmt.get_value() != "")
                revchargeAmt = rntRevChargeAmt.get_value();
            else
                revchargeAmt = 0;

            if (rntRevDiscount.get_value() != "")
                revDiscount = rntRevDiscount.get_value();
            else
                revDiscount = 0;

            if (rntRevInsPaid.get_value() != "")
                revInsPaid = rntRevInsPaid.get_value();
            else
                revInsPaid = 0;

            if (rntRevCopay.get_value() != "")
                revCopay = rntRevCopay.get_value();
            else
                revCopay = 0;

            if (rntRevDeduction.get_value() != "")
                revDeductibles = rntRevDeduction.get_value();
            else
                revDeductibles = 0;

            if (rntRevCoIns.get_value() != "")
                revCoIns = rntRevCoIns.get_value();
            else
                revCoIns = 0;

            if (rgRevAllocationCodes != null) {
                if (rgRevAllocationCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgRevAllocationCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgRevAllocationCodes.get_masterTableView().get_dataItems()[i];
                        var rev_amount_cell = row.get_cell("Amount");
                        var rev_amount_CellValue = rgRevAllocationCodes.get_batchEditingManager().getCellValue(rev_amount_cell);
                        revaddAllocAmt = parseFloat(revaddAllocAmt) + parseFloat(rev_amount_CellValue);
                    }
                }
            }

            //revprocOpen = parseFloat(revchargeAmt) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));
            revprocOpen = parseFloat(rntRevProcOpenValue.get_value()) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));

            lblRevProcOpenValue.innerHTML = parseFloat(revprocOpen).toLocaleString('en-US');
            lblRevProcOpenValueToCalc.innerHTML = parseFloat(revprocOpen);
            //rntRevProcOpenValue.set_value(parseFloat(revprocOpen));


            var dlRevClaimDetails = document.getElementById(sender.get_id().split("dlRevClaimDetails")[0] + "dlRevClaimDetails");
            var lblRevClaimOpenAmtValue = document.getElementById(dlRevClaimDetails.id.replace("dlRevClaimDetails", "lblRevClaimOpenAmtValue"));

            var revClaimOpenAmt = 0;
            for (var i = 0; i < dlRevClaimDetails.rows.length; i++) {
                revClaimOpenAmt = parseFloat(revClaimOpenAmt) + parseFloat($telerik.findElement(dlRevClaimDetails.rows[i], "lblRevProcOpenValueToCalc").innerHTML); ;
            }

            lblRevClaimOpenAmtValue.innerHTML = parseFloat(revClaimOpenAmt).toLocaleString('en-US');

            if (lblRevClaimOpenAmtValue.innerHTML == 0)
                lblRevClaimOpenAmtValue.style.color = "green";
            else if (lblRevClaimOpenAmtValue.innerHTML > 0)
                lblRevClaimOpenAmtValue.style.color = "black";
            else if (lblRevClaimOpenAmtValue.innerHTML < 0)
                lblRevClaimOpenAmtValue.style.color = "red";


            if (lblRevProcOpenValue.innerHTML == 0)
                lblRevProcOpenValue.style.color = "green";
            else if (lblRevProcOpenValue.innerHTML > 0)
                lblRevProcOpenValue.style.color = "black";
            else if (lblRevProcOpenValue.innerHTML < 0)
                lblRevProcOpenValue.style.color = "red";
        }

        function rntRevDeduction_OnBlur(sender, args) {
            if (sender.get_value().toString() == "")
                sender.set_value(0);

            var revchargeAmt, revDiscount, revInsPaid, revCopay, revDeductibles, revCoIns, revprocOpen;

            var rntRevChargeAmt = $find(sender.get_id().replace("rntRevDeduction", "rntRevChargeAmt"));
            var rntRevDiscount = $find(sender.get_id().replace("rntRevDeduction", "rntRevDiscount"));
            var rntRevInsPaid = $find(sender.get_id().replace("rntRevDeduction", "rntRevInsPaid"));
            var rntRevCopay = $find(sender.get_id().replace("rntRevDeduction", "rntRevCopay"));
            var rntRevDeduction = $find(sender.get_id().replace("rntRevDeduction", "rntRevDeduction"));
            var rntRevCoIns = $find(sender.get_id().replace("rntRevDeduction", "rntRevCoIns"));
            var rgRevAllocationCodes = $find(sender.get_id().replace("rntRevDeduction", "rgRevAllocationCodes"));
            var lblRevProcOpenValue = document.getElementById(sender.get_id().replace("rntRevDeduction", "lblRevProcOpenValue"));
            var lblRevProcOpenValueToCalc = document.getElementById(sender.get_id().replace("rntRevDeduction", "lblRevProcOpenValueToCalc"));
            var rntRevProcOpenValue = $find(sender.get_id().replace("rntRevDeduction", "rntRevProcOpenValue"));
            var revaddAllocAmt = 0;

            if (rntRevChargeAmt.get_value() != "")
                revchargeAmt = rntRevChargeAmt.get_value();
            else
                revchargeAmt = 0;

            if (rntRevDiscount.get_value() != "")
                revDiscount = rntRevDiscount.get_value();
            else
                revDiscount = 0;

            if (rntRevInsPaid.get_value() != "")
                revInsPaid = rntRevInsPaid.get_value();
            else
                revInsPaid = 0;

            if (rntRevCopay.get_value() != "")
                revCopay = rntRevCopay.get_value();
            else
                revCopay = 0;

            if (rntRevDeduction.get_value() != "")
                revDeductibles = rntRevDeduction.get_value();
            else
                revDeductibles = 0;

            if (rntRevCoIns.get_value() != "")
                revCoIns = rntRevCoIns.get_value();
            else
                revCoIns = 0;

            if (rgRevAllocationCodes != null) {
                if (rgRevAllocationCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgRevAllocationCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgRevAllocationCodes.get_masterTableView().get_dataItems()[i];
                        var rev_amount_cell = row.get_cell("Amount");
                        var rev_amount_CellValue = rgRevAllocationCodes.get_batchEditingManager().getCellValue(rev_amount_cell);
                        revaddAllocAmt = parseFloat(revaddAllocAmt) + parseFloat(rev_amount_CellValue);
                    }
                }
            }

            //revprocOpen = parseFloat(revchargeAmt) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));
            revprocOpen = parseFloat(rntRevProcOpenValue.get_value()) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));

            lblRevProcOpenValue.innerHTML = parseFloat(revprocOpen).toLocaleString('en-US');
            lblRevProcOpenValueToCalc.innerHTML = parseFloat(revprocOpen);
            //rntRevProcOpenValue.set_value(parseFloat(revprocOpen));


            var dlRevClaimDetails = document.getElementById(sender.get_id().split("dlRevClaimDetails")[0] + "dlRevClaimDetails");
            var lblRevClaimOpenAmtValue = document.getElementById(dlRevClaimDetails.id.replace("dlRevClaimDetails", "lblRevClaimOpenAmtValue"));

            var revClaimOpenAmt = 0;
            for (var i = 0; i < dlRevClaimDetails.rows.length; i++) {
                revClaimOpenAmt = parseFloat(revClaimOpenAmt) + parseFloat($telerik.findElement(dlRevClaimDetails.rows[i], "lblRevProcOpenValueToCalc").innerHTML); ;
            }

            lblRevClaimOpenAmtValue.innerHTML = parseFloat(revClaimOpenAmt).toLocaleString('en-US');

            if (lblRevClaimOpenAmtValue.innerHTML == 0)
                lblRevClaimOpenAmtValue.style.color = "green";
            else if (lblRevClaimOpenAmtValue.innerHTML > 0)
                lblRevClaimOpenAmtValue.style.color = "black";
            else if (lblRevClaimOpenAmtValue.innerHTML < 0)
                lblRevClaimOpenAmtValue.style.color = "red";


            if (lblRevProcOpenValue.innerHTML == 0)
                lblRevProcOpenValue.style.color = "green";
            else if (lblRevProcOpenValue.innerHTML > 0)
                lblRevProcOpenValue.style.color = "black";
            else if (lblRevProcOpenValue.innerHTML < 0)
                lblRevProcOpenValue.style.color = "red";

        }

        function rntRevCoIns_OnBlur(sender, args) {
            if (sender.get_value().toString() == "")
                sender.set_value(0);

            var revchargeAmt, revDiscount, revInsPaid, revCopay, revDeductibles, revCoIns, revprocOpen;

            var rntRevChargeAmt = $find(sender.get_id().replace("rntRevCoIns", "rntRevChargeAmt"));
            var rntRevDiscount = $find(sender.get_id().replace("rntRevCoIns", "rntRevDiscount"));
            var rntRevInsPaid = $find(sender.get_id().replace("rntRevCoIns", "rntRevInsPaid"));
            var rntRevCopay = $find(sender.get_id().replace("rntRevCoIns", "rntRevCopay"));
            var rntRevDeduction = $find(sender.get_id().replace("rntRevCoIns", "rntRevDeduction"));
            var rntRevCoIns = $find(sender.get_id().replace("rntRevCoIns", "rntRevCoIns"));
            var rgRevAllocationCodes = $find(sender.get_id().replace("rntRevCoIns", "rgRevAllocationCodes"));
            var lblRevProcOpenValue = document.getElementById(sender.get_id().replace("rntRevCoIns", "lblRevProcOpenValue"));
            var lblRevProcOpenValueToCalc = document.getElementById(sender.get_id().replace("rntRevCoIns", "lblRevProcOpenValueToCalc"));
            var rntRevProcOpenValue = $find(sender.get_id().replace("rntRevCoIns", "rntRevProcOpenValue"));
            var revaddAllocAmt = 0;

            if (rntRevChargeAmt.get_value() != "")
                revchargeAmt = rntRevChargeAmt.get_value();
            else
                revchargeAmt = 0;

            if (rntRevDiscount.get_value() != "")
                revDiscount = rntRevDiscount.get_value();
            else
                revDiscount = 0;

            if (rntRevInsPaid.get_value() != "")
                revInsPaid = rntRevInsPaid.get_value();
            else
                revInsPaid = 0;

            if (rntRevCopay.get_value() != "")
                revCopay = rntRevCopay.get_value();
            else
                revCopay = 0;

            if (rntRevDeduction.get_value() != "")
                revDeductibles = rntRevDeduction.get_value();
            else
                revDeductibles = 0;

            if (rntRevCoIns.get_value() != "")
                revCoIns = rntRevCoIns.get_value();
            else
                revCoIns = 0;

            if (rgRevAllocationCodes != null) {
                if (rgRevAllocationCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgRevAllocationCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgRevAllocationCodes.get_masterTableView().get_dataItems()[i];
                        var rev_amount_cell = row.get_cell("Amount");
                        var rev_amount_CellValue = rgRevAllocationCodes.get_batchEditingManager().getCellValue(rev_amount_cell);
                        revaddAllocAmt = parseFloat(revaddAllocAmt) + parseFloat(rev_amount_CellValue);
                    }
                }
            }

            //revprocOpen = parseFloat(revchargeAmt) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));
            revprocOpen = parseFloat(rntRevProcOpenValue.get_value()) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));

            lblRevProcOpenValue.innerHTML = parseFloat(revprocOpen).toLocaleString('en-US');
            lblRevProcOpenValueToCalc.innerHTML = parseFloat(revprocOpen);
            //rntRevProcOpenValue.set_value(parseFloat(revprocOpen));


            var dlRevClaimDetails = document.getElementById(sender.get_id().split("dlRevClaimDetails")[0] + "dlRevClaimDetails");
            var lblRevClaimOpenAmtValue = document.getElementById(dlRevClaimDetails.id.replace("dlRevClaimDetails", "lblRevClaimOpenAmtValue"));

            var revClaimOpenAmt = 0;
            for (var i = 0; i < dlRevClaimDetails.rows.length; i++) {
                revClaimOpenAmt = parseFloat(revClaimOpenAmt) + parseFloat($telerik.findElement(dlRevClaimDetails.rows[i], "lblRevProcOpenValueToCalc").innerHTML); ;
            }

            lblRevClaimOpenAmtValue.innerHTML = parseFloat(revClaimOpenAmt).toLocaleString('en-US');

            if (lblRevClaimOpenAmtValue.innerHTML == 0)
                lblRevClaimOpenAmtValue.style.color = "green";
            else if (lblRevClaimOpenAmtValue.innerHTML > 0)
                lblRevClaimOpenAmtValue.style.color = "black";
            else if (lblRevClaimOpenAmtValue.innerHTML < 0)
                lblRevClaimOpenAmtValue.style.color = "red";


            if (lblRevProcOpenValue.innerHTML == 0)
                lblRevProcOpenValue.style.color = "green";
            else if (lblRevProcOpenValue.innerHTML > 0)
                lblRevProcOpenValue.style.color = "black";
            else if (lblRevProcOpenValue.innerHTML < 0)
                lblRevProcOpenValue.style.color = "red";
        }

        function rntRevAmount_OnBlur(sender, args) {
            if (sender.get_value().toString() == "")
                sender.set_value(0);

            var revchargeAmt, revDiscount, revInsPaid, revCopay, revDeductibles, revCoIns, revprocOpen;

            var rntRevChargeAmt = $find(sender.get_parent().get_id().split("rgRevAllocationCodes")[0] + "rntRevChargeAmt");
            var rntRevDiscount = $find(sender.get_parent().get_id().split("rgRevAllocationCodes")[0] + "rntRevDiscount");
            var rntRevInsPaid = $find(sender.get_parent().get_id().split("rgRevAllocationCodes")[0] + "rntRevInsPaid");
            var rntRevCopay = $find(sender.get_parent().get_id().split("rgRevAllocationCodes")[0] + "rntRevCopay");
            var rntRevDeduction = $find(sender.get_parent().get_id().split("rgRevAllocationCodes")[0] + "rntRevDeduction");
            var rntRevCoIns = $find(sender.get_parent().get_id().split("rgRevAllocationCodes")[0] + "rntRevCoIns");
            var rgRevAllocCodes = $find(sender.get_parent().get_parent().get_parent().get_id());
            var lblRevProcOpenValue = document.getElementById(sender.get_parent().get_id().split("rgRevAllocationCodes")[0] + "lblRevProcOpenValue");
            var lblRevProcOpenValueToCalc = document.getElementById(sender.get_parent().get_id().split("rgRevAllocationCodes")[0] + "lblRevProcOpenValueToCalc");
            var rntRevProcOpenValue = $find(sender.get_parent().get_id().split("rgRevAllocationCodes")[0] + "rntRevProcOpenValue");
            var revaddAllocAmt = 0;

            if (rntRevChargeAmt.get_value() != "")
                revchargeAmt = rntRevChargeAmt.get_value();
            else
                revchargeAmt = 0;

            if (rntRevDiscount.get_value() != "")
                revDiscount = rntRevDiscount.get_value();
            else
                revDiscount = 0;

            if (rntRevInsPaid.get_value() != "")
                revInsPaid = rntRevInsPaid.get_value();
            else
                revInsPaid = 0;

            if (rntRevCopay.get_value() != "")
                revCopay = rntRevCopay.get_value();
            else
                revCopay = 0;

            if (rntRevDeduction.get_value() != "")
                revDeductibles = rntRevDeduction.get_value();
            else
                revDeductibles = 0;

            if (rntRevCoIns.get_value() != "")
                revCoIns = rntRevCoIns.get_value();
            else
                revCoIns = 0;

            if (rgRevAllocCodes != null) {
                if (rgRevAllocCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgRevAllocCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgRevAllocCodes.get_masterTableView().get_dataItems()[i];
                        var rev_amount_cell = row.get_cell("Amount");
                        var rev_amount_CellValue = rgRevAllocCodes.get_batchEditingManager().getCellValue(rev_amount_cell);

                        if (i == 0) {
                            if (sender.get_value() == "")
                                revaddAllocAmt = parseFloat(revaddAllocAmt) + 0;
                            else
                                revaddAllocAmt = parseFloat(revaddAllocAmt) + parseFloat(sender.get_value());
                        }
                        else {
                            if (rev_amount_CellValue == "")
                                revaddAllocAmt = parseFloat(revaddAllocAmt) + 0;
                            else
                                revaddAllocAmt = parseFloat(revaddAllocAmt) + parseFloat(rev_amount_CellValue);
                        }
                    }
                }
            }

            //revprocOpen = parseFloat(revchargeAmt) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));
            revprocOpen = parseFloat(rntRevProcOpenValue.get_value()) - (parseFloat(revDiscount) + parseFloat(revInsPaid) + parseFloat(revCopay) + parseFloat(revDeductibles) + parseFloat(revCoIns) + parseFloat(revaddAllocAmt));

            lblRevProcOpenValue.innerHTML = parseFloat(revprocOpen).toLocaleString('en-US');
            lblRevProcOpenValueToCalc.innerHTML = parseFloat(revprocOpen);
            //rntRevProcOpenValue.set_value(parseFloat(revprocOpen));


            var dlRevClaimDetails = document.getElementById(sender.get_id().split("dlRevClaimDetails")[0] + "dlRevClaimDetails");
            var lblRevClaimOpenAmtValue = document.getElementById(dlRevClaimDetails.id.replace("dlRevClaimDetails", "lblRevClaimOpenAmtValue"));

            var revClaimOpenAmt = 0;
            for (var i = 0; i < dlRevClaimDetails.rows.length; i++) {
                revClaimOpenAmt = parseFloat(revClaimOpenAmt) + parseFloat($telerik.findElement(dlRevClaimDetails.rows[i], "lblRevProcOpenValueToCalc").innerHTML); ;
            }

            lblRevClaimOpenAmtValue.innerHTML = parseFloat(revClaimOpenAmt).toLocaleString('en-US');

            if (lblRevClaimOpenAmtValue.innerHTML == 0)
                lblRevClaimOpenAmtValue.style.color = "green";
            else if (lblRevClaimOpenAmtValue.innerHTML > 0)
                lblRevClaimOpenAmtValue.style.color = "black";
            else if (lblRevClaimOpenAmtValue.innerHTML < 0)
                lblRevClaimOpenAmtValue.style.color = "red";


            if (lblRevProcOpenValue.innerHTML == 0)
                lblRevProcOpenValue.style.color = "green";
            else if (lblRevProcOpenValue.innerHTML > 0)
                lblRevProcOpenValue.style.color = "black";
            else if (lblRevProcOpenValue.innerHTML < 0)
                lblRevProcOpenValue.style.color = "red";
        }


        function rbRevPost_OnClientClicked(sender, args) {
            if ($find(sender.get_id().replace("rbRevPost", "rtbNotes")).get_value() == "") {
                alert("Please enter Notes");
            }
            else {
                var dlRevClaimDetails = document.getElementById(sender.get_id().replace("rbRevPost", "dlRevClaimDetails"));

                var revallocXML = "<allocations>"
                var revallocCode, revalloctype, revallocAmt;
                var memo = $find(sender.get_id().replace("rbRevPost", "rtbNotes")).get_value();

                if (rgRevExcessAmount != null) {
                    if (rgRevExcessAmount.get_masterTableView().get_dataItems().length != 0) {
                        revallocXML = revallocXML + "<excess_pymts>"
                        for (var i = 0; i < rgRevExcessAmount.get_masterTableView().get_dataItems().length; i++) {
                            var row = rgRevExcessAmount.get_masterTableView().get_dataItems()[i];
                            var RevAmdClmExcPymtID_Cell = row.get_cell("AmdClmExcPymtID");
                            var RevAmdClmExcPymtID_CellValue = rgRevExcessAmount.get_batchEditingManager().getCellValue(RevAmdClmExcPymtID_Cell);
                            if (RevAmdClmExcPymtID_CellValue == "") {
                                var RevExcAmount_Cell = row.get_cell("ExcessAmount");
                                var RevExcAmount_CellValue = rgRevExcessAmount.get_batchEditingManager().getCellValue(RevExcAmount_Cell);
                                var RevExcMemo_Cell = row.get_cell("ExcMemo");
                                var RevExcMemo_CellValue = rgRevExcessAmount.get_batchEditingManager().getCellValue(RevExcMemo_Cell);

                                if (RevExcAmount_CellValue != 0 && RevExcAmount_CellValue != "") {
                                    revallocXML = revallocXML + "<excess_pymt>"
                                    revallocXML = revallocXML + "<amd_clm_hdr_id>" + document.getElementById("<%= hfRevClmHdrID.ClientID %>").value + "</amd_clm_hdr_id>"
                                    revallocXML = revallocXML + "<excess_amt>" + RevExcAmount_CellValue + "</excess_amt>"
                                    if (RevExcMemo_CellValue != "")
                                        revallocXML = revallocXML + "<memo>" + RevExcMemo_CellValue + "</memo>"
                                    revallocXML = revallocXML + "</excess_pymt>"
                                }
                            }
                        }
                        revallocXML = revallocXML + "</excess_pymts>"
                    }
                }

                if (dlRevClaimDetails.rows.length != 0) {
                    for (var i = 0; i < dlRevClaimDetails.rows.length; i++) {
                        var hfRevProcOpenValue = $telerik.findElement(dlRevClaimDetails.rows[i], "hfRevProcOpenValue");
                        if (hfRevProcOpenValue.value != "0") {
                            var rgRevAllocationCodes = $telerik.findControl(dlRevClaimDetails.rows[i], "rgRevAllocationCodes");
                            var revClaimDetID = $telerik.findElement(dlRevClaimDetails.rows[i], "hfRevClaimDetID").value;
                            var revallowedAmt = $telerik.findControl(dlRevClaimDetails.rows[i], "rntRevAllwdAmt").get_value();
                            var revprovDiscount = $telerik.findControl(dlRevClaimDetails.rows[i], "rntRevDiscount").get_value();
                            var revInsPaid = $telerik.findControl(dlRevClaimDetails.rows[i], "rntRevInsPaid").get_value();
                            var revCopay = $telerik.findControl(dlRevClaimDetails.rows[i], "rntRevCopay").get_value();
                            var revDeductibles = $telerik.findControl(dlRevClaimDetails.rows[i], "rntRevDeduction").get_value();
                            var revCoIns = $telerik.findControl(dlRevClaimDetails.rows[i], "rntRevCoIns").get_value();

                            if (revallowedAmt.toString() != "") {
                                revallocXML = revallocXML + "<allocation>"
                                revallocXML = revallocXML + "<amd_clm_det_id>" + revClaimDetID + "</amd_clm_det_id>"
                                revallocXML = revallocXML + "<allocation_type>ALLOWED</allocation_type>"
                                revallocXML = revallocXML + "<allocation_code>ALLOW</allocation_code>"
                                revallocXML = revallocXML + "<amount>" + revallowedAmt + "</amount>"
                                revallocXML = revallocXML + "<memo>" + memo + "</memo>"
                                revallocXML = revallocXML + "</allocation>"
                            }

                            if (revprovDiscount.toString() != "") {
                                revallocXML = revallocXML + "<allocation>"
                                revallocXML = revallocXML + "<amd_clm_det_id>" + revClaimDetID + "</amd_clm_det_id>"
                                revallocXML = revallocXML + "<allocation_type>WRITEOFF</allocation_type>"
                                revallocXML = revallocXML + "<allocation_code>45</allocation_code>"
                                revallocXML = revallocXML + "<amount>" + revprovDiscount + "</amount>"
                                revallocXML = revallocXML + "<memo>" + memo + "</memo>"
                                revallocXML = revallocXML + "</allocation>"
                            }

                            if (revInsPaid.toString() != "") {
                                revallocXML = revallocXML + "<allocation>"
                                revallocXML = revallocXML + "<amd_clm_det_id>" + revClaimDetID + "</amd_clm_det_id>"
                                revallocXML = revallocXML + "<allocation_type>PAYMENT</allocation_type>"
                                revallocXML = revallocXML + "<allocation_code>PI</allocation_code>"
                                revallocXML = revallocXML + "<amount>" + revInsPaid + "</amount>"
                                revallocXML = revallocXML + "<memo>" + memo + "</memo>"
                                revallocXML = revallocXML + "</allocation>"
                            }

                            if (revCopay.toString() != "") {
                                revallocXML = revallocXML + "<allocation>"
                                revallocXML = revallocXML + "<amd_clm_det_id>" + revClaimDetID + "</amd_clm_det_id>"
                                revallocXML = revallocXML + "<allocation_type>WRITEOFF</allocation_type>"
                                revallocXML = revallocXML + "<allocation_code>3</allocation_code>"
                                revallocXML = revallocXML + "<amount>" + revCopay + "</amount>"
                                revallocXML = revallocXML + "<memo>" + memo + "</memo>"
                                revallocXML = revallocXML + "</allocation>"
                            }

                            if (revDeductibles.toString() != "") {
                                revallocXML = revallocXML + "<allocation>"
                                revallocXML = revallocXML + "<amd_clm_det_id>" + revClaimDetID + "</amd_clm_det_id>"
                                revallocXML = revallocXML + "<allocation_type>WRITEOFF</allocation_type>"
                                revallocXML = revallocXML + "<allocation_code>1</allocation_code>"
                                revallocXML = revallocXML + "<amount>" + revDeductibles + "</amount>"
                                revallocXML = revallocXML + "<memo>" + memo + "</memo>"
                                revallocXML = revallocXML + "</allocation>"
                            }

                            if (revCoIns.toString() != "") {
                                revallocXML = revallocXML + "<allocation>"
                                revallocXML = revallocXML + "<amd_clm_det_id>" + revClaimDetID + "</amd_clm_det_id>"
                                revallocXML = revallocXML + "<allocation_type>WRITEOFF</allocation_type>"
                                revallocXML = revallocXML + "<allocation_code>2</allocation_code>"
                                revallocXML = revallocXML + "<amount>" + revCoIns + "</amount>"
                                revallocXML = revallocXML + "<memo>" + memo + "</memo>"
                                revallocXML = revallocXML + "</allocation>"
                            }


                            if (rgRevAllocationCodes != null) {
                                if (rgRevAllocationCodes.get_batchEditingManager() != undefined) {
                                    if (rgRevAllocationCodes.get_masterTableView().get_dataItems().length != 0) {
                                        if (rgRevAllocationCodes.get_batchEditingManager().hasChanges(rgRevAllocationCodes.get_masterTableView())) {
                                            var revextractChanges = rgRevAllocationCodes.get_batchEditingManager()._extractChangesString(rgRevAllocationCodes.get_masterTableView());
                                            var revRows = revextractChanges.split(";.;");

                                            for (var revrow = 0; revrow < revRows.length - 1; revrow++) {
                                                var revColumns = revRows[revrow].split(",.,");
                                                for (var revcol = 0; revcol < revColumns.length; revcol++) {
                                                    if (revColumns[revcol] == "AllocCode") {
                                                        revallocCode = revColumns[revcol + 1];
                                                    }
                                                    if (revColumns[revcol] == "AllocType") {
                                                        revalloctype = revColumns[revcol + 1];
                                                    }
                                                    if (revColumns[revcol] == "Amount") {
                                                        revallocAmt = revColumns[revcol + 1];
                                                    }
                                                }

                                                revallocXML = revallocXML + "<allocation>"
                                                revallocXML = revallocXML + "<amd_clm_det_id>" + revClaimDetID + "</amd_clm_det_id>"
                                                revallocXML = revallocXML + "<allocation_type>" + revalloctype + "</allocation_type>"
                                                revallocXML = revallocXML + "<allocation_code>" + revallocCode + "</allocation_code>"
                                                revallocXML = revallocXML + "<amount>" + revallocAmt + "</amount>"
                                                revallocXML = revallocXML + "<memo>" + memo + "</memo>"
                                                revallocXML = revallocXML + "</allocation>"
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    revallocXML = revallocXML + "</allocations>";
                    $find("<%= ralpReverseClaims.ClientID %>").show("<%= tblReverseClaims.ClientID %>");
                    wsPMSystem.ManageAllocCodesInRevClm(document.getElementById("<%= hfRevReceiptID.ClientID %>").value, revallocXML, document.getElementById("<%= hfRevClmHdrID.ClientID %>").value, revManageAllocCodesSuccess, revManageAllocCodesFailure);
                    return false;
                }
            }
        }

        function revManageAllocCodesSuccess(result) {
            if (result != "SUCCESS") {
                alert(result);
            }
            $find("<%= ralpReverseClaims.ClientID %>").hide("<%= tblReverseClaims.ClientID %>");
            document.getElementById("<%= btnRebindReverseClaims.ClientID %>").click();
        }

        function revManageAllocCodesFailure(result) {
            alert(result.get_message());
            $find("<%= ralpReverseClaims.ClientID %>").hide("<%= tblReverseClaims.ClientID %>");
        }

        function rbRevCancel_OnClientClicked(sender, args) {
            document.getElementById("<%= btnRebindRevClaims.ClientID %>").click();
        }

        function rgReverseClaims_OnGridCreated(sender, args) {
            var reversebrowserWinWidth;
            var reversebrowserWinHeight;

            if (typeof (window.innerWidth) == 'number') {
                //Non-IE                  
                reversebrowserWinWidth = window.innerWidth;
                reversebrowserWinHeight = window.innerHeight;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'                   
                reversebrowserWinWidth = document.documentElement.clientWidth;
                reversebrowserWinHeight = document.documentElement.clientHeight;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                reversebrowserWinWidth = document.body.clientWidth;
                reversebrowserWinHeight = document.body.clientHeight;
            }

            document.getElementById("<%=hfBrowserWinWidth.ClientID %>").value = reversebrowserWinWidth;

            if (document.getElementById("<%= hfRevFiltering.ClientID %>").value == "No")
                var rgReverseClaimsGridHt = (reversebrowserWinHeight * 0.7) - 70;
            else
                var rgReverseClaimsGridHt = (reversebrowserWinHeight * 0.6) - 70;

            if (sender != null)
                rgReverseClaimsScrollArea = sender.GridDataDiv;

            if (sender != null)
                rgReverseClaimsdataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (rgReverseClaimsScrollArea != null) {

                if (rgReverseClaimsGridHt > rgReverseClaimsdataHeight) {
                    rgReverseClaimsScrollArea.style.height = rgReverseClaimsdataHeight + 5 + "px";

                    if (sender != null) {
                        rgReverseClaimsHeaderDiv = $find(sender.get_id()).GridHeaderDiv;
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    } else {
                        rgReverseClaimsHeaderDiv.style.marginRight = "0px";
                    }
                }
                else {
                    rgReverseClaimsScrollArea.style.height = rgReverseClaimsGridHt + "px";

                    if (sender != null) {
                        rgReverseClaimsHeaderDiv = $find(sender.get_id()).GridHeaderDiv;
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    } else {
                        rgReverseClaimsHeaderDiv.style.marginRight = "0px";
                    }
                }
            }
        }

        function RevExpandColumn_OnClientClick(sender, revItemIndex, revClaimNo) {
            if ($find("<%= rgReverseClaims.ClientID %>").get_masterTableView().get_dataItems()[revItemIndex].get_expanded() == false) {
                wsPMSystem.CheckCarrier(revClaimNo, document.getElementById("<%= hfRevValPMInsCarID.ClientID %>").value, document.getElementById("<%= hfRevValInsCarID.ClientID %>").value
            , function RevCheckCarrierSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    if (result.split("|")[1] != "") {
                        if (!confirm("The claim's (Claim # " + result.split("|")[1] + ") insurance carrier does not match with the receipt's ( Check # " + document.getElementById("<%= hfRevCheckNo.ClientID %>").value + " - " + document.getElementById("<%= hfRevRcptCarName.ClientID %>").value + ") insurance carrier. \n Are you sure you want to continue?"))
                            return false;
                        else {
                            document.getElementById("<%= hfRevExpCollap.ClientID %>").value = "Expand";
                            var masterTable = $find("<%= rgReverseClaims.ClientID %>").get_masterTableView();
                            document.getElementById("<%= hfRevExpClaimIndex.ClientID %>").value = revItemIndex;
                            masterTable.fireCommand("ExpandCollapseCommandName", revItemIndex);
                        }
                    } else {
                        document.getElementById("<%= hfRevExpCollap.ClientID %>").value = "Expand";
                        var masterTable = $find("<%= rgReverseClaims.ClientID %>").get_masterTableView();
                        document.getElementById("<%= hfRevExpClaimIndex.ClientID %>").value = revItemIndex;
                        masterTable.fireCommand("ExpandCollapseCommandName", revItemIndex);
                    }
                }
                else {
                    alert(result.split("|")[1]);
                }
            }
            , function RevCheckCarrierFailure(result) {
                alert(result.get_message());
            })
            }
            else {
                document.getElementById("<%= hfRevExpCollap.ClientID %>").value = "Collapse";
                var masterTable = $find("<%= rgReverseClaims.ClientID %>").get_masterTableView();
                document.getElementById("<%= hfRevExpClaimIndex.ClientID %>").value = revItemIndex;
                masterTable.fireCommand("ExpandCollapseCommandName", revItemIndex);
            }
        }

        //Excess Amount Readonly - Begin

        function lnkReverseExcessAmount_OnClientClick(sender) {           
            if (sender.innerHTML == "Penalty/Interest") {
                sender.innerHTML = "Hide Penalty/Interest";
                rgReverseExcessAmount = $find(sender.id.replace("lnkReverseExcessAmount", "rgReverseExcessAmount"));
                $find(rgReverseExcessAmount.get_id()).get_element().style.display = "";

                BindReverseExcessAmountGrid();
                rgReverseExcessAmount_OnGridCreated($find(rgReverseExcessAmount.get_id()), '');
            } else {            
                    sender.innerHTML = "Penalty/Interest";
                    rgReverseExcessAmount = $find(sender.id.replace("lnkReverseExcessAmount", "rgReverseExcessAmount"));
                    EmptyReverseExcessAmountGrid();
                    $find(rgReverseExcessAmount.get_id()).get_element().style.display = "none";
                    rgReverseClaims_OnGridCreated($find("<%= rgReverseClaims.ClientID %>"), '');                
            }

            return false;
        }

        function BindReverseExcessAmountGrid() {
            $find("<%= ralpReverseClaims.ClientID %>").show(rgReverseExcessAmount.get_id());
            var reverseamdclmHdrID = $find("<%= rgReverseClaims.ClientID %>").get_masterTableView().get_dataItems()[document.getElementById("<%= hfRevExpClaimIndex.ClientID %>").value].getDataKeyValue("claimNo");
            wsPMSystem.GetExcAmtList(document.getElementById("<%= hfRevReceiptID.ClientID %>").value, reverseamdclmHdrID, GetReverseExcAmtListSuccess, GetReverseExcAmtListFailure);
        }

        function GetReverseExcAmtListSuccess(ReverseExcAmtList) {
            var masterTableView = rgReverseExcessAmount.get_masterTableView();
            if (ReverseExcAmtList.length > 0) {
                if (ReverseExcAmtList[0].ErrMsg == "SUCCESS") {
                    masterTableView.set_dataSource(ReverseExcAmtList);
                    masterTableView.dataBind();
                }
                else {
                    alert(ReverseExcAmtList[0].ErrMsg);
                }
            }
            else {
                EmptyReverseExcessAmountGrid();
            }
            rgReverseExcessAmount_OnGridCreated($find(rgReverseExcessAmount.get_id()), '');
            $find("<%= ralpReverseClaims.ClientID %>").hide(rgReverseExcessAmount.get_id());
            return false;
        }

        function GetReverseExcAmtListFailure(result) {
            alert(result.get_message());
        }

        function EmptyReverseExcessAmountGrid() {
            if ($find(rgReverseExcessAmount.get_id()).get_masterTableView() != null) {
                $find(rgReverseExcessAmount.get_id()).get_masterTableView().set_dataSource(new Array());
                $find(rgReverseExcessAmount.get_id()).get_masterTableView().dataBind();
            }
        }
        function rgReverseExcessAmount_OnGridCreated(sender, args) {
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

            var ReverseExcessAmtGridHt = browserWinHeight * 0.1;
            var ReverseExcessAmtcrollArea = sender.GridDataDiv;

            if ($find(sender.get_id()).get_masterTableView() != null)
                var ReverseExcessdataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (ReverseExcessAmtcrollArea != null) {
                if (ReverseExcessAmtGridHt > ReverseExcessdataHeight) {
                    ReverseExcessAmtcrollArea.style.height = ReverseExcessdataHeight + 20 + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    ReverseExcessAmtcrollArea.style.height = ReverseExcessAmtGridHt + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%"; ;
                }
                rgReverseClaims_OnGridCreated($find("<%= rgReverseClaims.ClientID %>"), '');
            }
        }
        //Excess Amount Readonly - End

        // Excess Amount - Begin
        //Bind Excess or Interest Amount Grid - Begin

        function lnkRevExcessAmount_OnClientClick(sender) {          
            if (sender.innerHTML == "Penalty/Interest") {
                sender.innerHTML = "Hide Penalty/Interest";
                rgRevExcessAmount = $find(sender.id.replace("lnkRevExcessAmount", "rgRevExcessAmount"));
                $find(rgRevExcessAmount.get_id()).get_element().style.display = "";

                BindRevExcessAmountGrid();
                rgRevExcessAmount_OnGridCreated($find(rgRevExcessAmount.get_id()), '');
            } else {

                if (rgRevExcessAmount.get_batchEditingManager().hasChanges(rgRevExcessAmount.get_masterTableView())) {
                    alert("There are unsaved changes. Please save or cancel the changes.");
                } else {
                    sender.innerHTML = "Penalty/Interest";
                    rgRevExcessAmount = $find(sender.id.replace("lnkRevExcessAmount", "rgRevExcessAmount"));
                    EmptyRevExcessAmountGrid();
                    $find(rgRevExcessAmount.get_id()).get_element().style.display = "none";

                }
            }

            return false;
        }

        function BindRevExcessAmountGrid() {
            $find("<%= ralpReverseClaims.ClientID %>").show(rgRevExcessAmount.get_id());
            var RevamdclmHdrID = $find("<%= rgReverseClaims.ClientID %>").get_masterTableView().get_dataItems()[document.getElementById("<%= hfRevExpClaimIndex.ClientID %>").value].getDataKeyValue("claimNo");
            wsPMSystem.GetExcAmtList(document.getElementById("<%= hfRevReceiptID.ClientID %>").value, RevamdclmHdrID, GetRevExcAmtListSuccess, GetRevExcAmtListFailure);
        }

        function GetRevExcAmtListSuccess(RevExcAmtList) {
            var masterTableView = rgRevExcessAmount.get_masterTableView();
            if (RevExcAmtList.length > 0) {
                if (RevExcAmtList[0].ErrMsg == "SUCCESS") {
                    masterTableView.set_dataSource(RevExcAmtList);
                    masterTableView.dataBind();
                }
                else {
                    alert(RevExcAmtList[0].ErrMsg);
                }
            }
            else {
                EmptyRevExcessAmountGrid();
            }
            rgRevExcessAmount_OnGridCreated($find(rgRevExcessAmount.get_id()), '');
            $find("<%= ralpReverseClaims.ClientID %>").hide(rgRevExcessAmount.get_id());
            return false;
        }

        function GetRevExcAmtListFailure(result) {
            alert(result.get_message());
        }

        function EmptyRevExcessAmountGrid() {
            if ($find(rgRevExcessAmount.get_id()).get_masterTableView() != null) {
                $find(rgRevExcessAmount.get_id()).get_masterTableView().set_dataSource(new Array());
                $find(rgRevExcessAmount.get_id()).get_masterTableView().dataBind();
            }
        }

        function rgRevExcessAmount_OnRowDataBound(sender, args) {
            $find(sender.get_id()).get_masterTableView().getCellByColumnUniqueName(args.get_item(), "DeleteRevExcessAmt").style.visibility = "hidden";
        }

        function rgRevExcessAmount_OnGridCreated(sender, args) {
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

            var RevExcessAmtGridHt = browserWinHeight * 0.1;
            var RevExcessAmtcrollArea = sender.GridDataDiv;

            if ($find(sender.get_id()).get_masterTableView() != null)
                var RevExcessdataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (RevExcessAmtcrollArea != null) {
                if (RevExcessAmtGridHt > RevExcessdataHeight) {
                    RevExcessAmtcrollArea.style.height = RevExcessdataHeight + 20 + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    RevExcessAmtcrollArea.style.height = RevExcessAmtGridHt + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%"; ;
                }
            }
        }

        function rgRevExcessAmount_OnBatchEditOpening(sender, args) {
            if (RevExcAmtGridMode == "Edit") {
                args.set_cancel(true);
            }
            if (args.get_columnUniqueName() == "postedDate" || args.get_columnUniqueName() == "DocNum" || args.get_columnUniqueName() == "ReceiptDate") {
                args.set_cancel(true);
            }
        }

        function rgRevExcessAmount_OnBatchEditOpened(sender, args) {
            if (args.get_columnUniqueName() == "ExcessAmount") {
                rntRevExcessAmount = $telerik.findElement(args.get_cell(), "rntRevExcessAmount");
                if ($find(rntRevExcessAmount.id).get_value() == "")
                    $find(rntRevExcessAmount.id).set_value(0);


                if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                    for (var i = 0; i < $find(sender.get_id()).get_masterTableView().get_dataItems().length; i++) {
                        var ExcAmtrow = $find(sender.get_id()).get_masterTableView().get_dataItems()[i];
                        if (ExcAmtrow.get_itemIndexHierarchical().indexOf("-") != -1)
                            $find(sender.get_id()).get_masterTableView().getCellByColumnUniqueName(ExcAmtrow, "DeleteRevExcessAmt").style.visibility = "hidden";
                        else
                            break;
                    }
                }
            }
            if (args.get_columnUniqueName() == "ExcMemo") {
                rgRevExcessAmount_OnGridCreated($find(rgRevExcessAmount.get_id()), '');
            }
        }

        function rgRevExcessAmount_OnBatchEditClosed(sender, args) {
            if (args.get_columnUniqueName() == "ExcessAmount") {
                rgRevExcessAmount_OnGridCreated($find(rgRevExcessAmount.get_id()), '');

                if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                    for (var i = 0; i < $find(sender.get_id()).get_masterTableView().get_dataItems().length; i++) {
                        var ExcAmtrow = $find(sender.get_id()).get_masterTableView().get_dataItems()[i];
                        if (ExcAmtrow.get_itemIndexHierarchical().indexOf("-") != -1)
                            $find(sender.get_id()).get_masterTableView().getCellByColumnUniqueName(ExcAmtrow, "DeleteRevExcessAmt").style.visibility = "";
                        else
                            break;
                    }
                }
            }
        }

        function rgRevExcessAmount_OnRowClick(sender, args) {
            if (args.get_itemIndexHierarchical() > -1)
                RevExcAmtGridMode = "Edit";
            else
                RevExcAmtGridMode = "Insert";
        }

        function rgRevExcessAmount_OnRowDeleted(sender, args) {
            rgRevExcessAmount_OnGridCreated($find(sender.get_id()), '');
        }

        function RevExcessAmt_Click(sender) {
            rgRevExcessAmount = $find(sender.id.split("rgRevExcessAmount")[0] + "rgRevExcessAmount");
            RevExcAmtGridMode = "Insert";
            rgRevExcessAmount.get_batchEditingManager().addNewRecord(rgRevExcessAmount.get_masterTableView());
            return false;
        }

        function RevCancelExcessAmt_OnClientClick(sender) {
            if (rgRevExcessAmount.get_masterTableView() != null) {
                if (rgRevExcessAmount != null) {
                    if (rgRevExcessAmount.get_masterTableView().get_dataItems().length != 0) {
                        for (var i = 0; i < rgRevExcessAmount.get_masterTableView().get_dataItems().length; i++) {
                            var row = rgRevExcessAmount.get_masterTableView().get_dataItems()[i];
                            var RevAmdClmExcPymtID_Cell = row.get_cell("AmdClmExcPymtID");
                            var RevAmdClmExcPymtID_CellValue = rgRevExcessAmount.get_batchEditingManager().getCellValue(RevAmdClmExcPymtID_Cell);
                            if (RevAmdClmExcPymtID_CellValue == "") {
                                rgRevExcessAmount.get_masterTableView().deleteItem(row.get_element());
                            }
                        }
                    }
                }
            }

            BindRevExcessAmountGrid();
            $find("<%= ralpReverseClaims.ClientID %>").hide(rgRevExcessAmount.get_id());
            return false;
        }

        //Bind Excess or Interest Amount Grid - End
        // Excess Amount - End

    </script>
</telerik:RadScriptBlock>
<table id="tblReverseClaims" runat="server" width="100%">
    <tr>
        <td align="center">
            <table>
                <tr>
                    <td style="width: 50px; white-space: nowrap;">
                        <asp:Label ID="lblRevClaims" runat="server" Text="Claim/Patient's Acc #: "></asp:Label>
                    </td>
                    <td style="width: 165px;">
                        <telerik:RadTextBox ID="rtbRevClaims" runat="server" Width="160px" ClientEvents-OnKeyPress="rtbRevClaims_OnKeyPress">
                        </telerik:RadTextBox>
                    </td>
                    <td style="width: 90px;">
                        <asp:Label ID="lblRevStuName" runat="server" Text="Student Name: "></asp:Label>
                    </td>
                    <td>
                        <asp:ImageButton ID="imgRevFindStu" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            Width="18px" Height="18px" OnClientClick="return imgRevFindStu_OnClientClick(this,event);" />
                    </td>
                    <td style="width: 260px;">
                        <telerik:RadComboBox ID="rcbRevStudent" runat="server" AppendDataBoundItems="true"
                            EmptyMessage="Select Student" ShowToggleImage="false" DataTextField="name" DataValueField="ptyStuID"
                            Width="250px" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbRevStudent_OnClientItemsRequesting"
                            OnClientItemsRequested="rcbRevStudent_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbRevStudent_OnClientSelectedIndexChanged"
                            OnClientBlur="rcbRevStudent_OnClientBlur" OnClientFocus="rcbRevStudent_OnClientFocus">
                            <WebServiceSettings Path="../wsBackStage.asmx" Method="GetStudents">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                    <td>
                        <telerik:RadButton ID="rbRevFindClaims" runat="server" Text="Find Claims" OnClientClicking="rbRevFindClaims_OnClientClicking"
                            AutoPostBack="true">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgReverseClaims" runat="server" CellSpacing="0" GridLines="None"
                AllowFilteringByColumn="false" AllowSorting="True" Width="100%">
                <ClientSettings>
                    <ClientEvents OnGridCreated="rgReverseClaims_OnGridCreated" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                </ClientSettings>
                <GroupingSettings CaseSensitive="false" />
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" ExpandCollapseColumn-Display="false"
                    HeaderStyle-HorizontalAlign="Center" DataKeyNames="claimNo,studName,show_reverse_button,carrierName,clmOpenAmt,payerCtrlNum"
                    Width="100%" ClientDataKeyNames="claimNo">
                    <CommandItemSettings ShowAddNewRecordButton="false" />
                    <CommandItemTemplate>
                        <table id="tblCmItmTmplte" runat="server" width="100%">
                            <tr>
                                <td align="right" width="95%" style="white-space: nowrap;">
                                    <asp:LinkButton ID="lnkRevClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" width="80%" style="white-space: nowrap;">
                                    <asp:LinkButton ID="lnkRevFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                </td>
                                <td align="right" width="95%" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgRevRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <NoRecordsTemplate>
                        <center>
                            No records to display
                        </center>
                    </NoRecordsTemplate>
                    <Columns>
                        <telerik:GridExpandColumn UniqueName="RevExpandColumn" HeaderStyle-Width="2%" ItemStyle-Width="2%"
                            ItemStyle-VerticalAlign="Top">
                        </telerik:GridExpandColumn>
                        <telerik:GridBoundColumn HeaderText="Claim #" DataField="claimNo" UniqueName="claimNo"
                            SortExpression="claimNo" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                            HeaderStyle-Wrap="false" ItemStyle-Wrap="false" HeaderStyle-Width="10%" ItemStyle-Width="10%"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Date of Service" DataField="dos" SortExpression="dos"
                            UniqueName="dos" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}"
                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" HeaderStyle-Wrap="true"
                            ItemStyle-Wrap="false" HeaderStyle-Width="10%" ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Center"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Amount Charged" DataField="amtCharged" SortExpression="amtCharged"
                            DataFormatString="{0:n}" UniqueName="amtCharged" HeaderStyle-Font-Bold="true"
                            ItemStyle-VerticalAlign="Top" HeaderStyle-Wrap="true" ItemStyle-Wrap="false"
                            HeaderStyle-Width="10%" ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Amount Billed" DataField="amtBilled" SortExpression="amtBilled"
                            DataFormatString="{0:n}" UniqueName="amtBilled" HeaderStyle-Font-Bold="true"
                            ItemStyle-VerticalAlign="Top" HeaderStyle-Wrap="true" ItemStyle-Wrap="false"
                            HeaderStyle-Width="10%" ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Posted Amount" DataField="clmPostedAmt" SortExpression="clmPostedAmt"
                            DataFormatString="{0:n}" UniqueName="clmPostedAmt" HeaderStyle-Font-Bold="true"
                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="10%"
                            ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right" FilterControlWidth="70%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Provider Name" DataField="provName" SortExpression="provName"
                            UniqueName="provName" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                            HeaderStyle-Wrap="true" ItemStyle-Wrap="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" HeaderStyle-Width="17%" ItemStyle-Width="17%">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Student Name" DataField="studName" SortExpression="studName"
                            UniqueName="studName" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                            HeaderStyle-Wrap="true" ItemStyle-Wrap="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" HeaderStyle-Width="17%" ItemStyle-Width="17%">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Claim Submitted To" DataField="carrierName"
                            SortExpression="carrierName" UniqueName="carrierName" HeaderStyle-Font-Bold="true"
                            ItemStyle-VerticalAlign="Top" HeaderStyle-Wrap="true" ItemStyle-Wrap="true" FilterControlWidth="80%"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderStyle-Width="16%"
                            ItemStyle-Width="16%">
                        </telerik:GridBoundColumn>
                        <telerik:GridTemplateColumn HeaderText="Reverse Claim" AllowFiltering="false" HeaderStyle-Wrap="true"
                            UniqueName="reverseClaim" ItemStyle-Wrap="false" HeaderStyle-Font-Bold="true"
                            ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="8%"
                            ItemStyle-Width="8%">
                            <ItemTemplate>
                                <asp:ImageButton ID="imgRevReverseClaim" runat="server" ImageUrl="~/Picture/ReverseClaim.png"
                                    Width="20px" ToolTip="Reverse Claim" />
                            </ItemTemplate>
                        </telerik:GridTemplateColumn>
                    </Columns>
                    <NestedViewSettings DataSourceID="sdsReverseClaimDetails">
                        <ParentTableRelation>
                            <telerik:GridRelationFields DetailKeyField="claimNo" MasterKeyField="claimNo" />
                        </ParentTableRelation>
                    </NestedViewSettings>
                    <NestedViewTemplate>
                        <div id="divReverseClaimDtl" runat="server" onload="divReverseClaimDtl_Load" style="overflow-x: auto;">
                            <table runat="server" width="auto" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <table>
                                                    <tr>
                                                        <td>
                                                            <asp:Label ID="lblReverseClaimOpenAmt" runat="server" Text="Claim Open Amount: "></asp:Label>
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblReverseClaimOpenAmtValue" runat="server" SkinID="custom"></asp:Label>
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblReversePayerCtrlNum" runat="server" Text="Payer Control #:">
                                                            </asp:Label>
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblReversePayerCtrlNumValue" runat="server" Text="" SkinID="custom">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </legend>
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top" align="right">
                                                        <asp:LinkButton ID="lnkReverseExcessAmount" runat="server" Text="Penalty/Interest"
                                                            Font-Bold="true" ForeColor="#0000ff" OnClientClick="return lnkReverseExcessAmount_OnClientClick(this)"
                                                            Style="vertical-align: top;"></asp:LinkButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" align="right">
                                                        <telerik:RadGrid ID="rgReverseExcessAmount" runat="server" Width="850px" AllowSorting="false"
                                                            CellSpacing="0" GridLines="None" AllowFilteringByColumn="false" Style="display: none;">
                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                <ClientEvents OnGridCreated="rgReverseExcessAmount_OnGridCreated" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None" ClientDataKeyNames="AmdClmExcPymtID">
                                                                <BatchEditingSettings EditType="Row" />
                                                                <CommandItemSettings AddNewRecordText="Add Penalty/Interest" ShowSaveChangesButton="false"
                                                                    ShowRefreshButton="false" ShowCancelChangesButton="false" />
                                                                <Columns>
                                                                    <telerik:GridTemplateColumn HeaderText="Excess Amount" UniqueName="ExcessAmount"
                                                                        DataField="ExcessAmount">
                                                                        <ClientItemTemplate>      
                                                                                                    <div Style="text-align: right;" >
                                                                                                                #= ExcessAmount #        
                                                                                                                </div>                                                                                                                                                                                            
                                                                        </ClientItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="false" />
                                                                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="120px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn HeaderText="Doc #" UniqueName="DocNum" DataField="DocNum">
                                                                        <ClientItemTemplate>      
                                                                                                    <div Style="text-align: left;" >
                                                                                                                #= DocNum #        
                                                                                                                </div>                                                                                                                                                                                            
                                                                        </ClientItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" Wrap="false" />
                                                                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="80px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn HeaderText="Receipt Date" UniqueName="ReceiptDate" DataField="ReceiptDate">
                                                                        <ClientItemTemplate>      
                                                                                                    <div Style="text-align:center;" >
                                                                                                                #= ReceiptDate #        
                                                                                                                </div>                                                                                                                                                                                            
                                                                        </ClientItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="false" />
                                                                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="100px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn HeaderText="Memo" UniqueName="ExcMemo" DataField="ExcMemo">
                                                                        <ClientItemTemplate>      
                                                                                                    <div Style="text-align:left;" >
                                                                                                                #= ExcMemo #        
                                                                                                                </div>                                                                                                                                                                                            
                                                                        </ClientItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="250px" Wrap="false" />
                                                                        <ItemStyle VerticalAlign="Top" Width="250px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn HeaderText="Posted Date" UniqueName="PostedDate" DataField="PostedDate">
                                                                        <ClientItemTemplate>      
                                                                                                    <div Style="text-align:center;" >
                                                                                                                #= PostedDate #        
                                                                                                                </div>                                                                                                                                                                                            
                                                                        </ClientItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" Wrap="false" />
                                                                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="130px" />
                                                                    </telerik:GridTemplateColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                            </table>
                                            <asp:DataList ID="dlReverseClaimDetails" runat="server" DataKeyField="amdClmDetID"
                                                OnItemDataBound="dlReverseClaimDetails_ItemDataBound">
                                                <ItemTemplate>
                                                    <fieldset>
                                                        <legend>
                                                            <table>
                                                                <tr>
                                                                    <td>
                                                                        <asp:Label ID="lblReverseLegProc" runat="server" Text="Procedure Code: "></asp:Label>
                                                                    </td>
                                                                    <td>
                                                                        <asp:Label ID="lblReverseLegProcCode" runat="server" Text='<%# Eval("procCode") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="padding-left: 10px;">
                                                                        <asp:ImageButton ID="imgRevReverseClaimDet" runat="server" ImageUrl="~/Picture/ReverseClaim.png"
                                                                            Width="20px" ToolTip="Reverse Claim Detail" OnClientClick="return imgRevReverseClaimDet_OnClientClick(this)" />
                                                                        <asp:Button ID="btnRevReverseClaimDtls" runat="server" OnClick="btnRevReverseClaimDtls_Click"
                                                                            Style="display: none;" />
                                                                        <asp:HiddenField ID="hfPostingStatus" runat="server" Value='<%# Eval("posting_status") %>' />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </legend>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 110px; white-space: nowrap;">
                                                                    <asp:Label ID="lblReverseDOS" runat="server" Text="Date of Service: "></asp:Label>
                                                                </td>
                                                                <td style="width: 120px; white-space: nowrap;">
                                                                    <asp:Label ID="lblReverseDOSValue" runat="server" Text='<%# Bind("dos") %>' SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td style="width: 110px; white-space: nowrap;">
                                                                    <asp:Label ID="lblReverseProcCode" runat="server" Text="Procedure Code: "></asp:Label>
                                                                </td>
                                                                <td style="width: 120px; white-space: nowrap;">
                                                                    <asp:Label ID="lblReverseProcCodeValue" runat="server" Text='<%# Bind("procCode") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td style="width: 110px; white-space: nowrap;">
                                                                    <asp:Label ID="lblReverseChargeAmt" runat="server" Text="Charged Amount: "></asp:Label>
                                                                </td>
                                                                <td style="width: 120px; white-space: nowrap;">
                                                                    <telerik:RadNumericTextBox ID="rntReverseChargeAmt" runat="server" ReadOnly="true"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKeyInRev" onkeydown="PreventBackSpaceInRev(this, event);"
                                                                        Width="100px" text='<%# Bind("amtCharged") %>' Style="text-align: right;">
                                                                    </telerik:RadNumericTextBox>
                                                                </td>
                                                                <td style="width: 110px; white-space: nowrap;">
                                                                    <asp:Label ID="lblReverseAllwdAmt" runat="server" Text="Allowed Amount: "></asp:Label>
                                                                </td>
                                                                <td style="width: 120px; white-space: nowrap;">
                                                                    <telerik:RadNumericTextBox ID="rntReverseAllwdAmt" runat="server" Width="100px" ReadOnly="true"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKeyInRev" onkeydown="PreventBackSpaceInRev(this, event);"
                                                                        text='<%# Bind("ALLOWED") %>' Style="text-align: right;">
                                                                    </telerik:RadNumericTextBox>
                                                                </td>
                                                                <td style="width: 110px; white-space: nowrap;">
                                                                    <asp:Label ID="lblReverseDiscount" runat="server" Text="Prov Adj Discount: "></asp:Label>
                                                                </td>
                                                                <td style="width: 120px; white-space: nowrap;">
                                                                    <telerik:RadNumericTextBox ID="rntReverseDiscount" runat="server" Width="100px" ReadOnly="true"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKeyInRev" onkeydown="PreventBackSpaceInRev(this, event);"
                                                                        text='<%# Bind("DISCOUNT") %>' Style="text-align: right;">
                                                                    </telerik:RadNumericTextBox>
                                                                    &nbsp;<asp:LinkButton ID="lnkReverseJournal" runat="server" Text="Journal" Style="vertical-align: bottom;"
                                                                        ForeColor="#0000ff" OnClientClick="return lnkReverseJournal_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td colspan="10" align="right">
                                                                    <telerik:RadGrid ID="rgReverseJournal" runat="server" Width="895px" AllowSorting="false"
                                                                        CellSpacing="0" GridLines="None" AllowFilteringByColumn="false" Style="display: none;">
                                                                        <ClientSettings EnablePostBackOnRowClick="false">
                                                                            <ClientEvents OnGridCreated="rgReverseJournal_OnGridCreated" />
                                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                        </ClientSettings>
                                                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None">
                                                                            <Columns>
                                                                                <telerik:GridBoundColumn DataField="AllocCode" HeaderText="Code" UniqueName="AllocCode"
                                                                                    SortExpression="AllocCode">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" Wrap="False" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="AllocType" HeaderText="Type" UniqueName="AllocType"
                                                                                    SortExpression="AllocType">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" Wrap="False" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridTemplateColumn HeaderText="Amount" UniqueName="Amount" DataField="Amount">
                                                                                    <ClientItemTemplate>      
                                                                                                    <div Style="text-align: right;" >
                                                                                                                #= Amount #        
                                                                                                                </div>                                                                                                                                                                                            
                                                                                    </ClientItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" Wrap="false" />
                                                                                    <ItemStyle VerticalAlign="Top" Wrap="false" Width="70px" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridBoundColumn DataField="DocNum" HeaderText="Doc #" UniqueName="DocNum"
                                                                                    SortExpression="DocNum">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" Wrap="False" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="AllocDate" HeaderText="Date" UniqueName="AllocDate"
                                                                                    DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}" SortExpression="AllocDate">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="False" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="TxnType" HeaderText="Transaction Type" UniqueName="TxnType"
                                                                                    SortExpression="TxnType">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="65px" Wrap="true" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="65px" Wrap="False" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="Memo" HeaderText="Memo" UniqueName="Memo" SortExpression="Memo">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="160px" Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" Wrap="true" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="LastUpdatedBy" HeaderText="User" UniqueName="LastUpdatedBy"
                                                                                    SortExpression="LastUpdatedBy">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="False" />
                                                                                </telerik:GridBoundColumn>
                                                                            </Columns>
                                                                        </MasterTableView>
                                                                    </telerik:RadGrid>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:Label ID="lblReverseInsPaid" runat="server" Text="Insurance Paid: "></asp:Label>
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <telerik:RadNumericTextBox ID="rntReverseInsPaid" runat="server" Width="100px" ReadOnly="true"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKeyInRev" onkeydown="PreventBackSpaceInRev(this, event);"
                                                                        text='<%# Bind("INS_PAID") %>' Style="text-align: right;">
                                                                    </telerik:RadNumericTextBox>
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:Label ID="lblReverseCopay" runat="server" Text="Copay: "></asp:Label>
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <telerik:RadNumericTextBox ID="rntReverseCopay" runat="server" Width="100px" ReadOnly="true"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKeyInRev" onkeydown="PreventBackSpaceInRev(this, event);"
                                                                        text='<%# Bind("CO_PAY") %>' Style="text-align: right;">
                                                                    </telerik:RadNumericTextBox>
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:Label ID="lblReverseDeduction" runat="server" Text="Deductibles: "></asp:Label>
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <telerik:RadNumericTextBox ID="rntReverseDeduction" runat="server" Width="100px"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKeyInRev" onkeydown="PreventBackSpaceInRev(this, event);"
                                                                        ReadOnly="true" text='<%# Bind("DEDUCTIBLE") %>' Style="text-align: right;">
                                                                    </telerik:RadNumericTextBox>
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:Label ID="lblReverseCoIns" runat="server" Text="Co-Insurance: "></asp:Label>
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <telerik:RadNumericTextBox ID="rntReverseCoIns" runat="server" Width="100px" ReadOnly="true"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKeyInRev" onkeydown="PreventBackSpaceInRev(this, event);"
                                                                        text='<%# Bind("CO_INS") %>' Style="text-align: right;">
                                                                    </telerik:RadNumericTextBox>
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:Label ID="lblReverseProcOpen" runat="server" Text="Open: "></asp:Label>
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:Label ID="lblReverseProcOpenValue" runat="server" Text='<%# Eval("clmDetOpenAmt","{0:n}") %>'></asp:Label>
                                                                    &nbsp;<asp:LinkButton ID="lnkReverseAddAllocationCodes" runat="server" Text="Allocation Codes"
                                                                        Style="vertical-align: bottom;" ForeColor="#0000ff" OnClientClick="return lnkReverseAddAllocationCodes_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td colspan="10" align="right">
                                                                    <telerik:RadGrid ID="rgReverseAllocationCodes" runat="server" Width="730px" AllowSorting="false"
                                                                        CellSpacing="0" GridLines="None" AllowFilteringByColumn="false" Style="display: none;">
                                                                        <ClientSettings EnablePostBackOnRowClick="false">
                                                                            <ClientEvents OnGridCreated="rgReverseAllocationCodes_OnGridCreated" OnRowDataBound="rgReverseAllocationCodes_OnRowDataBound" />
                                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                        </ClientSettings>
                                                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None" EditMode="InPlace"
                                                                            ClientDataKeyNames="AmdRecClmDetID">
                                                                            <Columns>
                                                                                <telerik:GridBoundColumn DataField="AllocCode" HeaderText="Code" UniqueName="AllocCode"
                                                                                    SortExpression="AllocCode">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="False" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="AllocType" HeaderText="Type" UniqueName="AllocType"
                                                                                    SortExpression="AllocType">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="False" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridTemplateColumn HeaderText="Amount" UniqueName="Amount" DataField="Amount">
                                                                                    <ClientItemTemplate>      
                                                                                                    <div Style="text-align: right;" >
                                                                                                                #= Amount #        
                                                                                                                </div>                                                                                                                                                                                            
                                                                                    </ClientItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" Wrap="false" />
                                                                                    <ItemStyle VerticalAlign="Top" Wrap="false" Width="80px" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridBoundColumn DataField="DocNum" HeaderText="Doc #" UniqueName="DocNum"
                                                                                    SortExpression="DocNum">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" Wrap="False" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="Memo" HeaderText="Memo" UniqueName="Memo" SortExpression="Memo">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="220px" Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" Wrap="False" />
                                                                                </telerik:GridBoundColumn>
                                                                            </Columns>
                                                                        </MasterTableView>
                                                                    </telerik:RadGrid>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td colspan="10">
                                                                    <asp:HiddenField ID="hfReverseClaimDetID" runat="server" Value='<%# Eval("amdClmDetID") %>' />
                                                                    <asp:HiddenField ID="hfReverseBillMethod" runat="server" Value='<%# Eval("billMethod") %>' />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </fieldset>
                                                </ItemTemplate>
                                            </asp:DataList>
                                        </fieldset>
                                    </td>
                                </tr>
                            </table>
                        </div>
                        <asp:SqlDataSource ID="sdsReverseClaimDetails" runat="server" ProviderName="System.Data.OracleClient">
                        </asp:SqlDataSource>
                    </NestedViewTemplate>
                    <FilterItemStyle HorizontalAlign="Left" VerticalAlign="Top" BorderWidth="100px" />
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
    <tr>
        <td align="center">
            <asp:HiddenField ID="hfRevRecpGrpID" runat="server" />
            <asp:HiddenField ID="hfRevStuID" runat="server" />
            <asp:HiddenField ID="hfRevReceiptID" runat="server" />
            <asp:HiddenField ID="hfRevClmHdrID" runat="server" />
            <asp:HiddenField ID="hfRevStudentName" runat="server" />
            <asp:HiddenField ID="hfRevExpClaimIndex" runat="server" />
            <asp:HiddenField ID="hfRevFiltering" runat="server" />
            <asp:HiddenField ID="hfRevValInsCarID" runat="server" />
            <asp:HiddenField ID="hfRevValPMInsCarID" runat="server" />
            <asp:HiddenField ID="hfBrowserWinWidth" runat="server" />
            <asp:HiddenField ID="hfRevRcptCarName" runat="server" />
            <asp:HiddenField ID="hfRevExpCollap" runat="server" />
            <asp:HiddenField ID="hfRevCheckNo" runat="server" />
            <asp:HiddenField ID="hfOpenRevStudentWindowFlag" runat="server" Value="Y" />
            <asp:HiddenField ID="hfClaimExpanded" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <asp:Button ID="btnRebindReverseClaims" runat="server" Style="display: none;" />
            <asp:Button ID="btnRebindRevClaims" runat="server" Style="display: none;" />
            <asp:Button ID="btnRevReverseClaim" runat="server" Style="display: none;" />
        </td>
    </tr>
</table>
<telerik:RadWindow runat="server" ID="rwRevStudents" Title="Select Student" VisibleStatusbar="false"
    Width="640px" Height="220px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
    KeepInScreenBounds="true" OnClientClose="CloseRevStudentWindow">
    <ContentTemplate>
        <table id="tblRevStudents" runat="server">
            <tr>
                <td colspan="4" style="padding-bottom: 5px;">
                    <table width="100%" style="border-right: #cbdff2 1px solid; border-top: #cbdff2 1px solid;
                        border-left: #cbdff2 1px solid; border-bottom: #cbdff2 1px solid;">
                        <tr>
                            <td colspan="3" align="center" style="font-weight: bold; font-size: 14px; color: White;
                                font-family: 'segoe ui' ,Verdana, Arial, Helvetica, sans-serif; background-color: #17375D;">
                                <asp:Label ID="lblQuickSearch" runat="server" Text="Quick Search"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td align="right" style="padding-left: 32px;">
                                <asp:Label ID="lblQuickStudent" runat="server" Text="Student : ">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbRevSearchStudents" runat="server" AppendDataBoundItems="true"
                                    EmptyMessage="Select" DataTextField="name" DataValueField="ptyStuID" Width="270px"
                                    EnableLoadOnDemand="true" OnClientItemsRequesting="rcbRevSearchStudents_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbRevSearchStudents_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbRevSearchStudents_OnClientSelectedIndexChanged">
                                    <WebServiceSettings Path="../wsBackStage.asmx" Method="GetStudents">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <asp:CheckBox ID="chkRevShowAll" runat="server" Text="Show All?" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center" style="font-weight: bold; font-size: 14px; color: White;
                    font-family: 'segoe ui' ,Verdana, Arial, Helvetica, sans-serif; background-color: #17375D;">
                    <asp:Label ID="lblSearchStudent" runat="server" Text="Search Student"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblLastName" runat="server" Text="Last Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbRevLastName" runat="server" Width="125px" TabIndex="1">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblFirstName" runat="server" Text="First Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbRevFirstName" runat="server" Width="125px" TabIndex="2">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblStuID" runat="server" Text="Student ID : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbRevStudID" runat="server" Width="125px" TabIndex="3">
                    </telerik:RadTextBox>
                </td>
                <td>
                </td>
                <td>
                </td>
            </tr>
            <tr>
                <td align="center" colspan="4">
                    <asp:LinkButton ID="lnkRevFind" runat="server" Width="50px" Text="Find" OnClientClick="return lnkRevFind_ClientClick(this);"
                        Style="width: 73px !important; height: 21px !important; text-align: center !important;
                        line-height: 21px !important; background-repeat: no-repeat !important; background-image: url('../Picture/Button.png') !important;
                        color: #000000 !important; text-decoration: none !important; cursor: pointer !important;"></asp:LinkButton>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgRevStudents" runat="server" AllowSorting="true" AllowPaging="true"
                        Width="600px" Font-Size="8pt" EnableViewState="false" PageSize="100">
                        <ClientSettings ClientEvents-OnCommand="rgRevStudents_OnCommand" Selecting-AllowRowSelect="true"
                            ClientEvents-OnRowSelected="revselStudent" ClientEvents-OnGridCreated="rgRevStudents_OnGridCreated">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="200px" />
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true" CommandItemDisplay="None" Width="100%">
                            <NoRecordsTemplate>
                                <center>
                                    No Student records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn>
                                    <HeaderStyle Width="25px" />
                                    <ItemStyle Width="25px" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="Student ID" DataField="StudentID" SortExpression="StudentID"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                    <HeaderStyle Width="100px" />
                                    <ItemStyle Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Last Name" DataField="LastName" SortExpression="LastName"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                    <HeaderStyle Width="100px" />
                                    <ItemStyle Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="First Name" DataField="FirstName" SortExpression="FirstName"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                    <HeaderStyle Width="100px" />
                                    <ItemStyle Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Group" DataField="GrpNum" SortExpression="GrpNum"
                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top"
                                    HeaderStyle-Wrap="false">
                                    <HeaderStyle Width="70px" />
                                    <ItemStyle Width="70px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="ptyStuID" Visible="false" DataField="StuID">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadWindow ID="rwRevReverseClaim" runat="server" Width="" VisibleStatusbar="false"
    Behaviors="Resize" Title="Reverse Claim" KeepInScreenBounds="true" Modal="true"
    OnClientShow="rwRevReverseClaim_OnClientShow">
    <ContentTemplate>
        <div id="divPostAfterRev" runat="server" style="overflow-y: auto;">
            <table width="100%">
                <tr>
                    <td>
                        <fieldset id="fsRevClaimOpenAmt" runat="server">
                            <legend>
                                <table>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblCarName" runat="server" Text="Carrier Name: "></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblCarNameValue" runat="server" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblStudName" runat="server" Text="Student Name: "></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblStudNameValue" runat="server" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblRevClaimOpenAmt" runat="server" Text="Claim Open Amount: "></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblRevClaimOpenAmtValue" runat="server" SkinID="custom"></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblRevPayerCtrlNum" runat="server" Text="Payer Control #:">
                                            </asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblRevPayerCtrlNumValue" runat="server" SkinID="custom">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </legend>
                            <table width="100%">
                                <tr>
                                    <td valign="top" align="right">
                                        <asp:LinkButton ID="lnkRevExcessAmount" runat="server" Text="Penalty/Interest" Font-Bold="true"
                                            ForeColor="#0000ff" OnClientClick="return lnkRevExcessAmount_OnClientClick(this)"
                                            Style="vertical-align: top;"></asp:LinkButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td valign="top" align="right">
                                        <telerik:RadGrid ID="rgRevExcessAmount" runat="server" AllowAutomaticDeletes="True"
                                            Width="850px" AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowSorting="false"
                                            CellSpacing="0" GridLines="None" AllowFilteringByColumn="false" Style="display: none;">
                                            <ValidationSettings ValidationGroup="validateRevExcessAmount" />
                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                <ClientEvents OnGridCreated="rgRevExcessAmount_OnGridCreated" OnBatchEditOpening="rgRevExcessAmount_OnBatchEditOpening"
                                                    OnBatchEditOpened="rgRevExcessAmount_OnBatchEditOpened" OnBatchEditClosed="rgRevExcessAmount_OnBatchEditClosed"
                                                    OnRowClick="rgRevExcessAmount_OnRowClick" OnRowDeleted="rgRevExcessAmount_OnRowDeleted"
                                                    OnRowDataBound="rgRevExcessAmount_OnRowDataBound" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="Batch"
                                                ClientDataKeyNames="AmdClmExcPymtID">
                                                <CommandItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <asp:ImageButton ID="imgRevAddExcessAmt" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                    OnClientClick="return RevExcessAmt_Click(this);" ToolTip="Add Penalty/Interest" />
                                                            </td>
                                                            <td>
                                                                <asp:LinkButton ID="lnkRevAddExcessAmt" runat="server" Text="Add Penalty/Interest"
                                                                    OnClientClick="return RevExcessAmt_Click(this);"></asp:LinkButton>
                                                            </td>
                                                            <td>
                                                                <asp:ImageButton ID="imgRevCancelExcessAmt" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                    OnClientClick="return RevCancelExcessAmt_OnClientClick(this)" ToolTip="Cancel Changes" />
                                                            </td>
                                                            <td>
                                                                <asp:LinkButton ID="lnkRevCancelExcessAmt" runat="server" Text="Cancel Changes" OnClientClick="return RevCancelExcessAmt_OnClientClick(this)"></asp:LinkButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <BatchEditingSettings EditType="Row" />
                                                <CommandItemSettings AddNewRecordText="Add Penalty/Interest" ShowSaveChangesButton="false"
                                                    ShowRefreshButton="false" ShowCancelChangesButton="false" />
                                                <Columns>
                                                    <telerik:GridTemplateColumn HeaderText="AmdClmExcPymtID" UniqueName="AmdClmExcPymtID"
                                                        DataField="AmdClmExcPymtID">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblAmdClmExcPymtID" runat="server"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ClientItemTemplate>
                                                                                                     #= AmdClmExcPymtID #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="0px" />
                                                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="0px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn HeaderText="Excess Amount" UniqueName="ExcessAmount"
                                                        DataField="ExcessAmount">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntRevExcessAmount" runat="server" Width="80px" ClientEvents-OnKeyPress="RestrictEnterKeyInUnpost"
                                                                onkeydown="PreventBackSpaceInRev(this, event);" Value="0" Style="text-align: right;">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblRevExcessAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvRevExcessAmt" runat="server" Display="Dynamic"
                                                                ControlToValidate="rntRevExcessAmount" ErrorMessage="RequiredFieldValidator"
                                                                ForeColor="Red" ValidationGroup="validateRevExcessAmount">Please enter Amount</asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ClientItemTemplate>
                                                                                            <div style="text-align:right;">
                                                                                            #= ExcessAmount #
                                                                                            </div>
                                                        </ClientItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="false" />
                                                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="120px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="DocNum" HeaderText="Doc #" UniqueName="DocNum"
                                                        SortExpression="DocNum">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" Wrap="False" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn HeaderText="Receipt Date" UniqueName="ReceiptDate" DataField="ReceiptDate">
                                                        <ClientItemTemplate>      
                                                                                                    <div Style="text-align:center;" >
                                                                                                                #= ReceiptDate #        
                                                                                                                </div>                                                                                                                                                                                            
                                                        </ClientItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="false" />
                                                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn HeaderText="Memo" UniqueName="ExcMemo" DataField="ExcMemo">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbRevExcMemo" runat="server" MaxLength="255" TextMode="MultiLine"
                                                                Height="25px" Width="280px">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ClientItemTemplate>    
                                                                                                                                                                                                                    #= ExcMemo #        
                                                                                                                                                                                                                                                                                                         
                                                        </ClientItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="250px" Wrap="false" />
                                                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="250px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn HeaderText="Posted Date" UniqueName="PostedDate" DataField="PostedDate"
                                                        SortExpression="PostedDate">
                                                        <ClientItemTemplate>   
                                                                                            <div style="text-align:center;">
                                                                                                                                                                                                                    #= PostedDate #        
                                                                                                                                                                                                                    </div> 
                                                                                                                                                                                                                                                                                                         
                                                        </ClientItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" Wrap="False" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="False" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteRevExcessAmt">
                                                        <HeaderStyle HorizontalAlign="Center" Width="25px" />
                                                        <ItemStyle HorizontalAlign="Center" Width="25px" VerticalAlign="Top" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                            <asp:DataList ID="dlRevClaimDetails" runat="server" DataKeyField="amdClmDetID" OnItemDataBound="dlRevClaimDetails_ItemDataBound">
                                <ItemTemplate>
                                    <fieldset>
                                        <legend>
                                            <table>
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblRevLegProc" runat="server" Text="Procedure Code: "></asp:Label>
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblRevLegProcCode" runat="server" Text='<%# Eval("procCode") %>'></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </legend>
                                        <table width="100%">
                                            <tr>
                                                <td colspan="10">
                                                    <telerik:RadGrid ID="rgReversedPymts" runat="server" CellSpacing="0" GridLines="None"
                                                        AllowFilteringByColumn="false" AllowSorting="false" Width="375px">
                                                        <ClientSettings>
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None" HeaderStyle-HorizontalAlign="Center">
                                                            <CommandItemSettings ShowAddNewRecordButton="false" />
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display
                                                                </center>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridBoundColumn HeaderText="Code" DataField="allocation_code" UniqueName="allocation_code"
                                                                    SortExpression="allocation_code" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="false" HeaderStyle-Width="50px" ItemStyle-Width="50px" HeaderStyle-Wrap="false">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Reversed Payment" DataField="amount" SortExpression="amount"
                                                                    DataFormatString="{0:n}" UniqueName="amount" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="false" HeaderStyle-Width="125px" ItemStyle-Width="125px" ItemStyle-HorizontalAlign="Right"
                                                                    HeaderStyle-Wrap="false">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Reversed On" DataField="allocation_date" SortExpression="allocation_date"
                                                                    UniqueName="allocation_date" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="false" HeaderStyle-Width="200px" ItemStyle-Width="300px" ItemStyle-HorizontalAlign="Center">
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:SqlDataSource ID="sdsReversedPayments" runat="server" ProviderName="System.Data.OracleClient">
                                                    </asp:SqlDataSource>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="width: 110px; white-space: nowrap;">
                                                    <asp:Label ID="lblRevDOS" runat="server" Text="Date of Service: "></asp:Label>
                                                </td>
                                                <td style="width: 120px; white-space: nowrap;">
                                                    <asp:Label ID="lblRevDOSValue" runat="server" Text='<%# Bind("dos") %>' SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td style="width: 110px; white-space: nowrap;">
                                                    <asp:Label ID="lblRevProcCode" runat="server" Text="Procedure Code: "></asp:Label>
                                                </td>
                                                <td style="width: 120px; white-space: nowrap;">
                                                    <asp:Label ID="lblRevProcCodeValue" runat="server" Text='<%# Bind("procCode") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td style="width: 110px; white-space: nowrap;">
                                                    <asp:Label ID="lblRevChargeAmt" runat="server" Text="Charged Amount: "></asp:Label>
                                                </td>
                                                <td style="width: 120px; white-space: nowrap;">
                                                    <telerik:RadNumericTextBox ID="rntRevChargeAmt" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKeyInRev"
                                                        onkeydown="PreventBackSpaceInRev(this, event);" text='<%# Bind("amtCharged") %>'
                                                        Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td style="width: 110px; white-space: nowrap;">
                                                    <asp:Label ID="lblRevAllwdAmt" runat="server" Text="Allowed Amount: "></asp:Label>
                                                </td>
                                                <td style="width: 120px; white-space: nowrap;">
                                                    <telerik:RadNumericTextBox ID="rntRevAllwdAmt" runat="server" Width="100px" MinValue="0"
                                                        ReadOnly="true" Value="0" ClientEvents-OnKeyPress="RestrictEnterKeyInRev" onkeydown="PreventBackSpaceInRev(this, event);"
                                                        ClientEvents-OnBlur="rntRevAllwdAmt_OnBlur" Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td style="width: 110px; white-space: nowrap;">
                                                    <asp:Label ID="lblRevDiscount" runat="server" Text="Prov Adj Discount: "></asp:Label>
                                                </td>
                                                <td style="width: 120px; white-space: nowrap;">
                                                    <telerik:RadNumericTextBox ID="rntRevDiscount" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKeyInRev"
                                                        onkeydown="PreventBackSpaceInRev(this, event);" MinValue="0" Value="0" ClientEvents-OnBlur="rntRevDiscount_OnBlur"
                                                        Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                    &nbsp;<asp:LinkButton ID="lnkRevJournal" runat="server" Text="Journal" Style="vertical-align: bottom;"
                                                        ForeColor="#0000ff" OnClientClick="return lnkRevJournal_OnClientClick(this)"></asp:LinkButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td colspan="10" align="right">
                                                    <telerik:RadGrid ID="rgRevJournal" runat="server" Width="895px" AllowSorting="false"
                                                        CellSpacing="0" GridLines="None" AllowFilteringByColumn="false" Style="display: none;">
                                                        <ClientSettings EnablePostBackOnRowClick="false">
                                                            <ClientEvents OnGridCreated="rgRevJournal_OnGridCreated" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None">
                                                            <Columns>
                                                                <telerik:GridBoundColumn DataField="AllocCode" HeaderText="Code" UniqueName="AllocCode"
                                                                    SortExpression="AllocCode">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="AllocType" HeaderText="Type" UniqueName="AllocType"
                                                                    SortExpression="AllocType">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Amount" UniqueName="Amount" DataField="Amount">
                                                                    <ClientItemTemplate>      
                                                                                                    <div Style="text-align: right;" >
                                                                                                                #= Amount #        
                                                                                                                </div>                                                                                                                                                                                            
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Wrap="false" Width="70px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridBoundColumn DataField="DocNum" HeaderText="Doc #" UniqueName="DocNum"
                                                                    SortExpression="DocNum">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="AllocDate" HeaderText="Date" UniqueName="AllocDate"
                                                                    DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}" SortExpression="AllocDate">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="TxnType" HeaderText="Transaction Type" UniqueName="TxnType"
                                                                    SortExpression="TxnType">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" Wrap="true" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="Memo" HeaderText="Memo" UniqueName="Memo" SortExpression="Memo">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="160px" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" Wrap="true" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="LastUpdatedBy" HeaderText="User" UniqueName="LastUpdatedBy"
                                                                    SortExpression="LastUpdatedBy">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblRevInsPaid" runat="server" Text="Insurance Paid: "></asp:Label>
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <telerik:RadNumericTextBox ID="rntRevInsPaid" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKeyInRev"
                                                        onkeydown="PreventBackSpaceInRev(this, event);" MinValue="0" Value="0" ClientEvents-OnBlur="rntRevInsPaid_OnBlur"
                                                        Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblRevCopay" runat="server" Text="Copay: "></asp:Label>
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <telerik:RadNumericTextBox ID="rntRevCopay" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKeyInRev"
                                                        onkeydown="PreventBackSpaceInRev(this, event);" MinValue="0" Value="0" ClientEvents-OnBlur="rntRevCopay_OnBlur"
                                                        Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblRevDeduction" runat="server" Text="Deductibles: "></asp:Label>
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <telerik:RadNumericTextBox ID="rntRevDeduction" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKeyInRev"
                                                        onkeydown="PreventBackSpaceInRev(this, event);" MinValue="0" Value="0" ClientEvents-OnBlur="rntRevDeduction_OnBlur"
                                                        Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblRevCoIns" runat="server" Text="Co-Insurance: "></asp:Label>
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <telerik:RadNumericTextBox ID="rntRevCoIns" runat="server" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKeyInRev"
                                                        onkeydown="PreventBackSpaceInRev(this, event);" MinValue="0" Value="0" ClientEvents-OnBlur="rntRevCoIns_OnBlur"
                                                        Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblRevProcOpen" runat="server" Text="Open: "></asp:Label>
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblRevProcOpenValue" runat="server" Text='<%# Eval("clmDetOpenAmt","{0:n}") %>'></asp:Label>
                                                    <asp:Label ID="lblRevProcOpenValueToCalc" runat="server" SkinID="custom" Style="display: none;"
                                                        Text='<%# Eval("clmDetOpenAmt","{0:n}") %>'></asp:Label>
                                                    <telerik:RadNumericTextBox ID="rntRevProcOpenValue" runat="server" Text='<%# Eval("clmDetOpenAmt","{0:n}") %>'
                                                        Width="0px" Style="display: none;">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:HiddenField ID="hfRevProcOpenValue" runat="server" Value='<%# Eval("clmDetOpenAmt") %>' />
                                                    &nbsp;<asp:LinkButton ID="lnkRevAddAllocationCodes" runat="server" Text="Allocation Codes"
                                                        Style="vertical-align: bottom;" ForeColor="#0000ff" OnClientClick="return lnkRevAddAllocationCodes_OnClientClick(this)"></asp:LinkButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td colspan="10" align="right">
                                                    <telerik:RadGrid ID="rgRevAllocationCodes" runat="server" AllowAutomaticDeletes="True"
                                                        EnableViewState="false" Width="730px" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                                        AllowSorting="false" CellSpacing="0" GridLines="None" AllowFilteringByColumn="false"
                                                        Style="display: none;">
                                                        <ValidationSettings ValidationGroup="validateRevAllocCode" />
                                                        <ClientSettings EnablePostBackOnRowClick="false">
                                                            <ClientEvents OnGridCreated="rgRevAllocationCodes_OnGridCreated" OnBatchEditOpening="rgRevAllocationCodes_OnBatchEditOpening"
                                                                OnBatchEditOpened="rgRevAllocationCodes_OnBatchEditOpened" OnBatchEditClosing="rgRevAllocationCodes_OnBatchEditClosing"
                                                                OnBatchEditClosed="rgRevAllocationCodes_OnBatchEditClosed" OnRowClick="rgRevAllocationCodes_OnRowClick"
                                                                OnRowDeleted="rgRevAllocationCodes_OnRowDeleted" OnRowDataBound="rgRevAllocationCodes_OnRowDataBound" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="Batch"
                                                            ClientDataKeyNames="AmdRecClmDetID">
                                                            <CommandItemTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td>
                                                                            <asp:ImageButton ID="imgRevAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                                OnClientClick="return revAllocInsert_Click(this);" />
                                                                        </td>
                                                                        <td>
                                                                            <asp:LinkButton ID="lnkRevAddNewRecord" runat="server" Text="Add Allocation Code"
                                                                                OnClientClick="return revAllocInsert_Click(this);" ToolTip="Add Allocation Code"></asp:LinkButton>
                                                                        </td>
                                                                        <td>
                                                                            <asp:ImageButton ID="imgRevCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                                OnClientClick="return RevCancelChanges_OnClientClick(this)" ToolTip="Cancel Changes" />
                                                                        </td>
                                                                        <td>
                                                                            <asp:LinkButton ID="lnkRevCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return RevCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <BatchEditingSettings EditType="Row" />
                                                            <CommandItemSettings AddNewRecordText="Add Allocation Code" ShowSaveChangesButton="false"
                                                                ShowRefreshButton="false" ShowCancelChangesButton="false" />
                                                            <Columns>
                                                                <telerik:GridTemplateColumn HeaderText="amdRecClmDetID" UniqueName="amdRecClmDetID">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblRevamdRecClmDetID" runat="server"></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                                                     #= AmdRecClmDetID #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="0px" />
                                                                    <ItemStyle VerticalAlign="Top" Wrap="false" Width="0px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Code" UniqueName="AllocCode" DataField="AllocCode">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbRevAllocCodes" runat="server" AppendDataBoundItems="true"
                                                                            OnClientDropDownOpening="rcbRevAllocCodes_OnClientDropDownOpening" EmptyMessage="Select"
                                                                            Width="100px" DropDownWidth="240px" OnClientSelectedIndexChanged="rcbRevAllocCodes_OnClientSelectedIndexChanged"
                                                                            OnClientItemsRequesting="rcbRevAllocCodes_OnClientItemsRequesting" OnClientItemsRequested="rcbRevAllocCodes_OnClientItemsRequested"
                                                                            HighlightTemplatedItems="true" EnableTextSelection="false" TabIndex="1" AutoPostBack="false"
                                                                            EnableLoadOnDemand="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                            <HeaderTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td align="left" style="width: 100px;">
                                                                                            <asp:Label ID="lblRevAllocCode" runat="server" Text="Code"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" style="width: 100px;">
                                                                                            <asp:Label ID="lblRevAllocType" runat="server" Text="Type">
                                                                                            </asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </HeaderTemplate>
                                                                            <ClientItemTemplate>
                                                            <table >
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                               #= Text #
                                                            </td>
                                                            <td align="left" style="width: 100px;" >
                                                                #= Attributes.allocType #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                                                            </ClientItemTemplate>
                                                                            <WebServiceSettings Path="~/wsPMSystem.asmx" Method="GetAllocationCodes">
                                                                            </WebServiceSettings>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblRevAllocCodeMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRevAllocCode" runat="server" Display="Dynamic"
                                                                            ControlToValidate="rcbRevAllocCodes" ErrorMessage="RequiredFieldValidator" ForeColor="Red"
                                                                            ValidationGroup="validateRevAllocCode">Please select <br /> Allocation Code</asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                                                     #= AllocCode #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Wrap="false" Width="130px" HorizontalAlign="Left" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Type" UniqueName="AllocType">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblRevEditAllocType" runat="server" Width="90px" SkinID="NoBold"></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                                                     #= AllocType #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="100px" />
                                                                    <ItemStyle VerticalAlign="Top" Wrap="false" Width="100px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Amount" UniqueName="Amount" DataField="Amount">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntRevAmount" runat="server" Width="80px" MinValue="0"
                                                                            Value="0" ClientEvents-OnBlur="rntRevAmount_OnBlur" TabIndex="2" Style="text-align: right;">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblRevAllocAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRevAllocAmt" runat="server" Display="Dynamic"
                                                                            ControlToValidate="rntRevAmount" ErrorMessage="RequiredFieldValidator" ForeColor="Red"
                                                                            ValidationGroup="validateRevAllocCode">Please enter Amount</asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>      
                                                                                                    <div Style="text-align: right;" >
                                                                                                                #= Amount #        
                                                                                                                </div>                                                                                                                                                                                            
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Wrap="false" Width="120px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridBoundColumn DataField="DocNum" HeaderText="Doc #" UniqueName="DocNum"
                                                                    SortExpression="DocNum">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" Wrap="False" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="revDeleteAllocCodes">
                                                                    <HeaderStyle HorizontalAlign="Center" Width="25px" />
                                                                    <ItemStyle HorizontalAlign="Center" Width="25px" VerticalAlign="Top" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td colspan="10">
                                                    <asp:HiddenField ID="hfRevClaimDetID" runat="server" Value='<%# Eval("amdClmDetID") %>' />
                                                    <asp:HiddenField ID="hfRevBillMethod" runat="server" Value='<%# Eval("billMethod") %>' />
                                                </td>
                                            </tr>
                                        </table>
                                    </fieldset>
                                </ItemTemplate>
                            </asp:DataList>
                        </fieldset>
                        <asp:SqlDataSource ID="sdsRevClaimDetails" runat="server" ProviderName="System.Data.OracleClient">
                        </asp:SqlDataSource>
                    </td>
                </tr>
            </table>
        </div>
        <table width="100%">
            <tr>
                <td style="vertical-align: top; width: 40px;">
                    <asp:Label ID="lblNotes" runat="server" Text="Notes:">
                    </asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbNotes" runat="server" TextMode="MultiLine" Width="100%"
                        MaxLength="255">
                    </telerik:RadTextBox>
                </td>
                <td valign="top">
                    <asp:Label ID="lblManPostNotes" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="3" align="center" style="white-space: nowrap;">
                    <telerik:RadButton ID="rbRevPost" runat="server" Text="Post" Width="70px" OnClientClicked="rbRevPost_OnClientClicked"
                        AutoPostBack="false">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbRevCancel" runat="server" Text="Cancel" Width="70px" AutoPostBack="false"
                        OnClientClicked="rbRevCancel_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadWindow ID="rwReverseNotes" runat="server" VisibleStatusbar="false" AutoSize="true"
    Title="Reverse Notes" Behaviors="Close,Move" KeepInScreenBounds="true" Modal="true">
    <ContentTemplate>
        <table width="100%">
            <tr>
                <td colspan="3" style="white-space: nowrap;">
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblRevClaimNo" runat="server" Text="Claim #:"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblRevClaimValue" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblRevStudentName" runat="server" Text="Student Name:"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblRevStuNameValue" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblRevProcedureCode" runat="server" Text="Procedure Code:"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblRevProcedureCodeValue" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="vertical-align: top;">
                    <asp:Label ID="lblRevNotes" runat="server" Text="Notes:">
                    </asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbRevNotes" runat="server" TextMode="MultiLine" Width="400px"
                        Height="70px" MaxLength="255">
                    </telerik:RadTextBox>
                </td>
                <td valign="top">
                    <asp:Label ID="lblManRevNotes" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="3" align="center" style="white-space: nowrap;">
                    <telerik:RadButton ID="rbRevOK" runat="server" Text="Reverse" Width="70px" OnClientClicked="rbRevOK_OnClientClicked"
                        AutoPostBack="false">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbRevCncl" runat="server" Text="Cancel" AutoPostBack="false"
                        Width="70px" OnClientClicked="rbRevCncl_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<asp:SqlDataSource ID="sdsRevClaims" runat="server" ProviderName="System.Data.OracleClient">
</asp:SqlDataSource>
