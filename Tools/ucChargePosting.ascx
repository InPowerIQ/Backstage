<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucChargePosting.ascx.vb"
    Inherits="Tools_ucChargePosting" %>
<telerik:RadAjaxLoadingPanel ID="ralpChargePost" runat="server" Skin="Vista">
</telerik:RadAjaxLoadingPanel>
<%@ Register Src="~/Tools/ucSelectStudent.ascx" TagName="ucSelectStudent" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucReverseClaims.ascx" TagName="ucReverseClaims" TagPrefix="UC" %>
<style type="text/css">
    .RadGrid .rgBatchCurrent
    {
        vertical-align: top !important;
    }
    .RadGrid .rgRow
    {
        vertical-align: top !important;
    }
</style>
<telerik:RadScriptBlock ID="rsbChargePost" runat="server">
    <script type="text/javascript">
        var saveFlag = "Y", rgAllocationCodes, ClaimDetID, PreviousRowType, rgPostedAllocationCodes, PostedClaimDetID;
        var chargePostWindowID, grpUsgGridMode = "", rgNotPostedJournal;
        var rgNotPostedClaimsScrollArea = ""; rgNotPostedClaimsdataHeight = "", rgNotPostedClaimsHeaderDiv = "";
        var rgExcessAmount, ExcAmtGridMode = "", MemoHiddenfield = "", AmdRcptClmDetId = "";

        function ucChargePost(grpID, recID, windowID, ERAFlag, EdiEraID, PostingMode, insCarID, PMInsCarID, carrierName) {
            document.getElementById("<%= hfReceiptID.ClientID %>").value = recID;
            document.getElementById("<%= hfRecGrpID.ClientID %>").value = grpID;
            document.getElementById("<%= hfERAFlag.ClientID %>").value = ERAFlag;
            document.getElementById("<%= hfEDIERAID.ClientID %>").value = EdiEraID;
            document.getElementById("<%= hfPostingMode.ClientID %>").value = PostingMode;
            document.getElementById("<%= hfValInsCarID.ClientID %>").value = insCarID;
            document.getElementById("<%= hfValPMInsCarID.ClientID %>").value = PMInsCarID;
            document.getElementById("<%= hfRcptCarName.ClientID %>").value = carrierName;

            chargePostWindowID = windowID;
            $find(windowID).show();

            document.getElementById("<%= hfPostLinkClick.ClientID %>").value = "Y";

            if (document.getElementById("<%= hfPostingMode.ClientID %>").value == "Edit") {
                if (document.getElementById("<%= hfPostLinkClick.ClientID %>").value == "Y") {
                    $find("<%= rtsChargePost.ClientID %>").set_selectedIndex(1);
                }
            }
            else {
                if (document.getElementById("<%= hfPostingMode.ClientID %>").value == "View|ERA") {
                    if (document.getElementById("<%= hfPostLinkClick.ClientID %>").value == "Y") {
                        $find("<%= rtsChargePost.ClientID %>").set_selectedIndex(0);
                    }
                }
                else {
                    if (document.getElementById("<%= hfPostingMode.ClientID %>").value == "View") {
                        $find("<%= rtsChargePost.ClientID %>").set_selectedIndex(2);
                    }
                }
            }

            document.getElementById("<%= btnRebindNotPostedClaims.ClientID %>").click();
            return false;
        }

        function RestrictEnterKeyInUnpost(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function PreventBackSpaceInUnpost(sender, e) {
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

        function rbViewERA_OnClientClicked(sender, args) {
            if (document.getElementById("<%= hfEDIERAID.ClientID  %>").value == "") {
                alert("NO ERA FOUND");
            } else {
                if ($find("<%= rtsChargePost.ClientID %>").get_selectedIndex() == 1) {
                    $find("<%= rbViewERAHidden.ClientID %>").click();
                }
                else if ($find("<%= rtsChargePost.ClientID %>").get_selectedIndex() == 3) {
                    $find("<%= rbViewERAHidden.ClientID %>").click();
                }
                else {
                    $find("<%= rbViewERAHidden.ClientID %>").click();
                }
            }
        }

        function rtbClaims_OnKeyPress(sender, args) {
            if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                if (sender.get_textBoxValue() == "" && ($find("<%= rcbStudents.ClientID %>").get_text() == "" || $find("<%= rcbStudents.ClientID %>").get_text() == "Select Student")) {
                    document.getElementById("<%= hfStuID.ClientID %>").value = "";
                    alert("Please enter Claim # or select student");
                } else {
                    $find("<%= rbFindClaims.ClientID %>").click();
                }
                args.set_cancel(true);
            }
        }

        function rbFindClaims_OnClientClicking(sender, args) {
            if ($find("<%= rtbClaims.ClientID %>").get_textBoxValue() == "" && ($find("<%= rcbStudents.ClientID %>").get_text() == "" || $find("<%= rcbStudents.ClientID %>").get_text() == "Select Student")) {
                document.getElementById("<%= hfStuID.ClientID %>").value = "";
                alert("Please enter Claim # or select student");
                args.set_cancel(true);
            }
        }

        function imgFindStudent_OnClientClick(sender, e) {
            if (document.getElementById("<%= hfOpenStudentWindowFlag.ClientID %>").value == "Y") {
                ucSelectStudents(document.getElementById("<%= hfRecGrpID.ClientID %>").value, "Y");
            }
            else {
                document.getElementById("<%= hfOpenStudentWindowFlag.ClientID %>").value = "Y";
            }
            return false;
        }

        function ucSelStudentWindowClose() {

        }

        function ucSelectedStudentDetails(SelStuID) {
            document.getElementById("<%= hfStuID.ClientID %>").value = SelStuID;
            wsPMSystem.GetStudentName(SelStuID,
                                 function GetStudentNameSuccess(result) {
                                     if (result.split("|")[0] == "SUCCESS") {
                                         if ($find("<%= rtsChargePost.ClientID %>").get_selectedIndex() == 1) {
                                             $find("<%= rcbStudents.ClientID %>").set_text(result.split("|")[1]);
                                             $find("<%= rcbStudents.ClientID %>").requestItems();
                                         }
                                     }
                                     else
                                         alert("Problem in getting Student Name. Please contact administrator");
                                 },
                                  function GetStudentNameFailure() {
                                      alert("Problem in getting Student Name. Please contact administrator");
                                  });
            return false;
        }

        function rcbStudents_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["ShowAll"] = true;
            args.get_context()["GrpID"] = document.getElementById("<%= hfRecGrpID.ClientID %>").value;
        }

        function rcbStudents_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    var item = sender.get_items().getItem(0);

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
                            alert("Problem in getting students. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }

        function rcbStudents_OnClientSelectedIndexChanged(sender, args) {
            if ($find("<%= rtbClaims.ClientID %>").get_textBoxValue() == "" && ($find("<%= rcbStudents.ClientID %>").get_text() == "" || $find("<%= rcbStudents.ClientID %>").get_text() == "Select Student")) {
                document.getElementById("<%= hfOpenStudentWindowFlag.ClientID %>").value = "N";
                document.getElementById("<%= hfStuID.ClientID %>").value = "";
                alert("Please enter Claim # or select student");
            } else {
                document.getElementById("<%= hfOpenStudentWindowFlag.ClientID %>").value = "N";
                document.getElementById("<%= hfStuID.ClientID %>").value = sender.get_value();
                $find("<%= rbFindClaims.ClientID %>").click();
            }
        }

        function rcbStudents_OnClientFocus(sender, args) {
            if (sender.get_text() == "" || sender.get_text() == "Select Student") {
                document.getElementById("<%= hfStuID.ClientID %>").value = "";
                sender.set_emptyMessage("");
            }
        }

        function rcbStudents_OnClientBlur(sender, args) {
            if (sender.get_text() == "" || sender.get_text() == "Select Student") {
                document.getElementById("<%= hfStuID.ClientID %>").value = "";
                sender.set_emptyMessage("Select Student");
            }
        }

        //Bind Excess or Interest Amount Grid - Begin

        function lnkExcessAmount_OnClientClick(sender) {
            if (sender.innerHTML == "Penalty/Interest") {
                sender.innerHTML = "Hide Penalty/Interest";
                rgExcessAmount = $find(sender.id.replace("lnkExcessAmount", "rgExcessAmount"));
                $find(rgExcessAmount.get_id()).get_element().style.display = "";

                BindExcessAmountGrid();
                rgExcessAmount_OnGridCreated($find(rgExcessAmount.get_id()), '');
            } else {

                if (rgExcessAmount.get_batchEditingManager().hasChanges(rgExcessAmount.get_masterTableView())) {
                    alert("There are unsaved changes. Please save or cancel the changes.");
                } else {
                    sender.innerHTML = "Penalty/Interest";
                    rgExcessAmount = $find(sender.id.replace("lnkExcessAmount", "rgExcessAmount"));
                    EmptyExcessAmountGrid();
                    $find(rgExcessAmount.get_id()).get_element().style.display = "none";
                    rgNotPostedClaims_OnGridCreated($find("<%= rgNotPostedClaims.ClientID %>"), '');
                }
            }

            return false;
        }

        function BindExcessAmountGrid() {
            $find("<%= ralpChargePost.ClientID %>").show(rgExcessAmount.get_id());
            var amdclmHdrID = $find("<%= rgNotPostedClaims.ClientID %>").get_masterTableView().get_dataItems()[document.getElementById("<%= hfExpClaimIndex.ClientID %>").value].getDataKeyValue("claimNo");
            wsPMSystem.GetExcAmtList(document.getElementById("<%= hfReceiptID.ClientID %>").value, amdclmHdrID, GetExcAmtListSuccess, GetExcAmtListFailure);
        }

        function GetExcAmtListSuccess(ExcAmtList) {
            var masterTableView = rgExcessAmount.get_masterTableView();
            if (ExcAmtList.length > 0) {
                if (ExcAmtList[0].ErrMsg == "SUCCESS") {
                    masterTableView.set_dataSource(ExcAmtList);
                    masterTableView.dataBind();
                }
                else {
                    alert(ExcAmtList[0].ErrMsg);
                }
            }
            else {
                EmptyExcessAmountGrid();
            }
            rgExcessAmount_OnGridCreated($find(rgExcessAmount.get_id()), '');
            $find("<%= ralpChargePost.ClientID %>").hide(rgExcessAmount.get_id());
            return false;
        }

        function GetExcAmtListFailure(result) {
            alert(result.get_message());
        }

        function EmptyExcessAmountGrid() {
            if ($find(rgExcessAmount.get_id()).get_masterTableView() != null) {
                $find(rgExcessAmount.get_id()).get_masterTableView().set_dataSource(new Array());
                $find(rgExcessAmount.get_id()).get_masterTableView().dataBind();
            }
        }

        function rgExcessAmount_OnRowDataBound(sender, args) {
            $find(sender.get_id()).get_masterTableView().getCellByColumnUniqueName(args.get_item(), "DeleteExcessAmt").style.visibility = "hidden";
        }

        function rgExcessAmount_OnGridCreated(sender, args) {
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

            var ExcessAmtGridHt = browserWinHeight * 0.1;
            var ExcessAmtcrollArea = sender.GridDataDiv;

            if ($find(sender.get_id()).get_masterTableView() != null)
                var ExcessdataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (ExcessAmtcrollArea != null) {
                if (ExcessAmtGridHt > ExcessdataHeight) {
                    ExcessAmtcrollArea.style.height = ExcessdataHeight + 20 + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    ExcessAmtcrollArea.style.height = ExcessAmtGridHt + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%"; ;
                }
                rgNotPostedClaims_OnGridCreated($find("<%= rgNotPostedClaims.ClientID %>"), '');
            }
        }

        function rgExcessAmount_OnBatchEditOpening(sender, args) {
            if (ExcAmtGridMode == "Edit") {
                args.set_cancel(true);
            }
            if (args.get_columnUniqueName() == "postedDate" || args.get_columnUniqueName() == "DocNum" || args.get_columnUniqueName() == "ReceiptDate") {
                args.set_cancel(true);
            }
        }

        function rgExcessAmount_OnBatchEditOpened(sender, args) {
            if (args.get_columnUniqueName() == "ExcessAmount") {
                rntExcessAmount = $telerik.findElement(args.get_cell(), "rntExcessAmount");
                if ($find(rntExcessAmount.id).get_value() == "")
                    $find(rntExcessAmount.id).set_value(0);


                if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                    for (var i = 0; i < $find(sender.get_id()).get_masterTableView().get_dataItems().length; i++) {
                        var ExcAmtrow = $find(sender.get_id()).get_masterTableView().get_dataItems()[i];
                        if (ExcAmtrow.get_itemIndexHierarchical().indexOf("-") != -1)
                            $find(sender.get_id()).get_masterTableView().getCellByColumnUniqueName(ExcAmtrow, "DeleteExcessAmt").style.visibility = "hidden";
                        else
                            break;
                    }
                }
            }
            if (args.get_columnUniqueName() == "ExcMemo") {
                rgExcessAmount_OnGridCreated($find(rgExcessAmount.get_id()), '');
            }
        }

        function rgExcessAmount_OnBatchEditClosed(sender, args) {
            if (args.get_columnUniqueName() == "ExcessAmount") {
                rgExcessAmount_OnGridCreated($find(rgExcessAmount.get_id()), '');

                if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                    for (var i = 0; i < $find(sender.get_id()).get_masterTableView().get_dataItems().length; i++) {
                        var ExcAmtrow = $find(sender.get_id()).get_masterTableView().get_dataItems()[i];
                        if (ExcAmtrow.get_itemIndexHierarchical().indexOf("-") != -1)
                            $find(sender.get_id()).get_masterTableView().getCellByColumnUniqueName(ExcAmtrow, "DeleteExcessAmt").style.visibility = "";
                        else
                            break;
                    }
                }
            }
        }

        function rgExcessAmount_OnRowClick(sender, args) {
            if (args.get_itemIndexHierarchical() > -1)
                ExcAmtGridMode = "Edit";
            else
                ExcAmtGridMode = "Insert";
        }

        function rgExcessAmount_OnRowDeleted(sender, args) {
            rgExcessAmount_OnGridCreated($find(sender.get_id()), '');
        }

        function ExcessAmt_Click(sender) {
            rgExcessAmount = $find(sender.id.split("rgExcessAmount")[0] + "rgExcessAmount");
            ExcAmtGridMode = "Insert";
            rgExcessAmount.get_batchEditingManager().addNewRecord(rgExcessAmount.get_masterTableView());
            return false;
        }

        function CancelExcessAmt_OnClientClick(sender) {
            if (rgExcessAmount.get_masterTableView() != null) {
                if (rgExcessAmount != null) {
                    if (rgExcessAmount.get_masterTableView().get_dataItems().length != 0) {
                        for (var i = 0; i < rgExcessAmount.get_masterTableView().get_dataItems().length; i++) {
                            var row = rgExcessAmount.get_masterTableView().get_dataItems()[i];
                            var AmdClmExcPymtID_Cell = row.get_cell("AmdClmExcPymtID");
                            var AmdClmExcPymtID_CellValue = rgExcessAmount.get_batchEditingManager().getCellValue(AmdClmExcPymtID_Cell);
                            if (AmdClmExcPymtID_CellValue == "") {
                                rgExcessAmount.get_masterTableView().deleteItem(row.get_element());
                            }
                        }
                    }
                }
            }

            BindExcessAmountGrid();
            $find("<%= ralpChargePost.ClientID %>").hide(rgExcessAmount.get_id());
            return false;
        }

        //Bind Excess or Interest Amount Grid - End
        function lnkMemo_OnClientClick(sender, allocClaimValue, allocStuNameValue, allocPocCodeValue) {
            if (sender.innerHTML == "Insurance Paid: ") {
                MemoHiddenfield = document.getElementById(sender.id.replace("lnkInsPaid", "hfInsPaidMemo"));
                $find("<%= rwAllocNotes.ClientID  %>").set_title("Insurance Paid - Memo");
            }
            else if (sender.innerHTML == "Copay: ") {
                MemoHiddenfield = document.getElementById(sender.id.replace("lnkCopay", "hfCopayMemo"));
                $find("<%= rwAllocNotes.ClientID  %>").set_title("Copay - Memo");
            }
            else if (sender.innerHTML == "Deductibles: ") {
                MemoHiddenfield = document.getElementById(sender.id.replace("lnkDeduction", "hfDeductionMemo"));
                $find("<%= rwAllocNotes.ClientID  %>").set_title("Deductibles - Memo");
            }
            else if (sender.innerHTML == "Co-Insurance: ") {
                MemoHiddenfield = document.getElementById(sender.id.replace("lnkCoIns", "hfCoInsMemo"));
                $find("<%= rwAllocNotes.ClientID  %>").set_title("Co-Insurance - Memo");
            }

            if (MemoHiddenfield.value != "")
                $find("<%= rtbAllocNotes.ClientID  %>").set_value(MemoHiddenfield.value);
            else
                $find("<%= rtbAllocNotes.ClientID  %>").set_value("");

            document.getElementById("<%= lblAllocClaimValue.ClientID %>").innerHTML = allocClaimValue;
            document.getElementById("<%= lblAllocStuNameValue.ClientID %>").innerHTML = allocStuNameValue;
            document.getElementById("<%= lblAllocProcCodeValue.ClientID %>").innerHTML = allocPocCodeValue;

            $find("<%= rwAllocNotes.ClientID  %>").show();
            return false;

        }

        function rwAllocNotes_OnClientClose(sender, args) {
            if ($find("<%= rtbAllocNotes.ClientID  %>").get_textBoxValue() != "")
                MemoHiddenfield.value = $find("<%= rtbAllocNotes.ClientID  %>").get_textBoxValue();
            else
                MemoHiddenfield.value = "";

            MemoHiddenfield = "";
            $find("<%= rwAllocNotes.ClientID  %>").hide();
        }

        function rntAllwdAmt_OnBlur(sender, args) {
            if (sender.get_value().toString() == "")
                sender.set_value(0);

            var rntChargeAmt = $find(sender.get_id().replace("rntAllwdAmt", "rntChargeAmt"));
            var rntDiscount = $find(sender.get_id().replace("rntAllwdAmt", "rntDiscount"));
            var rntInsPaid = $find(sender.get_id().replace("rntAllwdAmt", "rntInsPaid"));
            var rntCopay = $find(sender.get_id().replace("rntAllwdAmt", "rntCopay"));
            var rntDeduction = $find(sender.get_id().replace("rntAllwdAmt", "rntDeduction"));
            var rntCoIns = $find(sender.get_id().replace("rntAllwdAmt", "rntCoIns"));
            var rgAllocCodes = $find(sender.get_id().replace("rntAllwdAmt", "rgAllocationCodes"));
            var lblProcOpenValue = document.getElementById(sender.get_id().replace("rntAllwdAmt", "lblProcOpenValue"));
            var lblProcOpenValueToCalc = document.getElementById(sender.get_id().replace("rntAllwdAmt", "lblProcOpenValueToCalc"));
            var rntTest = $find(sender.get_id().replace("rntAllwdAmt", "rntTest"));
            var addAllocAmt = 0;

            rntDiscount.set_value(parseFloat(rntTest.get_value()) - parseFloat(sender.get_value()));

            if (rntChargeAmt.get_value() != "")
                chargeAmt = rntChargeAmt.get_value();
            else
                chargeAmt = 0;

            if (rntDiscount.get_value() != "")
                Discount = rntDiscount.get_value();
            else
                Discount = 0;

            if (rntInsPaid.get_value() != "")
                InsPaid = rntInsPaid.get_value();
            else
                InsPaid = 0;

            if (rntCopay.get_value() != "")
                Copay = rntCopay.get_value();
            else
                Copay = 0;

            if (rntDeduction.get_value() != "")
                Deductibles = rntDeduction.get_value();
            else
                Deductibles = 0;

            if (rntCoIns.get_value() != "")
                CoIns = rntCoIns.get_value();
            else
                CoIns = 0;

            if (rgAllocCodes != null) {
                if (rgAllocCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgAllocCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgAllocCodes.get_masterTableView().get_dataItems()[i];
                        var amdRecClmDetID_Cell = row.get_cell("amdRecClmDetID");
                        var amdRecClmDetID_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amdRecClmDetID_Cell);
                        if (amdRecClmDetID_CellValue == "") {
                            var amount_Cell = row.get_cell("Amount");
                            var amount_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amount_Cell);
                            if (amount_CellValue == "")
                                addAllocAmt = parseFloat(addAllocAmt) + 0;
                            else
                                addAllocAmt = parseFloat(addAllocAmt) + parseFloat(amount_CellValue);
                        }
                    }
                }
            }

            procOpen = parseFloat(rntTest.get_value()) - (parseFloat(Discount) + parseFloat(InsPaid) + parseFloat(Copay) + parseFloat(Deductibles) + parseFloat(CoIns) + parseFloat(addAllocAmt));

            lblProcOpenValue.innerHTML = parseFloat(procOpen).toLocaleString('en-US');
            lblProcOpenValueToCalc.innerHTML = parseFloat(procOpen);

            var dlClaimDetails = document.getElementById(sender.get_id().split("dlClaimDetails")[0] + "dlClaimDetails");
            var lblClaimOpenAmtValue = document.getElementById(dlClaimDetails.id.replace("dlClaimDetails", "lblClaimOpenAmtValue"));

            var ClaimOpenAmt = 0;
            for (var i = 0; i < dlClaimDetails.rows.length; i++) {
                ClaimOpenAmt = parseFloat(ClaimOpenAmt) + parseFloat($telerik.findElement(dlClaimDetails.rows[i], "lblProcOpenValueToCalc").innerHTML);
            }

            lblClaimOpenAmtValue.innerHTML = parseFloat(ClaimOpenAmt).toLocaleString('en-US');

            if (lblClaimOpenAmtValue.innerHTML == 0)
                lblClaimOpenAmtValue.style.color = "green";
            else if (lblClaimOpenAmtValue.innerHTML > 0)
                lblClaimOpenAmtValue.style.color = "black";
            else if (lblClaimOpenAmtValue.innerHTML < 0)
                lblClaimOpenAmtValue.style.color = "red";


            if (lblProcOpenValue.innerHTML == 0)
                lblProcOpenValue.style.color = "green";
            else if (lblProcOpenValue.innerHTML > 0)
                lblProcOpenValue.style.color = "black";
            else if (lblProcOpenValue.innerHTML < 0)
                lblProcOpenValue.style.color = "red";

        }

        function rntDiscount_OnBlur(sender, args) {
            if (sender.get_value().toString() == "")
                sender.set_value(0);

            var rntChargeAmt = $find(sender.get_id().replace("rntDiscount", "rntChargeAmt"));
            var rntAllwdAmt = $find(sender.get_id().replace("rntDiscount", "rntAllwdAmt"));
            var rntDiscount = $find(sender.get_id().replace("rntDiscount", "rntDiscount"));
            var rntInsPaid = $find(sender.get_id().replace("rntDiscount", "rntInsPaid"));
            var rntCopay = $find(sender.get_id().replace("rntDiscount", "rntCopay"));
            var rntDeduction = $find(sender.get_id().replace("rntDiscount", "rntDeduction"));
            var rntCoIns = $find(sender.get_id().replace("rntDiscount", "rntCoIns"));
            var rgAllocCodes = $find(sender.get_id().replace("rntDiscount", "rgAllocationCodes"));
            var lblProcOpenValue = document.getElementById(sender.get_id().replace("rntDiscount", "lblProcOpenValue"));
            var lblProcOpenValueToCalc = document.getElementById(sender.get_id().replace("rntDiscount", "lblProcOpenValueToCalc"));
            var rntTest = $find(sender.get_id().replace("rntDiscount", "rntTest"));
            var addAllocAmt = 0;

            rntAllwdAmt.set_value(parseFloat(rntTest.get_value()) - parseFloat(sender.get_value()));

            if (rntChargeAmt.get_value() != "")
                chargeAmt = rntChargeAmt.get_value();
            else
                chargeAmt = 0;

            if (rntDiscount.get_value() != "")
                Discount = rntDiscount.get_value();
            else
                Discount = 0;

            if (rntInsPaid.get_value() != "")
                InsPaid = rntInsPaid.get_value();
            else
                InsPaid = 0;

            if (rntCopay.get_value() != "")
                Copay = rntCopay.get_value();
            else
                Copay = 0;

            if (rntDeduction.get_value() != "")
                Deductibles = rntDeduction.get_value();
            else
                Deductibles = 0;

            if (rntCoIns.get_value() != "")
                CoIns = rntCoIns.get_value();
            else
                CoIns = 0;

            if (rgAllocCodes != null) {
                if (rgAllocCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgAllocCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgAllocCodes.get_masterTableView().get_dataItems()[i];
                        var amdRecClmDetID_Cell = row.get_cell("amdRecClmDetID");
                        var amdRecClmDetID_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amdRecClmDetID_Cell);
                        if (amdRecClmDetID_CellValue == "") {
                            var amount_Cell = row.get_cell("Amount");
                            var amount_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amount_Cell);
                            if (amount_CellValue == "")
                                addAllocAmt = parseFloat(addAllocAmt) + 0;
                            else
                                addAllocAmt = parseFloat(addAllocAmt) + parseFloat(amount_CellValue);
                        }
                    }
                }
            }

            procOpen = parseFloat(rntTest.get_value()) - (parseFloat(Discount) + parseFloat(InsPaid) + parseFloat(Copay) + parseFloat(Deductibles) + parseFloat(CoIns) + parseFloat(addAllocAmt));

            lblProcOpenValue.innerHTML = parseFloat(procOpen).toLocaleString('en-US');
            lblProcOpenValueToCalc.innerHTML = parseFloat(procOpen);

            var dlClaimDetails = document.getElementById(sender.get_id().split("dlClaimDetails")[0] + "dlClaimDetails");
            var lblClaimOpenAmtValue = document.getElementById(dlClaimDetails.id.replace("dlClaimDetails", "lblClaimOpenAmtValue"));

            var ClaimOpenAmt = 0;
            for (var i = 0; i < dlClaimDetails.rows.length; i++) {
                ClaimOpenAmt = parseFloat(ClaimOpenAmt) + parseFloat($telerik.findElement(dlClaimDetails.rows[i], "lblProcOpenValueToCalc").innerHTML);
            }

            lblClaimOpenAmtValue.innerHTML = parseFloat(ClaimOpenAmt).toLocaleString('en-US');

            if (lblClaimOpenAmtValue.innerHTML == 0)
                lblClaimOpenAmtValue.style.color = "green";
            else if (lblClaimOpenAmtValue.innerHTML > 0)
                lblClaimOpenAmtValue.style.color = "black";
            else if (lblClaimOpenAmtValue.innerHTML < 0)
                lblClaimOpenAmtValue.style.color = "red";

            if (lblProcOpenValue.innerHTML == 0)
                lblProcOpenValue.style.color = "green";
            else if (lblProcOpenValue.innerHTML > 0)
                lblProcOpenValue.style.color = "black";
            else if (lblProcOpenValue.innerHTML < 0)
                lblProcOpenValue.style.color = "red";
        }

        function rntInsPaid_OnBlur(sender, args) {
            if (sender.get_value().toString() == "")
                sender.set_value("0");

            var chargeAmt, Discount, InsPaid, Copay, Deductibles, CoIns, procOpen;

            var rntChargeAmt = $find(sender.get_id().replace("rntInsPaid", "rntChargeAmt"));
            var rntDiscount = $find(sender.get_id().replace("rntInsPaid", "rntDiscount"));
            var rntInsPaid = $find(sender.get_id().replace("rntInsPaid", "rntInsPaid"));
            var rntCopay = $find(sender.get_id().replace("rntInsPaid", "rntCopay"));
            var rntDeduction = $find(sender.get_id().replace("rntInsPaid", "rntDeduction"));
            var rntCoIns = $find(sender.get_id().replace("rntInsPaid", "rntCoIns"));
            var rgAllocCodes = $find(sender.get_id().replace("rntInsPaid", "rgAllocationCodes"));
            var lblProcOpenValue = document.getElementById(sender.get_id().replace("rntInsPaid", "lblProcOpenValue"));
            var lblProcOpenValueToCalc = document.getElementById(sender.get_id().replace("rntInsPaid", "lblProcOpenValueToCalc"));
            var rntTest = $find(sender.get_id().replace("rntInsPaid", "rntTest"));
            var addAllocAmt = 0;

            if (rntChargeAmt.get_value() != "")
                chargeAmt = rntChargeAmt.get_value();
            else
                chargeAmt = 0;

            if (rntDiscount.get_value() != "")
                Discount = rntDiscount.get_value();
            else
                Discount = 0;

            if (rntInsPaid.get_value() != "")
                InsPaid = rntInsPaid.get_value();
            else
                InsPaid = 0;

            if (rntCopay.get_value() != "")
                Copay = rntCopay.get_value();
            else
                Copay = 0;

            if (rntDeduction.get_value() != "")
                Deductibles = rntDeduction.get_value();
            else
                Deductibles = 0;

            if (rntCoIns.get_value() != "")
                CoIns = rntCoIns.get_value();
            else
                CoIns = 0;

            if (rgAllocCodes != null) {
                if (rgAllocCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgAllocCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgAllocCodes.get_masterTableView().get_dataItems()[i];
                        var amdRecClmDetID_Cell = row.get_cell("amdRecClmDetID");
                        var amdRecClmDetID_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amdRecClmDetID_Cell);
                        if (amdRecClmDetID_CellValue == "") {
                            var amount_Cell = row.get_cell("Amount");
                            var amount_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amount_Cell);
                            if (amount_CellValue == "")
                                addAllocAmt = parseFloat(addAllocAmt) + 0;
                            else
                                addAllocAmt = parseFloat(addAllocAmt) + parseFloat(amount_CellValue);
                        }
                    }
                }
            }

            procOpen = parseFloat(rntTest.get_value()) - (parseFloat(Discount) + parseFloat(InsPaid) + parseFloat(Copay) + parseFloat(Deductibles) + parseFloat(CoIns) + parseFloat(addAllocAmt));

            lblProcOpenValue.innerHTML = parseFloat(procOpen).toLocaleString('en-US');
            lblProcOpenValueToCalc.innerHTML = parseFloat(procOpen);

            var dlClaimDetails = document.getElementById(sender.get_id().split("dlClaimDetails")[0] + "dlClaimDetails");
            var lblClaimOpenAmtValue = document.getElementById(dlClaimDetails.id.replace("dlClaimDetails", "lblClaimOpenAmtValue"));

            var ClaimOpenAmt = 0;
            for (var i = 0; i < dlClaimDetails.rows.length; i++) {
                ClaimOpenAmt = parseFloat(ClaimOpenAmt) + parseFloat($telerik.findElement(dlClaimDetails.rows[i], "lblProcOpenValueToCalc").innerHTML); ;
            }

            lblClaimOpenAmtValue.innerHTML = parseFloat(ClaimOpenAmt).toLocaleString('en-US');

            if (lblClaimOpenAmtValue.innerHTML == 0)
                lblClaimOpenAmtValue.style.color = "green";
            else if (lblClaimOpenAmtValue.innerHTML > 0)
                lblClaimOpenAmtValue.style.color = "black";
            else if (lblClaimOpenAmtValue.innerHTML < 0)
                lblClaimOpenAmtValue.style.color = "red";


            if (lblProcOpenValue.innerHTML == 0)
                lblProcOpenValue.style.color = "green";
            else if (lblProcOpenValue.innerHTML > 0)
                lblProcOpenValue.style.color = "black";
            else if (lblProcOpenValue.innerHTML < 0)
                lblProcOpenValue.style.color = "red";
        }

        function rntCopay_OnBlur(sender, args) {
            if (sender.get_value().toString() == "")
                sender.set_value(0);

            var chargeAmt, Discount, InsPaid, Copay, Deductibles, CoIns, procOpen;

            var rntChargeAmt = $find(sender.get_id().replace("rntCopay", "rntChargeAmt"));
            var rntDiscount = $find(sender.get_id().replace("rntCopay", "rntDiscount"));
            var rntInsPaid = $find(sender.get_id().replace("rntCopay", "rntInsPaid"));
            var rntCopay = $find(sender.get_id().replace("rntCopay", "rntCopay"));
            var rntDeduction = $find(sender.get_id().replace("rntCopay", "rntDeduction"));
            var rntCoIns = $find(sender.get_id().replace("rntCopay", "rntCoIns"));
            var rgAllocCodes = $find(sender.get_id().replace("rntCopay", "rgAllocationCodes"));
            var lblProcOpenValue = document.getElementById(sender.get_id().replace("rntCopay", "lblProcOpenValue"));
            var lblProcOpenValueToCalc = document.getElementById(sender.get_id().replace("rntCopay", "lblProcOpenValueToCalc"));
            var rntTest = $find(sender.get_id().replace("rntCopay", "rntTest"));
            var addAllocAmt = 0;

            if (rntChargeAmt.get_value() != "")
                chargeAmt = rntChargeAmt.get_value();
            else
                chargeAmt = 0;

            if (rntDiscount.get_value() != "")
                Discount = rntDiscount.get_value();
            else
                Discount = 0;

            if (rntInsPaid.get_value() != "")
                InsPaid = rntInsPaid.get_value();
            else
                InsPaid = 0;

            if (rntCopay.get_value() != "")
                Copay = rntCopay.get_value();
            else
                Copay = 0;

            if (rntDeduction.get_value() != "")
                Deductibles = rntDeduction.get_value();
            else
                Deductibles = 0;

            if (rntCoIns.get_value() != "")
                CoIns = rntCoIns.get_value();
            else
                CoIns = 0;

            if (rgAllocCodes != null) {
                if (rgAllocCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgAllocCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgAllocCodes.get_masterTableView().get_dataItems()[i];
                        var amdRecClmDetID_Cell = row.get_cell("amdRecClmDetID");
                        var amdRecClmDetID_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amdRecClmDetID_Cell);
                        if (amdRecClmDetID_CellValue == "") {
                            var amount_Cell = row.get_cell("Amount");
                            var amount_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amount_Cell);
                            if (amount_CellValue == "")
                                addAllocAmt = parseFloat(addAllocAmt) + 0;
                            else
                                addAllocAmt = parseFloat(addAllocAmt) + parseFloat(amount_CellValue);
                        }
                    }
                }
            }

            procOpen = parseFloat(rntTest.get_value()) - (parseFloat(Discount) + parseFloat(InsPaid) + parseFloat(Copay) + parseFloat(Deductibles) + parseFloat(CoIns) + parseFloat(addAllocAmt));

            lblProcOpenValue.innerHTML = parseFloat(procOpen).toLocaleString('en-US');
            lblProcOpenValueToCalc.innerHTML = parseFloat(procOpen);

            var dlClaimDetails = document.getElementById(sender.get_id().split("dlClaimDetails")[0] + "dlClaimDetails");
            var lblClaimOpenAmtValue = document.getElementById(dlClaimDetails.id.replace("dlClaimDetails", "lblClaimOpenAmtValue"));

            var ClaimOpenAmt = 0;
            for (var i = 0; i < dlClaimDetails.rows.length; i++) {
                ClaimOpenAmt = parseFloat(ClaimOpenAmt) + parseFloat($telerik.findElement(dlClaimDetails.rows[i], "lblProcOpenValueToCalc").innerHTML);
            }

            lblClaimOpenAmtValue.innerHTML = parseFloat(ClaimOpenAmt).toLocaleString('en-US');

            if (lblClaimOpenAmtValue.innerHTML == 0)
                lblClaimOpenAmtValue.style.color = "green";
            else if (lblClaimOpenAmtValue.innerHTML > 0)
                lblClaimOpenAmtValue.style.color = "black";
            else if (lblClaimOpenAmtValue.innerHTML < 0)
                lblClaimOpenAmtValue.style.color = "red";

            if (lblProcOpenValue.innerHTML == 0)
                lblProcOpenValue.style.color = "green";
            else if (lblProcOpenValue.innerHTML > 0)
                lblProcOpenValue.style.color = "black";
            else if (lblProcOpenValue.innerHTML < 0)
                lblProcOpenValue.style.color = "red";

        }

        function rntDeduction_OnBlur(sender, args) {
            if (sender.get_value().toString() == "")
                sender.set_value(0);

            var chargeAmt, Discount, InsPaid, Copay, Deductibles, CoIns, procOpen;

            var rntChargeAmt = $find(sender.get_id().replace("rntDeduction", "rntChargeAmt"));
            var rntDiscount = $find(sender.get_id().replace("rntDeduction", "rntDiscount"));
            var rntInsPaid = $find(sender.get_id().replace("rntDeduction", "rntInsPaid"));
            var rntCopay = $find(sender.get_id().replace("rntDeduction", "rntCopay"));
            var rntDeduction = $find(sender.get_id().replace("rntDeduction", "rntDeduction"));
            var rntCoIns = $find(sender.get_id().replace("rntDeduction", "rntCoIns"));
            var rgAllocCodes = $find(sender.get_id().replace("rntDeduction", "rgAllocationCodes"));
            var lblProcOpenValue = document.getElementById(sender.get_id().replace("rntDeduction", "lblProcOpenValue"));
            var lblProcOpenValueToCalc = document.getElementById(sender.get_id().replace("rntDeduction", "lblProcOpenValueToCalc"));
            var rntTest = $find(sender.get_id().replace("rntDeduction", "rntTest"));
            var addAllocAmt = 0;

            if (rntChargeAmt.get_value() != "")
                chargeAmt = rntChargeAmt.get_value();
            else
                chargeAmt = 0;

            if (rntDiscount.get_value() != "")
                Discount = rntDiscount.get_value();
            else
                Discount = 0;

            if (rntInsPaid.get_value() != "")
                InsPaid = rntInsPaid.get_value();
            else
                InsPaid = 0;

            if (rntCopay.get_value() != "")
                Copay = rntCopay.get_value();
            else
                Copay = 0;

            if (rntDeduction.get_value() != "")
                Deductibles = rntDeduction.get_value();
            else
                Deductibles = 0;

            if (rntCoIns.get_value() != "")
                CoIns = rntCoIns.get_value();
            else
                CoIns = 0;

            if (rgAllocCodes != null) {
                if (rgAllocCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgAllocCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgAllocCodes.get_masterTableView().get_dataItems()[i];
                        var amdRecClmDetID_Cell = row.get_cell("amdRecClmDetID");
                        var amdRecClmDetID_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amdRecClmDetID_Cell);
                        if (amdRecClmDetID_CellValue == "") {
                            var amount_Cell = row.get_cell("Amount");
                            var amount_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amount_Cell);
                            if (amount_CellValue == "")
                                addAllocAmt = parseFloat(addAllocAmt) + 0;
                            else
                                addAllocAmt = parseFloat(addAllocAmt) + parseFloat(amount_CellValue);
                        }
                    }
                }
            }

            procOpen = parseFloat(rntTest.get_value()) - (parseFloat(Discount) + parseFloat(InsPaid) + parseFloat(Copay) + parseFloat(Deductibles) + parseFloat(CoIns) + parseFloat(addAllocAmt));

            lblProcOpenValue.innerHTML = parseFloat(procOpen).toLocaleString('en-US');
            lblProcOpenValueToCalc.innerHTML = parseFloat(procOpen);

            var dlClaimDetails = document.getElementById(sender.get_id().split("dlClaimDetails")[0] + "dlClaimDetails");
            var lblClaimOpenAmtValue = document.getElementById(dlClaimDetails.id.replace("dlClaimDetails", "lblClaimOpenAmtValue"));

            var ClaimOpenAmt = 0;
            for (var i = 0; i < dlClaimDetails.rows.length; i++) {
                ClaimOpenAmt = parseFloat(ClaimOpenAmt) + parseFloat($telerik.findElement(dlClaimDetails.rows[i], "lblProcOpenValueToCalc").innerHTML);
            }

            lblClaimOpenAmtValue.innerHTML = parseFloat(ClaimOpenAmt).toLocaleString('en-US');

            if (lblClaimOpenAmtValue.innerHTML == 0)
                lblClaimOpenAmtValue.style.color = "green";
            else if (lblClaimOpenAmtValue.innerHTML > 0)
                lblClaimOpenAmtValue.style.color = "black";
            else if (lblClaimOpenAmtValue.innerHTML < 0)
                lblClaimOpenAmtValue.style.color = "red";


            if (lblProcOpenValue.innerHTML == 0)
                lblProcOpenValue.style.color = "green";
            else if (lblProcOpenValue.innerHTML > 0)
                lblProcOpenValue.style.color = "black";
            else if (lblProcOpenValue.innerHTML < 0)
                lblProcOpenValue.style.color = "red";

        }

        function rntCoIns_OnBlur(sender, args) {
            if (sender.get_value().toString() == "")
                sender.set_value(0);

            var chargeAmt, Discount, InsPaid, Copay, Deductibles, CoIns, procOpen;

            var rntChargeAmt = $find(sender.get_id().replace("rntCoIns", "rntChargeAmt"));
            var rntDiscount = $find(sender.get_id().replace("rntCoIns", "rntDiscount"));
            var rntInsPaid = $find(sender.get_id().replace("rntCoIns", "rntInsPaid"));
            var rntCopay = $find(sender.get_id().replace("rntCoIns", "rntCopay"));
            var rntDeduction = $find(sender.get_id().replace("rntCoIns", "rntDeduction"));
            var rntCoIns = $find(sender.get_id().replace("rntCoIns", "rntCoIns"));
            var rgAllocCodes = $find(sender.get_id().replace("rntCoIns", "rgAllocationCodes"));
            var lblProcOpenValue = document.getElementById(sender.get_id().replace("rntCoIns", "lblProcOpenValue"));
            var lblProcOpenValueToCalc = document.getElementById(sender.get_id().replace("rntCoIns", "lblProcOpenValueToCalc"));
            var rntTest = $find(sender.get_id().replace("rntCoIns", "rntTest"));
            var addAllocAmt = 0;

            if (rntChargeAmt.get_value() != "")
                chargeAmt = rntChargeAmt.get_value();
            else
                chargeAmt = 0;

            if (rntDiscount.get_value() != "")
                Discount = rntDiscount.get_value();
            else
                Discount = 0;

            if (rntInsPaid.get_value() != "")
                InsPaid = rntInsPaid.get_value();
            else
                InsPaid = 0;

            if (rntCopay.get_value() != "")
                Copay = rntCopay.get_value();
            else
                Copay = 0;

            if (rntDeduction.get_value() != "")
                Deductibles = rntDeduction.get_value();
            else
                Deductibles = 0;

            if (rntCoIns.get_value() != "")
                CoIns = rntCoIns.get_value();
            else
                CoIns = 0;

            if (rgAllocCodes != null) {
                if (rgAllocCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgAllocCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgAllocCodes.get_masterTableView().get_dataItems()[i];
                        var amdRecClmDetID_Cell = row.get_cell("amdRecClmDetID");
                        var amdRecClmDetID_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amdRecClmDetID_Cell);
                        if (amdRecClmDetID_CellValue == "") {
                            var amount_Cell = row.get_cell("Amount");
                            var amount_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amount_Cell);
                            if (amount_CellValue == "")
                                addAllocAmt = parseFloat(addAllocAmt) + 0;
                            else
                                addAllocAmt = parseFloat(addAllocAmt) + parseFloat(amount_CellValue);
                        }
                    }
                }
            }

            procOpen = parseFloat(rntTest.get_value()) - (parseFloat(Discount) + parseFloat(InsPaid) + parseFloat(Copay) + parseFloat(Deductibles) + parseFloat(CoIns) + parseFloat(addAllocAmt));

            lblProcOpenValue.innerHTML = parseFloat(procOpen).toLocaleString('en-US');
            lblProcOpenValueToCalc.innerHTML = parseFloat(procOpen);

            var dlClaimDetails = document.getElementById(sender.get_id().split("dlClaimDetails")[0] + "dlClaimDetails");
            var lblClaimOpenAmtValue = document.getElementById(dlClaimDetails.id.replace("dlClaimDetails", "lblClaimOpenAmtValue"));

            var ClaimOpenAmt = 0;
            for (var i = 0; i < dlClaimDetails.rows.length; i++) {
                ClaimOpenAmt = parseFloat(ClaimOpenAmt) + parseFloat($telerik.findElement(dlClaimDetails.rows[i], "lblProcOpenValueToCalc").innerHTML);
            }

            lblClaimOpenAmtValue.innerHTML = parseFloat(ClaimOpenAmt).toLocaleString('en-US');

            if (lblClaimOpenAmtValue.innerHTML == 0)
                lblClaimOpenAmtValue.style.color = "green";
            else if (lblClaimOpenAmtValue.innerHTML > 0)
                lblClaimOpenAmtValue.style.color = "black";
            else if (lblClaimOpenAmtValue.innerHTML < 0)
                lblClaimOpenAmtValue.style.color = "red";


            if (lblProcOpenValue.innerHTML == 0)
                lblProcOpenValue.style.color = "green";
            else if (lblProcOpenValue.innerHTML > 0)
                lblProcOpenValue.style.color = "black";
            else if (lblProcOpenValue.innerHTML < 0)
                lblProcOpenValue.style.color = "red";

        }

        function rntAmount_OnBlur(sender, args) {
            if (sender.get_value().toString() == "")
                sender.set_value(0);

            var chargeAmt, Discount, InsPaid, Copay, Deductibles, CoIns, procOpen;

            var rntChargeAmt = $find(sender.get_parent().get_id().split("rgAllocationCodes")[0] + "rntChargeAmt");
            var rntDiscount = $find(sender.get_parent().get_id().split("rgAllocationCodes")[0] + "rntDiscount");
            var rntInsPaid = $find(sender.get_parent().get_id().split("rgAllocationCodes")[0] + "rntInsPaid");
            var rntCopay = $find(sender.get_parent().get_id().split("rgAllocationCodes")[0] + "rntCopay");
            var rntDeduction = $find(sender.get_parent().get_id().split("rgAllocationCodes")[0] + "rntDeduction");
            var rntCoIns = $find(sender.get_parent().get_id().split("rgAllocationCodes")[0] + "rntCoIns");
            var rgAllocCodes = $find(sender.get_parent().get_parent().get_parent().get_id());
            var lblProcOpenValue = document.getElementById(sender.get_parent().get_id().split("rgAllocationCodes")[0] + "lblProcOpenValue");
            var lblProcOpenValueToCalc = document.getElementById(sender.get_parent().get_id().split("rgAllocationCodes")[0] + "lblProcOpenValueToCalc");
            var rntTest = $find(sender.get_parent().get_id().split("rgAllocationCodes")[0] + "rntTest");
            var addAllocAmt = 0;

            if (rntChargeAmt.get_value() != "")
                chargeAmt = rntChargeAmt.get_value();
            else
                chargeAmt = 0;

            if (rntDiscount.get_value() != "")
                Discount = rntDiscount.get_value();
            else
                Discount = 0;

            if (rntInsPaid.get_value() != "")
                InsPaid = rntInsPaid.get_value();
            else
                InsPaid = 0;

            if (rntCopay.get_value() != "")
                Copay = rntCopay.get_value();
            else
                Copay = 0;

            if (rntDeduction.get_value() != "")
                Deductibles = rntDeduction.get_value();
            else
                Deductibles = 0;

            if (rntCoIns.get_value() != "")
                CoIns = rntCoIns.get_value();
            else
                CoIns = 0;


            if (rgAllocCodes != null) {
                if (rgAllocCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgAllocCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgAllocCodes.get_masterTableView().get_dataItems()[i];
                        var amdRecClmDetID_Cell = row.get_cell("amdRecClmDetID");
                        var amdRecClmDetID_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amdRecClmDetID_Cell);
                        if (amdRecClmDetID_CellValue == "") {
                            var amount_Cell = row.get_cell("Amount");
                            var amount_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amount_Cell);

                            if (i == 0) {
                                if (sender.get_value() == "")
                                    addAllocAmt = parseFloat(addAllocAmt) + 0;
                                else
                                    addAllocAmt = parseFloat(addAllocAmt) + parseFloat(sender.get_value());
                            }
                            else {
                                if (amount_CellValue == "")
                                    addAllocAmt = parseFloat(addAllocAmt) + 0;
                                else
                                    addAllocAmt = parseFloat(addAllocAmt) + parseFloat(amount_CellValue);
                            }
                        }
                    }
                }
            }

            procOpen = parseFloat(rntTest.get_value()) - (parseFloat(Discount) + parseFloat(InsPaid) + parseFloat(Copay) + parseFloat(Deductibles) + parseFloat(CoIns) + parseFloat(addAllocAmt));

            lblProcOpenValue.innerHTML = parseFloat(procOpen).toLocaleString('en-US');
            lblProcOpenValueToCalc.innerHTML = parseFloat(procOpen);

            var dlClaimDetails = document.getElementById(sender.get_id().split("dlClaimDetails")[0] + "dlClaimDetails");
            var lblClaimOpenAmtValue = document.getElementById(dlClaimDetails.id.replace("dlClaimDetails", "lblClaimOpenAmtValue"));

            var ClaimOpenAmt = 0;
            for (var i = 0; i < dlClaimDetails.rows.length; i++) {
                ClaimOpenAmt = parseFloat(ClaimOpenAmt) + parseFloat($telerik.findElement(dlClaimDetails.rows[i], "lblProcOpenValueToCalc").innerHTML);
            }

            lblClaimOpenAmtValue.innerHTML = parseFloat(ClaimOpenAmt).toLocaleString('en-US');

            if (lblClaimOpenAmtValue.innerHTML == 0)
                lblClaimOpenAmtValue.style.color = "green";
            else if (lblClaimOpenAmtValue.innerHTML > 0)
                lblClaimOpenAmtValue.style.color = "black";
            else if (lblClaimOpenAmtValue.innerHTML < 0)
                lblClaimOpenAmtValue.style.color = "red";


            if (lblProcOpenValue.innerHTML == 0)
                lblProcOpenValue.style.color = "green";
            else if (lblProcOpenValue.innerHTML > 0)
                lblProcOpenValue.style.color = "black";
            else if (lblProcOpenValue.innerHTML < 0)
                lblProcOpenValue.style.color = "red";

        }


        function rbSave_OnClientClicked(sender, args) {
            if (Page_ClientValidate("vgPosting") == false) {
                Page_BlockSubmit = false;
                return false;
            }

            var allocXML = "<allocations>"
            var allocCode, alloctype, allocAmt, allocMemo;
            var dlClaimDetails = document.getElementById(sender.get_id().replace("rbSave", "dlClaimDetails"));
            var payerCtrlNum = $find(sender.get_id().replace("rbSave", "rtbPayerCtrlNum")).get_value();

            if (rgExcessAmount != null) {
                if (rgExcessAmount.get_masterTableView().get_dataItems().length != 0) {
                    allocXML = allocXML + "<excess_pymts>"
                    for (var i = 0; i < rgExcessAmount.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgExcessAmount.get_masterTableView().get_dataItems()[i];
                        var AmdClmExcPymtID_Cell = row.get_cell("AmdClmExcPymtID");
                        var AmdClmExcPymtID_CellValue = rgExcessAmount.get_batchEditingManager().getCellValue(AmdClmExcPymtID_Cell);
                        if (AmdClmExcPymtID_CellValue == "") {
                            var ExcAmount_Cell = row.get_cell("ExcessAmount");
                            var ExcAmount_CellValue = rgExcessAmount.get_batchEditingManager().getCellValue(ExcAmount_Cell);
                            var ExcMemo_Cell = row.get_cell("ExcMemo");
                            var ExcMemo_CellValue = rgExcessAmount.get_batchEditingManager().getCellValue(ExcMemo_Cell);

                            if (ExcAmount_CellValue != 0 && ExcAmount_CellValue != "") {
                                allocXML = allocXML + "<excess_pymt>"
                                allocXML = allocXML + "<amd_clm_hdr_id>" + document.getElementById("<%= hfClmHdrID.ClientID %>").value + "</amd_clm_hdr_id>"
                                allocXML = allocXML + "<excess_amt>" + ExcAmount_CellValue + "</excess_amt>"
                                if (ExcMemo_CellValue != "")
                                    allocXML = allocXML + "<memo>" + ExcMemo_CellValue + "</memo>"
                                allocXML = allocXML + "</excess_pymt>"
                            }
                        }
                    }
                    allocXML = allocXML + "</excess_pymts>"
                }
            }

            if (dlClaimDetails.rows.length != 0) {

                for (var i = 0; i < dlClaimDetails.rows.length; i++) {
                    var hfProcOpenValue = $telerik.findElement(dlClaimDetails.rows[i], "hfProcOpenValue");
                    if (hfProcOpenValue.value != "0") {

                        var rgAllocationCodes = $telerik.findControl(dlClaimDetails.rows[i], "rgAllocationCodes");
                        var ClaimDetID = $telerik.findElement(dlClaimDetails.rows[i], "hfClaimDetID").value;
                        var allowedAmt = $telerik.findControl(dlClaimDetails.rows[i], "rntAllwdAmt").get_value();
                        var provDiscount = $telerik.findControl(dlClaimDetails.rows[i], "rntDiscount").get_value();
                        var InsPaid = $telerik.findControl(dlClaimDetails.rows[i], "rntInsPaid").get_value();
                        var Copay = $telerik.findControl(dlClaimDetails.rows[i], "rntCopay").get_value();
                        var Deductibles = $telerik.findControl(dlClaimDetails.rows[i], "rntDeduction").get_value();
                        var CoIns = $telerik.findControl(dlClaimDetails.rows[i], "rntCoIns").get_value();

                        var InsPaidMemo = $telerik.findElement(dlClaimDetails.rows[i], "hfInsPaidMemo").value;
                        var CopayMemo = $telerik.findElement(dlClaimDetails.rows[i], "hfCopayMemo").value;
                        var DedMemo = $telerik.findElement(dlClaimDetails.rows[i], "hfDeductionMemo").value;
                        var CoInsMemo = $telerik.findElement(dlClaimDetails.rows[i], "hfCoInsMemo").value;

                        if (allowedAmt.toString() != "") {
                            allocXML = allocXML + "<allocation>"
                            allocXML = allocXML + "<amd_clm_det_id>" + ClaimDetID + "</amd_clm_det_id>"
                            allocXML = allocXML + "<allocation_type>ALLOWED</allocation_type>"
                            allocXML = allocXML + "<allocation_code>ALLOW</allocation_code>"
                            allocXML = allocXML + "<amount>" + allowedAmt + "</amount>"
                            allocXML = allocXML + "</allocation>"
                        }

                        if (provDiscount.toString() != "") {
                            allocXML = allocXML + "<allocation>"
                            allocXML = allocXML + "<amd_clm_det_id>" + ClaimDetID + "</amd_clm_det_id>"
                            allocXML = allocXML + "<allocation_type>WRITEOFF</allocation_type>"
                            allocXML = allocXML + "<allocation_code>45</allocation_code>"
                            allocXML = allocXML + "<amount>" + provDiscount + "</amount>"
                            allocXML = allocXML + "</allocation>"
                        }

                        if (InsPaid.toString() != "") {
                            allocXML = allocXML + "<allocation>"
                            allocXML = allocXML + "<amd_clm_det_id>" + ClaimDetID + "</amd_clm_det_id>"
                            allocXML = allocXML + "<allocation_type>PAYMENT</allocation_type>"
                            allocXML = allocXML + "<allocation_code>PI</allocation_code>"
                            allocXML = allocXML + "<amount>" + InsPaid + "</amount>"
                            allocXML = allocXML + "<memo>" + InsPaidMemo + "</memo>"
                            allocXML = allocXML + "</allocation>"
                        }

                        if (Copay.toString() != "") {
                            allocXML = allocXML + "<allocation>"
                            allocXML = allocXML + "<amd_clm_det_id>" + ClaimDetID + "</amd_clm_det_id>"
                            allocXML = allocXML + "<allocation_type>WRITEOFF</allocation_type>"
                            allocXML = allocXML + "<allocation_code>3</allocation_code>"
                            allocXML = allocXML + "<amount>" + Copay + "</amount>"
                            allocXML = allocXML + "<memo>" + CopayMemo + "</memo>"
                            allocXML = allocXML + "</allocation>"
                        }

                        if (Deductibles.toString() != "") {
                            allocXML = allocXML + "<allocation>"
                            allocXML = allocXML + "<amd_clm_det_id>" + ClaimDetID + "</amd_clm_det_id>"
                            allocXML = allocXML + "<allocation_type>WRITEOFF</allocation_type>"
                            allocXML = allocXML + "<allocation_code>1</allocation_code>"
                            allocXML = allocXML + "<amount>" + Deductibles + "</amount>"
                            allocXML = allocXML + "<memo>" + DedMemo + "</memo>"
                            allocXML = allocXML + "</allocation>"
                        }

                        if (CoIns.toString() != "") {
                            allocXML = allocXML + "<allocation>"
                            allocXML = allocXML + "<amd_clm_det_id>" + ClaimDetID + "</amd_clm_det_id>"
                            allocXML = allocXML + "<allocation_type>WRITEOFF</allocation_type>"
                            allocXML = allocXML + "<allocation_code>2</allocation_code>"
                            allocXML = allocXML + "<amount>" + CoIns + "</amount>"
                            allocXML = allocXML + "<memo>" + CoInsMemo + "</memo>"
                            allocXML = allocXML + "</allocation>"
                        }


                        if (rgAllocationCodes != null) {
                            if (rgAllocationCodes.get_batchEditingManager() != undefined) {
                                if (rgAllocationCodes.get_masterTableView().get_dataItems().length != 0) {
                                    if (rgAllocationCodes.get_batchEditingManager().hasChanges(rgAllocationCodes.get_masterTableView())) {
                                        var extractChanges = rgAllocationCodes.get_batchEditingManager()._extractChangesString(rgAllocationCodes.get_masterTableView());
                                        var Rows = extractChanges.split(";.;");

                                        for (var row = 0; row < Rows.length - 1; row++) {
                                            var Columns = Rows[row].split(",.,");
                                            for (var col = 0; col < Columns.length; col++) {
                                                if (Columns[col] == "AllocCode") {
                                                    allocCode = Columns[col + 1];
                                                }
                                                if (Columns[col] == "AllocType") {
                                                    alloctype = Columns[col + 1];
                                                }
                                                if (Columns[col] == "Amount") {
                                                    allocAmt = Columns[col + 1];
                                                }
                                                if (Columns[col] == "Memo") {
                                                    allocMemo = Columns[col + 1];
                                                }
                                            }

                                            allocXML = allocXML + "<allocation>"
                                            allocXML = allocXML + "<amd_clm_det_id>" + ClaimDetID + "</amd_clm_det_id>"
                                            allocXML = allocXML + "<allocation_type>" + alloctype + "</allocation_type>"
                                            allocXML = allocXML + "<allocation_code>" + allocCode + "</allocation_code>"
                                            allocXML = allocXML + "<amount>" + allocAmt + "</amount>"
                                            allocXML = allocXML + "<memo>" + allocMemo + "</memo>"
                                            allocXML = allocXML + "</allocation>"
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            allocXML = allocXML + "</allocations>";
            $find("<%= ralpChargePost.ClientID %>").show("<%= tblChargePost.ClientID %>");
            wsPMSystem.ManageAllocCodes(document.getElementById("<%= hfReceiptID.ClientID %>").value, allocXML, document.getElementById("<%= hfClmHdrID.ClientID %>").value, payerCtrlNum, ManageAllocCodesSuccess, ManageAllocCodesFailure);
            return false;
        }

        function ManageAllocCodesSuccess(result) {
            if (result != "SUCCESS") {
                alert(result);
            } else {
            }
            document.getElementById("<%= hfSaveFlag.ClientID %>").value = "Y";
            $find("<%= ralpChargePost.ClientID %>").hide("<%= tblChargePost.ClientID %>");
            document.getElementById("<%= btnRebindNotPostedClaims.ClientID %>").click();
        }

        function ManageAllocCodesFailure(result) {
            alert(result.get_message());
            $find("<%= ralpChargePost.ClientID %>").hide("<%= tblChargePost.ClientID %>");
        }

        // Bind Journal Grid - Begin
        function lnkJournal_OnClientClick(sender) {
            if (sender.innerHTML == "Journal") {
                sender.innerHTML = "Hide Journal";
                rgNotPostedJournal = $find(sender.id.replace("lnkJournal", "rgNotPostedJournal"));
                $find(rgNotPostedJournal.get_id()).get_element().style.display = "";
                ClaimDetID = document.getElementById(sender.id.replace("lnkJournal", "hfClaimDetID")).value;
                BindJournalGrid(ClaimDetID);
            } else {
                sender.innerHTML = "Journal";
                rgNotPostedJournal = $find(sender.id.replace("lnkJournal", "rgNotPostedJournal"));
                EmptyJournalGrid();
                $find(rgNotPostedJournal.get_id()).get_element().style.display = "none";
                rgNotPostedClaims_OnGridCreated($find("<%= rgNotPostedClaims.ClientID %>"), '');
            }
            return false;
        }

        function BindJournalGrid() {
            $find("<%= ralpChargePost.ClientID %>").show(rgNotPostedJournal.get_id());
            wsPMSystem.GetJournalList(ClaimDetID, GetJournalSuccess, GetJournalFailure);
            return false;
        }

        function GetJournalSuccess(journalList) {
            var masterTableView = rgNotPostedJournal.get_masterTableView();
            if (journalList.length > 0) {
                if (journalList[0].ErrMsg == "SUCCESS") {
                    masterTableView.set_dataSource(journalList);
                    masterTableView.dataBind();
                }
                else {
                    alert(journalList[0].ErrMsg);
                }
            }
            else {
                EmptyJournalGrid();
            }
            rgNotPostedJournal_OnGridCreated($find(rgNotPostedJournal.get_id()), '');
            $find("<%= ralpChargePost.ClientID %>").hide(rgNotPostedJournal.get_id());
            return false;
        }

        function GetJournalFailure(result) {
            alert(result.get_message());
        }

        function EmptyJournalGrid() {
            $find(rgNotPostedJournal.get_id()).get_masterTableView().set_dataSource(new Array());
            $find(rgNotPostedJournal.get_id()).get_masterTableView().dataBind();
        }

        function rgNotPostedJournal_OnGridCreated(sender, args) {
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


            var JournalGridHt = browserWinHeight * 0.25;
            var JournalScrollArea = sender.GridDataDiv;
            var JournaldataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (JournalScrollArea != null) {
                if (JournalGridHt > JournaldataHeight) {
                    JournalScrollArea.style.height = JournaldataHeight + 20 + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    JournalScrollArea.style.height = JournalGridHt + "px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                rgNotPostedClaims_OnGridCreated($find("<%= rgNotPostedClaims.ClientID %>"), '');
            }
        }

        function rgNotPostedJournal_OnRowDataBound(sender, args) {
            if (args.get_item().get_cell("ShowVoidBtn").innerHTML == "SHOW") {
                args.get_item().get_cell("Void").getElementsByTagName('input')[0].style.display = "";
                args.get_item().get_cell("Void").getElementsByTagName('input')[0].title = "Void this post";
                args.get_item().get_cell("Void").getElementsByTagName('input')[0].style.width = "50px";
                args.get_item().get_cell("Void").getElementsByTagName('input')[0].style.height = "15px";
            } else {
                args.get_item().get_cell("Void").getElementsByTagName('input')[0].style.display = "none";
            }
        }

        function rgNotPostedJournal_OnCommand(sender, args) {
            document.getElementById("<%= hfAmdRecClmDetIDAlocCode.clientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_cell("AmdRecClmDetID").innerHTML + "|" + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_cell("AllocCode").innerHTML;
            document.getElementById("<%= lblUnpostedClaimValue.clientID %>").innerHTML = document.getElementById("<%= hfClmHdrID.ClientID  %>").value;
            document.getElementById("<%= lblUnPostedStuNameValue.clientID %>").innerHTML = document.getElementById("<%= hfNotPostedStuName.ClientID  %>").value;
            document.getElementById("<%= lblUnPostedAllocCodeValue.clientID %>").innerHTML = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_cell("AllocCode").innerHTML;
            document.getElementById("<%= lblUnPostedAllocNumValue.clientID %>").innerHTML = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_cell("AmdRecClmDetID").innerHTML;
            document.getElementById("<%= lblUnPostedProcCodeValue.clientID %>").innerHTML = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_cell("ProcCode").innerHTML;
            $find("<%= rtbUnPostedNotes.ClientID %>").set_value("");
            $find("<%= rwUnPostedVoid.ClientID %>").show();
            args.set_cancel(true);
        }

        function rbUnPostedOK_OnClientClicked(sender, args) {
            if ($find("<%= rtbUnPostedNotes.ClientID %>").get_value() != "") {
                $find("<%= rwUnPostedVoid.ClientID %>").close();
                document.getElementById("<%= btnUnpostedVoid.ClientID %>").click();
            }
            else {
                alert("Please enter Notes");
            }
        }

        function rbUnPostedCancel_OnClientClicked(sender, args) {
            $find("<%= rtbUnPostedNotes.ClientID %>").set_value("");
            $find("<%= rwUnPostedVoid.ClientID %>").close();
        }
        // Bind Journal Grid - End

        // Bind Allocation code for Not Posted claims - Begin
        function lnkAddAllocationCodes_OnClientClick(sender) {
            if (sender.innerHTML == "Allocation Codes") {
                sender.innerHTML = "Hide Allocation Codes";
                rgAllocationCodes = $find(sender.id.replace("lnkAddAllocationCodes", "rgAllocationCodes"));
                $find(rgAllocationCodes.get_id()).get_element().style.display = "";
                ClaimDetID = document.getElementById(sender.id.replace("lnkAddAllocationCodes", "hfClaimDetID")).value;

                EmptyAllocGrid();
                rgAllocationCodes_OnGridCreated($find(rgAllocationCodes.get_id()), '');
                $find("<%= ralpChargePost.ClientID %>").hide(rgAllocationCodes.get_id());
            } else {
                if (rgAllocationCodes.get_batchEditingManager().hasChanges(rgAllocationCodes.get_masterTableView())) {
                    alert("There are unsaved changes. Please save or cancel the changes.");
                } else {
                    sender.innerHTML = "Allocation Codes";
                    rgAllocationCodes = $find(sender.id.replace("lnkAddAllocationCodes", "rgAllocationCodes"));
                    EmptyAllocGrid();
                    $find(rgAllocationCodes.get_id()).get_element().style.display = "none";
                    rgNotPostedClaims_OnGridCreated($find("<%= rgNotPostedClaims.ClientID %>"), '');
                }
            }
            return false;
        }

        function EmptyAllocGrid() {
            if ($find(rgAllocationCodes.get_id()).get_masterTableView() != null) {
                $find(rgAllocationCodes.get_id()).get_masterTableView().set_dataSource(new Array());
                $find(rgAllocationCodes.get_id()).get_masterTableView().dataBind();
            }
        }

        function rgAllocationCodes_OnGridCreated(sender, args) {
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

            var AllocCodeGridHt = browserWinHeight * 0.1;
            var AllocCodecrollArea = sender.GridDataDiv;

            if ($find(sender.get_id()).get_masterTableView() != null)
                var AllocCodedataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (AllocCodecrollArea != null) {
                if (AllocCodeGridHt > AllocCodedataHeight) {
                    AllocCodecrollArea.style.height = AllocCodedataHeight + 20 + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    AllocCodecrollArea.style.height = AllocCodeGridHt + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                rgNotPostedClaims_OnGridCreated($find("<%= rgNotPostedClaims.ClientID %>"), '');
            }
        }

        function AllocInsert_Click(sender) {
            rgAllocationCodes = $find(sender.id.split("rgAllocationCodes")[0] + "rgAllocationCodes");
            grpUsgGridMode = "Insert";
            rgAllocationCodes.get_batchEditingManager().addNewRecord(rgAllocationCodes.get_masterTableView());
            return false;
        }

        function rgAllocationCodes_OnRowClick(sender, args) {
            if (args.get_itemIndexHierarchical() > -1)
                grpUsgGridMode = "Edit";
            else
                grpUsgGridMode = "Insert";
        }

        function CancelChanges_OnClientClick(sender) {
            rgAllocationCodes = $find(sender.id.split("rgAllocationCodes")[0] + "rgAllocationCodes");
            if (rgAllocationCodes.get_masterTableView() != null) {
                if (rgAllocationCodes != null) {
                    if (rgAllocationCodes.get_masterTableView().get_dataItems().length != 0) {

                        for (var i = rgAllocationCodes.get_masterTableView().get_dataItems().length - 1; i < rgAllocationCodes.get_masterTableView().get_dataItems().length; i--) {
                            if (rgAllocationCodes.get_masterTableView().get_dataItems().length != 0) {
                                var row = rgAllocationCodes.get_masterTableView().get_dataItems()[i];
                                var amdRecClmDetID_Cell = row.get_cell("amdRecClmDetID");
                                var Amount_cell = row.get_cell("Amount");
                                var amdRecClmDetID_CellValue = rgAllocationCodes.get_batchEditingManager().getCellValue(amdRecClmDetID_Cell);
                                var Amount_cellValue = rgAllocationCodes.get_batchEditingManager().getCellValue(Amount_cell);
                                if (amdRecClmDetID_CellValue == "") {
                                    rgAllocationCodes.get_masterTableView().deleteItem(row.get_element());
                                }
                            } else
                                break;
                        }

                        //Added by Balkis on 12-31-2015 - To calculate proc and claim open amount while cancel changes click

                        var chargeAmt, Discount, InsPaid, Copay, Deductibles, CoIns, procOpen;

                        var rntChargeAmt = $find(rgAllocationCodes.get_id().replace("rgAllocationCodes", "rntChargeAmt"));
                        var rntDiscount = $find(rgAllocationCodes.get_id().replace("rgAllocationCodes", "rntDiscount"));
                        var rntInsPaid = $find(rgAllocationCodes.get_id().replace("rgAllocationCodes", "rntInsPaid"));
                        var rntCopay = $find(rgAllocationCodes.get_id().replace("rgAllocationCodes", "rntCopay"));
                        var rntDeduction = $find(rgAllocationCodes.get_id().replace("rgAllocationCodes", "rntDeduction"));
                        var rntCoIns = $find(rgAllocationCodes.get_id().replace("rgAllocationCodes", "rntCoIns"));
                        var rgAllocCodes = rgAllocationCodes;
                        var lblProcOpenValue = document.getElementById(rgAllocationCodes.get_id().replace("rgAllocationCodes", "lblProcOpenValue"));
                        var lblProcOpenValueToCalc = document.getElementById(rgAllocationCodes.get_id().replace("rgAllocationCodes", "lblProcOpenValueToCalc"));
                        var rntTest = $find(rgAllocationCodes.get_id().replace("rgAllocationCodes", "rntTest"));
                        var addAllocAmt = 0;

                        if (rntChargeAmt.get_value() != "")
                            chargeAmt = rntChargeAmt.get_value();
                        else
                            chargeAmt = 0;

                        if (rntDiscount.get_value() != "")
                            Discount = rntDiscount.get_value();
                        else
                            Discount = 0;

                        if (rntInsPaid.get_value() != "")
                            InsPaid = rntInsPaid.get_value();
                        else
                            InsPaid = 0;

                        if (rntCopay.get_value() != "")
                            Copay = rntCopay.get_value();
                        else
                            Copay = 0;

                        if (rntDeduction.get_value() != "")
                            Deductibles = rntDeduction.get_value();
                        else
                            Deductibles = 0;

                        if (rntCoIns.get_value() != "")
                            CoIns = rntCoIns.get_value();
                        else
                            CoIns = 0;

                        if (rgAllocCodes != null) {
                            if (rgAllocCodes.get_masterTableView().get_dataItems().length != 0) {
                                for (var i = 0; i < rgAllocCodes.get_masterTableView().get_dataItems().length; i++) {
                                    var row = rgAllocCodes.get_masterTableView().get_dataItems()[i];
                                    var amdRecClmDetID_Cell = row.get_cell("amdRecClmDetID");
                                    var amdRecClmDetID_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amdRecClmDetID_Cell);
                                    if (amdRecClmDetID_CellValue == "") {
                                        var amount_Cell = row.get_cell("Amount");
                                        var amount_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amount_Cell);
                                        if (amount_CellValue == "")
                                            addAllocAmt = parseFloat(addAllocAmt) + 0;
                                        else
                                            addAllocAmt = parseFloat(addAllocAmt) + parseFloat(amount_CellValue);
                                    }
                                }
                            }
                        }

                        procOpen = parseFloat(rntTest.get_value()) - (parseFloat(Discount) + parseFloat(InsPaid) + parseFloat(Copay) + parseFloat(Deductibles) + parseFloat(CoIns) + parseFloat(addAllocAmt));

                        lblProcOpenValue.innerHTML = parseFloat(procOpen).toLocaleString('en-US');
                        lblProcOpenValueToCalc.innerHTML = parseFloat(procOpen);

                        var dlClaimDetails = document.getElementById(rgAllocationCodes.get_id().split("dlClaimDetails")[0] + "dlClaimDetails");
                        var lblClaimOpenAmtValue = document.getElementById(dlClaimDetails.id.replace("dlClaimDetails", "lblClaimOpenAmtValue"));

                        var ClaimOpenAmt = 0;
                        for (var i = 0; i < dlClaimDetails.rows.length; i++) {
                            ClaimOpenAmt = parseFloat(ClaimOpenAmt) + parseFloat($telerik.findElement(dlClaimDetails.rows[i], "lblProcOpenValueToCalc").innerHTML);
                        }

                        lblClaimOpenAmtValue.innerHTML = parseFloat(ClaimOpenAmt).toLocaleString('en-US');

                        if (lblClaimOpenAmtValue.innerHTML == 0)
                            lblClaimOpenAmtValue.style.color = "green";
                        else if (lblClaimOpenAmtValue.innerHTML > 0)
                            lblClaimOpenAmtValue.style.color = "black";
                        else if (lblClaimOpenAmtValue.innerHTML < 0)
                            lblClaimOpenAmtValue.style.color = "red";


                        if (lblProcOpenValue.innerHTML == 0)
                            lblProcOpenValue.style.color = "green";
                        else if (lblProcOpenValue.innerHTML > 0)
                            lblProcOpenValue.style.color = "black";
                        else if (lblProcOpenValue.innerHTML < 0)
                            lblProcOpenValue.style.color = "red";

                        ////////////////////////////////////////////////////////////////////////////////////////////////////
                    }
                }
            }

            EmptyAllocGrid();
            rgAllocationCodes_OnGridCreated($find(rgAllocationCodes.get_id()), '');
            $find("<%= ralpChargePost.ClientID %>").hide(rgAllocationCodes.get_id());
            return false;
        }

        function rgAllocationCodes_OnBatchEditOpening(sender, args) {
            if (grpUsgGridMode == "Edit") {
                args.set_cancel(true);
            }
            if (args.get_columnUniqueName() == "DocNum") {
                args.set_cancel(true);
            }
        }

        function rgAllocationCodes_OnBatchEditOpened(sender, args) {
            if (args.get_columnUniqueName() == "AllocCode") {
                rcbAllocCodes = $telerik.findElement(args.get_cell(), "rcbAllocCodes");
                if (rcbAllocCodes) {
                    if ($find(rcbAllocCodes.id).get_text() != "") {

                        var comboItem = $find(rcbAllocCodes.id).findItemByValue($find(rcbAllocCodes.id).get_text());
                        if (comboItem == null) {
                            var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                            comboItem.set_text($find(rcbAllocCodes.id).get_text());
                            comboItem.set_value($find(rcbAllocCodes.id).get_text());
                            $find(rcbAllocCodes.id).trackChanges();
                            $find(rcbAllocCodes.id).get_items().add(comboItem);
                            comboItem.select();
                            $find(rcbAllocCodes.id).commitChanges();
                        }
                        else {
                            comboItem.select();
                        }
                    }
                }

                if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                    for (var i = 0; i < $find(sender.get_id()).get_masterTableView().get_dataItems().length; i++) {
                        var allocrow = $find(sender.get_id()).get_masterTableView().get_dataItems()[i];
                        if (allocrow.get_itemIndexHierarchical().indexOf("-") != -1)
                            $find(sender.get_id()).get_masterTableView().getCellByColumnUniqueName(allocrow, "DeleteAllocCodes").style.visibility = "hidden";
                        else
                            break;
                    }
                }
            }

            if (args.get_columnUniqueName() == "Amount") {
                rntAmount = $telerik.findElement(args.get_cell(), "rntAmount");
                if ($find(rntAmount.id).get_value() == "")
                    $find(rntAmount.id).set_value(0);
                rgAllocationCodes_OnGridCreated($find(sender.get_id()), '');
            }
        }


        function rgAllocationCodes_OnBatchEditClosing(sender, args) {

            if (args.get_columnUniqueName() == "AllocCode") {
                rcbAllocCodes = $telerik.findElement(args.get_cell(), "rcbAllocCodes");
                if (rcbAllocCodes) {
                    if ($find(rcbAllocCodes.id).get_selectedItem() != null)
                        $find(rcbAllocCodes.id).get_selectedItem().get_attributes().setAttribute("allocType", undefined);
                }
            }

            if (args.get_columnUniqueName() == "AllocType") {
                lblEditAllocType = $telerik.findElement(args.get_cell(), "lblEditAllocType");
                if (lblEditAllocType) {
                    PreviousRowType = lblEditAllocType.innerHTML
                }
            }
        }

        function rgAllocationCodes_OnBatchEditClosed(sender, args) {
            if (args.get_columnUniqueName() == "AllocType") {
                lblEditAllocType = $telerik.findElement(args.get_cell(), "lblEditAllocType");
                if (lblEditAllocType) {
                    lblEditAllocType.innerHTML = PreviousRowType;
                }

                if (args.get_row().control.get_itemIndexHierarchical().indexOf("-") != -1) {
                    for (var i = 0; i < $find(sender.get_id()).get_masterTableView().get_dataItems().length; i++) {
                        var allocrow = $find(sender.get_id()).get_masterTableView().get_dataItems()[i];
                        if (allocrow.get_itemIndexHierarchical().indexOf("-") != -1)
                            $find(sender.get_id()).get_masterTableView().getCellByColumnUniqueName(allocrow, "DeleteAllocCodes").style.visibility = "";
                        else
                            break;
                    }
                }
            }

            if (args.get_columnUniqueName() == "Amount") {
                rgAllocationCodes_OnGridCreated($find(sender.get_id()), '');
            }
        }

        function rgAllocationCodes_OnRowDeleted(sender, args) {
            rgAllocationCodes_OnGridCreated($find(sender.get_id()), '');

            //Added by Balkis on 12-31-2015 - To calculate proc and claim open amount while deleting       
            var chargeAmt, Discount, InsPaid, Copay, Deductibles, CoIns, procOpen;

            var rntChargeAmt = $find(sender.get_id().replace("rgAllocationCodes", "rntChargeAmt"));
            var rntDiscount = $find(sender.get_id().replace("rgAllocationCodes", "rntDiscount"));
            var rntInsPaid = $find(sender.get_id().replace("rgAllocationCodes", "rntInsPaid"));
            var rntCopay = $find(sender.get_id().replace("rgAllocationCodes", "rntCopay"));
            var rntDeduction = $find(sender.get_id().replace("rgAllocationCodes", "rntDeduction"));
            var rntCoIns = $find(sender.get_id().replace("rgAllocationCodes", "rntCoIns"));
            var rgAllocCodes = sender;
            var lblProcOpenValue = document.getElementById(sender.get_id().replace("rgAllocationCodes", "lblProcOpenValue"));
            var lblProcOpenValueToCalc = document.getElementById(sender.get_id().replace("rgAllocationCodes", "lblProcOpenValueToCalc"));
            var rntTest = $find(sender.get_id().replace("rgAllocationCodes", "rntTest"));
            var addAllocAmt = 0;

            if (rntChargeAmt.get_value() != "")
                chargeAmt = rntChargeAmt.get_value();
            else
                chargeAmt = 0;

            if (rntDiscount.get_value() != "")
                Discount = rntDiscount.get_value();
            else
                Discount = 0;

            if (rntInsPaid.get_value() != "")
                InsPaid = rntInsPaid.get_value();
            else
                InsPaid = 0;

            if (rntCopay.get_value() != "")
                Copay = rntCopay.get_value();
            else
                Copay = 0;

            if (rntDeduction.get_value() != "")
                Deductibles = rntDeduction.get_value();
            else
                Deductibles = 0;

            if (rntCoIns.get_value() != "")
                CoIns = rntCoIns.get_value();
            else
                CoIns = 0;

            if (rgAllocCodes != null) {
                if (rgAllocCodes.get_masterTableView().get_dataItems().length != 0) {
                    for (var i = 0; i < rgAllocCodes.get_masterTableView().get_dataItems().length; i++) {
                        var row = rgAllocCodes.get_masterTableView().get_dataItems()[i];
                        var amdRecClmDetID_Cell = row.get_cell("amdRecClmDetID");
                        var amdRecClmDetID_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amdRecClmDetID_Cell);
                        if (amdRecClmDetID_CellValue == "") {
                            var amount_Cell = row.get_cell("Amount");
                            var amount_CellValue = rgAllocCodes.get_batchEditingManager().getCellValue(amount_Cell);
                            if (amount_CellValue == "")
                                addAllocAmt = parseFloat(addAllocAmt) + 0;
                            else
                                addAllocAmt = parseFloat(addAllocAmt) + parseFloat(amount_CellValue);
                        }
                    }
                }
            }

            procOpen = parseFloat(rntTest.get_value()) - (parseFloat(Discount) + parseFloat(InsPaid) + parseFloat(Copay) + parseFloat(Deductibles) + parseFloat(CoIns) + parseFloat(addAllocAmt));

            lblProcOpenValue.innerHTML = parseFloat(procOpen).toLocaleString('en-US');
            lblProcOpenValueToCalc.innerHTML = parseFloat(procOpen);

            var dlClaimDetails = document.getElementById(sender.get_id().split("dlClaimDetails")[0] + "dlClaimDetails");
            var lblClaimOpenAmtValue = document.getElementById(dlClaimDetails.id.replace("dlClaimDetails", "lblClaimOpenAmtValue"));

            var ClaimOpenAmt = 0;
            for (var i = 0; i < dlClaimDetails.rows.length; i++) {
                ClaimOpenAmt = parseFloat(ClaimOpenAmt) + parseFloat($telerik.findElement(dlClaimDetails.rows[i], "lblProcOpenValueToCalc").innerHTML);
            }

            lblClaimOpenAmtValue.innerHTML = parseFloat(ClaimOpenAmt).toLocaleString('en-US');

            if (lblClaimOpenAmtValue.innerHTML == 0)
                lblClaimOpenAmtValue.style.color = "green";
            else if (lblClaimOpenAmtValue.innerHTML > 0)
                lblClaimOpenAmtValue.style.color = "black";
            else if (lblClaimOpenAmtValue.innerHTML < 0)
                lblClaimOpenAmtValue.style.color = "red";


            if (lblProcOpenValue.innerHTML == 0)
                lblProcOpenValue.style.color = "green";
            else if (lblProcOpenValue.innerHTML > 0)
                lblProcOpenValue.style.color = "black";
            else if (lblProcOpenValue.innerHTML < 0)
                lblProcOpenValue.style.color = "red";

            ////////////////////////////////////////////////////////////////////////////////////////////////////
        }

        function rgAllocationCodes_OnRowDataBound(sender, args) {
            args.get_item().get_cell("AllocCode").title = args.get_dataItem()["AllocDesc"];
        }

        function rcbAllocCodes_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
        }

        function rcbAllocCodes_OnClientItemsRequested(sender, args) {

            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {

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
                            alert("Problem in getting Allocation Codes. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }

        function rcbAllocCodes_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
        }

        function rcbAllocCodes_OnClientSelectedIndexChanged(sender, args) {
            if (args.get_item() != null) {
                if (args.get_item().get_attributes().getAttribute("allocType") != undefined)
                    document.getElementById(sender.get_id().replace("AllocCode_rcbAllocCodes", "AllocType_lblEditAllocType")).innerHTML = args.get_item().get_attributes().getAttribute("allocType");
            }
        }
        // Bind Allocation code for Not Posted claims - End

        function rbPostReceipt_OnClientClicked(sender, args) {
            if (confirm("Are you sure you want to mark this receipt as 'Posted'?")) {
                if ($find("<%= rtsChargePost.ClientID %>").get_selectedIndex() == 1) {
                    if (document.getElementById("<%= hfOpenStudentWindowFlag.ClientID %>").value != "N") {

                        wsPMSystem.PostReceipt(document.getElementById("<%= hfReceiptID.ClientID %>").value, "",
                                 function PostReceiptSuccess(result) {
                                     if (result.split("|")[0] == "SUCCESS") {
                                         alert("Posted Successfully");
                                         ucPostReceiptAction("N", "");
                                     }
                                     else
                                         alert(result.split("|")[1]);
                                 },
                                  function PostReceiptFailure() {
                                      alert("Problem while posting a receipt. Please contact administrator");
                                  });
                    }
                }
                else if ($find("<%= rtsChargePost.ClientID %>").get_selectedIndex() == 3) {
                    wsPMSystem.PostReceipt(document.getElementById("<%= hfReceiptID.ClientID %>").value, "",
                                 function PostReceiptSuccess(result) {
                                     if (result.split("|")[0] == "SUCCESS") {
                                         alert("Posted Successfully");
                                         ucPostReceiptAction("N", "");
                                     }
                                     else
                                         alert(result.split("|")[1]);
                                 },
                                  function PostReceiptFailure() {
                                      alert("Problem while posting a receipt. Please contact administrator");
                                  });
                }
                else {
                    wsPMSystem.PostReceipt(document.getElementById("<%= hfReceiptID.ClientID %>").value, "",
                                 function PostReceiptSuccess(result) {
                                     if (result.split("|")[0] == "SUCCESS") {
                                         alert("Posted Successfully");
                                         ucPostReceiptAction("N", "");
                                     }
                                     else
                                         alert(result.split("|")[1]);
                                 },
                                  function PostReceiptFailure() {
                                      alert("Problem while posting a receipt. Please contact administrator");
                                  });
                }
                return false;
            }
        }

        function rgNotPostedClaims_OnGridCreated(sender, args) {
            var UnpostbrowserWinWidth;
            var UnpostbrowserWinHeight;

            if (typeof (window.innerWidth) == 'number') {
                //Non-IE  
                UnpostbrowserWinWidth = window.innerWidth;
                UnpostbrowserWinHeight = window.innerHeight;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'        
                UnpostbrowserWinWidth = document.documentElement.clientWidth;
                UnpostbrowserWinHeight = document.documentElement.clientHeight;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible 
                UnpostbrowserWinWidth = document.body.clientWidth;
                UnpostbrowserWinHeight = document.body.clientHeight;
            }

            document.getElementById("<%=hfUnpostBrowserWinWidth.ClientID %>").value = UnpostbrowserWinWidth;

            if (document.getElementById("<%= hfUnPostFiltering.ClientID %>").value == "No")
                var rgNotPostedClaimsGridHt = (UnpostbrowserWinHeight * 0.7) - 70;
            else
                var rgNotPostedClaimsGridHt = (UnpostbrowserWinHeight * 0.6) - 70;

            if (sender != null)
                rgNotPostedClaimsScrollArea = sender.GridDataDiv;

            if (sender != null)
                rgNotPostedClaimsdataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (rgNotPostedClaimsScrollArea != null) {

                if (rgNotPostedClaimsGridHt > rgNotPostedClaimsdataHeight) {
                    rgNotPostedClaimsScrollArea.style.height = rgNotPostedClaimsdataHeight + "px";
                    if (sender != null) {
                        rgNotPostedClaimsHeaderDiv = $find(sender.get_id()).GridHeaderDiv;
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    } else {
                        rgNotPostedClaimsHeaderDiv.style.marginRight = "0px";
                    }
                }
                else {
                    rgNotPostedClaimsScrollArea.style.height = rgNotPostedClaimsGridHt + "px";

                    if (sender != null) {
                        rgNotPostedClaimsHeaderDiv = $find(sender.get_id()).GridHeaderDiv;
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    } else {
                        rgNotPostedClaimsHeaderDiv.style.marginRight = "0px";
                    }
                }
            }

        }


        function ExpandColumn_OnClientClick(sender, itemIndex, ClaimID) {
            if ($find("rwChargePosting_C_ucChargePost_rgNotPostedClaims").get_masterTableView().get_dataItems()[itemIndex].get_expanded() == false) {
                wsPMSystem.CheckCarrier(ClaimID, document.getElementById("<%= hfValPMInsCarID.ClientID %>").value, document.getElementById("<%= hfValInsCarID.ClientID %>").value
            , function CheckCarrierSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    if (result.split("|")[1] != "") {
                        if (!confirm("The claim's (Claim # " + result.split("|")[1] + ") insurance carrier does not match with the receipt's ( Check # " + document.getElementById("<%= lblChkNumValue.ClientID %>").innerHTML + " - " + document.getElementById("<%= hfRcptCarName.ClientID %>").value + ") insurance carrier. \n Are you sure you want to continue?"))
                            return false;
                        else {
                            document.getElementById("<%= hfExpCollap.ClientID %>").value = "Expand";
                            var masterTable = $find("<%= rgNotPostedClaims.ClientID %>").get_masterTableView();
                            document.getElementById("<%= hfExpClaimIndex.ClientID %>").value = itemIndex;
                            masterTable.fireCommand("ExpandCollapseCommandName", itemIndex);
                        }
                    } else {
                        document.getElementById("<%= hfExpCollap.ClientID %>").value = "Expand";
                        var masterTable = $find("<%= rgNotPostedClaims.ClientID %>").get_masterTableView();
                        document.getElementById("<%= hfExpClaimIndex.ClientID %>").value = itemIndex;
                        masterTable.fireCommand("ExpandCollapseCommandName", itemIndex);
                    }
                }
                else {
                    alert(result.split("|")[1]);
                }
            }
            , function CheckCarrierFailure(result) {
                alert(result.get_message());
            })
            }
            else {
                document.getElementById("<%= hfExpCollap.ClientID %>").value = "Collapse";
                var masterTable = $find("<%= rgNotPostedClaims.ClientID %>").get_masterTableView();
                document.getElementById("<%= hfExpClaimIndex.ClientID %>").value = itemIndex;
                masterTable.fireCommand("ExpandCollapseCommandName", itemIndex);
            }
        }    
      
    </script>
</telerik:RadScriptBlock>
<table id="tblChargePost" runat="server" width="100%" style="table-layout: fixed;">
    <tr>
        <td>
            <table>
                <tr>
                    <td>
                        <asp:Label ID="lblChkNum" runat="server" Text="Check #: "></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblChkNumValue" runat="server" Width="100px" SkinID="custom"></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date: "></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblBatchDateValue" runat="server" Width="100px" SkinID="custom"></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblAmount" runat="server" Text="Amount: "></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblRcptAmountValue" runat="server" Width="100px" SkinID="custom"></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblPostedAmt" runat="server" Text="Posted: "></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblRcptPostedAmt" runat="server" Width="100px" SkinID="custom"></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblOpen" runat="server" Text="Open: "></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblRcptOpenAmt" runat="server" Width="100px" SkinID="custom"></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblAMDPosted" runat="server" Text="AMD: " Visible="false"></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblAMDPostedAmt" runat="server" Width="100px" SkinID="custom" Visible="false"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadButton ID="rbPostReceipt" runat="server" OnClientClicked="rbPostReceipt_OnClientClicked"
                            AutoPostBack="false" Text="Mark as Posted" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                    <td>
                        <telerik:RadButton ID="rbViewERA" runat="server" OnClientClicked="rbViewERA_OnClientClicked"
                            AutoPostBack="false" Text="Preview ERA" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadTabStrip ID="rtsChargePost" runat="server" MultiPageID="rmpChargePost">
                <Tabs>
                    <telerik:RadTab Text="Post ERA Claims" PageViewID="rpvPostERA" PostBack="true" Value="UnpostERA">
                    </telerik:RadTab>
                    <telerik:RadTab Text="Unposted Claims" PageViewID="rpvNotPostedClaims" Value="UnpostClaims"
                        PostBack="true">
                    </telerik:RadTab>
                    <telerik:RadTab Text="Posted Claims" PageViewID="rpvPostedClaims" PostBack="true"
                        Value="PostedClaims">
                    </telerik:RadTab>
                    <telerik:RadTab Text="Reverse Claims" PageViewID="rpvReverseClaims" PostBack="true"
                        Value="ReverseClaims">
                    </telerik:RadTab>
                </Tabs>
            </telerik:RadTabStrip>
            <telerik:RadMultiPage ID="rmpChargePost" runat="server" SelectedIndex="0">
                <telerik:RadPageView ID="rpvNotPostedClaims" runat="server">
                    <table id="tblNotPostedClaims" runat="server" width="100%">
                        <tr>
                            <td align="center">
                                <table>
                                    <tr>
                                        <td style="width: 50px; white-space: nowrap;">
                                            <asp:Label ID="lblClaims" runat="server" Text="Claim/Patient's Acc #: "></asp:Label>
                                        </td>
                                        <td style="width: 165px;">
                                            <telerik:RadTextBox ID="rtbClaims" runat="server" Width="160px" ClientEvents-OnKeyPress="rtbClaims_OnKeyPress">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 90px;">
                                            <asp:Label ID="lblStudent" runat="server" Text="Student Name: "></asp:Label>
                                        </td>
                                        <td>
                                            <asp:ImageButton ID="imgFindStudent" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                Width="18px" Height="18px" OnClientClick="return imgFindStudent_OnClientClick(this,event);" />
                                        </td>
                                        <td style="width: 260px;">
                                            <telerik:RadComboBox ID="rcbStudents" runat="server" AppendDataBoundItems="true"
                                                EmptyMessage="Select Student" ShowToggleImage="false" DataTextField="name" DataValueField="ptyStuID"
                                                Width="250px" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbStudents_OnClientItemsRequesting"
                                                OnClientItemsRequested="rcbStudents_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbStudents_OnClientSelectedIndexChanged"
                                                OnClientBlur="rcbStudents_OnClientBlur" OnClientFocus="rcbStudents_OnClientFocus"
                                                HighlightTemplatedItems="false" Filter="StartsWith" MarkFirstMatch="true" EnableTextSelection="false">
                                                <WebServiceSettings Path="../wsBackStage.asmx" Method="GetStudents">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td>
                                            <telerik:RadButton ID="rbFindClaims" runat="server" Text="Find Claims" OnClientClicking="rbFindClaims_OnClientClicking"
                                                AutoPostBack="true">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgNotPostedClaims" runat="server" CellSpacing="0" GridLines="None"
                                    AllowFilteringByColumn="false" AllowSorting="True" Width="100%">
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgNotPostedClaims_OnGridCreated" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" HeaderStyle-HorizontalAlign="Center"
                                        ExpandCollapseColumn-Display="false" ClientDataKeyNames="claimNo" DataKeyNames="claimNo,clmOpenAmt,studName,payerCtrlNum"
                                        Width="100%">
                                        <CommandItemSettings ShowAddNewRecordButton="false" />
                                        <CommandItemTemplate>
                                            <table id="tblCmItmTmplte" runat="server" width="100%">
                                                <tr>
                                                    <td align="left" style="white-space: nowrap;">
                                                        <asp:CheckBox ID="chkShowPosted" runat="server" Text="Show All?" Font-Bold="false"
                                                            AutoPostBack="true" OnCheckedChanged="chkShowPosted_OnCheckedChanged" />
                                                    </td>
                                                    <td align="right" width="95%" style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="80%" style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="95%" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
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
                                            <telerik:GridExpandColumn UniqueName="ExpandColumn" HeaderStyle-Width="2%" ItemStyle-Width="2%"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridExpandColumn>
                                            <telerik:GridBoundColumn HeaderText="Claim #" DataField="claimNo" SortExpression="claimNo"
                                                UniqueName="claimNo" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                HeaderStyle-Wrap="false" ItemStyle-Wrap="false" HeaderStyle-Width="10%" ItemStyle-Width="10%"
                                                FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Date of Service" DataField="dos" SortExpression="dos"
                                                UniqueName="dos" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                HeaderStyle-Wrap="true" HeaderStyle-Width="10%" ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Center"
                                                FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Amount Charged" DataField="amtCharged" SortExpression="amtCharged"
                                                DataFormatString="{0:n}" UniqueName="amtCharged" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="10%"
                                                ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right" FilterControlWidth="70%"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Amount Billed" DataField="amtBilled" SortExpression="amtBilled"
                                                DataFormatString="{0:n}" UniqueName="amtBilled" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="10%"
                                                ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right" FilterControlWidth="70%"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Open Amount" DataField="clmOpenAmt" SortExpression="clmOpenAmt"
                                                DataFormatString="{0:n}" UniqueName="clmOpenAmt" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="10%"
                                                ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right" FilterControlWidth="70%"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Provider Name" DataField="provName" SortExpression="provName"
                                                UniqueName="provName" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                HeaderStyle-Wrap="true" ItemStyle-Wrap="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" HeaderStyle-Width="18%" ItemStyle-Width="18%">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Student Name" DataField="studName" SortExpression="studName"
                                                UniqueName="studName" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                HeaderStyle-Wrap="true" ItemStyle-Wrap="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" HeaderStyle-Width="18%" ItemStyle-Width="18%">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Claim Submitted To" DataField="carrierName"
                                                SortExpression="carrierName" UniqueName="carrierName" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" HeaderStyle-Wrap="true" ItemStyle-Wrap="true" FilterControlWidth="80%"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderStyle-Width="22%"
                                                ItemStyle-Width="22%">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                        <NestedViewSettings DataSourceID="sdsClaimDetails">
                                            <ParentTableRelation>
                                                <telerik:GridRelationFields DetailKeyField="claimNo" MasterKeyField="claimNo" />
                                            </ParentTableRelation>
                                        </NestedViewSettings>
                                        <NestedViewTemplate>
                                            <div id="divUnpostClaimDtl" runat="server" onload="divUnpostClaimDtl_Load" style="overflow-x: auto;">
                                                <table runat="server" width="auto" style="table-layout: fixed;">
                                                    <tr>
                                                        <td>
                                                            <fieldset>
                                                                <legend>
                                                                    <table>
                                                                        <tr>
                                                                            <td>
                                                                                <asp:Label ID="lblClaimOpenAmt" runat="server" Text="Claim Open Amount: "></asp:Label>
                                                                            </td>
                                                                            <td>
                                                                                <asp:Label ID="lblClaimOpenAmtValue" runat="server" SkinID="custom"></asp:Label>
                                                                            </td>
                                                                            <td>
                                                                                <asp:Label ID="lblPayerCtrlNum" runat="server" Text="Payer Control #:">
                                                                                </asp:Label>
                                                                            </td>
                                                                            <td>
                                                                                <telerik:RadTextBox ID="rtbPayerCtrlNum" runat="server" MaxLength="38">
                                                                                </telerik:RadTextBox>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </legend>
                                                                <table width="100%">
                                                                    <tr>
                                                                        <td valign="top" align="right">
                                                                            <asp:LinkButton ID="lnkExcessAmount" runat="server" Text="Penalty/Interest" Font-Bold="true"
                                                                                ForeColor="#0000ff" OnClientClick="return lnkExcessAmount_OnClientClick(this)"
                                                                                Style="vertical-align: top;"></asp:LinkButton>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td valign="top" align="right">
                                                                            <telerik:RadGrid ID="rgExcessAmount" runat="server" AllowAutomaticDeletes="True"
                                                                                Width="850px" AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowSorting="false"
                                                                                CellSpacing="0" GridLines="None" AllowFilteringByColumn="false" Style="display: none;">
                                                                                <ValidationSettings ValidationGroup="validateExcessAmount" />
                                                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                                                    <ClientEvents OnGridCreated="rgExcessAmount_OnGridCreated" OnBatchEditOpening="rgExcessAmount_OnBatchEditOpening"
                                                                                        OnBatchEditOpened="rgExcessAmount_OnBatchEditOpened" OnBatchEditClosed="rgExcessAmount_OnBatchEditClosed"
                                                                                        OnRowClick="rgExcessAmount_OnRowClick" OnRowDeleted="rgExcessAmount_OnRowDeleted"
                                                                                        OnRowDataBound="rgExcessAmount_OnRowDataBound" />
                                                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                                </ClientSettings>
                                                                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="Batch"
                                                                                    ClientDataKeyNames="AmdClmExcPymtID">
                                                                                    <CommandItemTemplate>
                                                                                        <table>
                                                                                            <tr>
                                                                                                <td>
                                                                                                    <asp:ImageButton ID="imgAddExcessAmt" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                                                        OnClientClick="return ExcessAmt_Click(this);" ToolTip="Add Penalty/Interest" />
                                                                                                </td>
                                                                                                <td>
                                                                                                    <asp:LinkButton ID="lnkAddExcessAmt" runat="server" Text="Add Penalty/Interest" OnClientClick="return ExcessAmt_Click(this);"></asp:LinkButton>
                                                                                                </td>
                                                                                                <td>
                                                                                                    <asp:ImageButton ID="imgCancelExcessAmt" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                                                        OnClientClick="return CancelExcessAmt_OnClientClick(this)" ToolTip="Cancel Changes" />
                                                                                                </td>
                                                                                                <td>
                                                                                                    <asp:LinkButton ID="lnkCancelExcessAmt" runat="server" Text="Cancel Changes" OnClientClick="return CancelExcessAmt_OnClientClick(this)"></asp:LinkButton>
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
                                                                                                <telerik:RadNumericTextBox ID="rntExcessAmount" runat="server" Width="80px" ClientEvents-OnKeyPress="RestrictEnterKeyInUnpost"
                                                                                                    onkeydown="PreventBackSpaceInUnpost(this, event);" Value="0" Style="text-align: right;">
                                                                                                </telerik:RadNumericTextBox>
                                                                                                <asp:Label ID="lblExcessAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                                                <br />
                                                                                                <asp:RequiredFieldValidator ID="rfvExcessAmt" runat="server" Display="Dynamic" ControlToValidate="rntExcessAmount"
                                                                                                    ErrorMessage="RequiredFieldValidator" ForeColor="Red" ValidationGroup="validateExcessAmount">Please enter Amount</asp:RequiredFieldValidator>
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
                                                                                                <telerik:RadTextBox ID="rtbExcMemo" runat="server" MaxLength="255" TextMode="MultiLine"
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
                                                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteExcessAmt">
                                                                                            <HeaderStyle HorizontalAlign="Center" Width="25px" />
                                                                                            <ItemStyle HorizontalAlign="Center" Width="25px" VerticalAlign="Top" />
                                                                                        </telerik:GridButtonColumn>
                                                                                    </Columns>
                                                                                </MasterTableView>
                                                                            </telerik:RadGrid>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                                <asp:DataList ID="dlClaimDetails" runat="server" OnItemDataBound="dlClaimDetails_ItemDataBound">
                                                                    <ItemTemplate>
                                                                        <fieldset>
                                                                            <legend>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td>
                                                                                            <asp:Label ID="lblLegProc" runat="server" Text="Procedure Code: "></asp:Label>
                                                                                        </td>
                                                                                        <td>
                                                                                            <asp:Label ID="lblLegProcCode" runat="server" Text='<%# Eval("procCode") %>'></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </legend>
                                                                            <table width="100%">
                                                                                <tr>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <asp:Label ID="lblDOS" runat="server" Text="Date of Service: "></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 120px; white-space: nowrap;">
                                                                                        <asp:Label ID="lblDOSValue" runat="server" Text='<%# Bind("dos") %>' SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <asp:Label ID="lblProcCode" runat="server" Text="Procedure Code: "></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 120px; white-space: nowrap;">
                                                                                        <asp:Label ID="lblProcCodeValue" runat="server" Text='<%# Bind("procCode") %>' SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <asp:Label ID="lblChargeAmt" runat="server" Text="Charged Amount: "></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 120px; white-space: nowrap;">
                                                                                        <telerik:RadNumericTextBox ID="rntChargeAmt" runat="server" ReadOnly="true" Width="100px"
                                                                                            ClientEvents-OnKeyPress="RestrictEnterKeyInUnpost" onkeydown="PreventBackSpaceInUnpost(this, event);"
                                                                                            text='<%# Bind("amtCharged") %>' Style="text-align: right;">
                                                                                        </telerik:RadNumericTextBox>
                                                                                    </td>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <asp:Label ID="lblAllwdAmt" runat="server" Text="Allowed Amount: "></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 120px; white-space: nowrap;">
                                                                                        <telerik:RadNumericTextBox ID="rntAllwdAmt" runat="server" Width="100px" MinValue="0"
                                                                                            ClientEvents-OnKeyPress="RestrictEnterKeyInUnpost" onkeydown="PreventBackSpaceInUnpost(this, event);"
                                                                                            Value="0" ClientEvents-OnBlur="rntAllwdAmt_OnBlur" Style="text-align: right;">
                                                                                        </telerik:RadNumericTextBox>
                                                                                    </td>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <asp:Label ID="lblDiscount" runat="server" Text="Prov Adj Discount: "></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 120px; white-space: nowrap;">
                                                                                        <telerik:RadNumericTextBox ID="rntDiscount" runat="server" Width="100px" MinValue="0"
                                                                                            ClientEvents-OnKeyPress="RestrictEnterKeyInUnpost" onkeydown="PreventBackSpaceInUnpost(this, event);"
                                                                                            Value="0" ClientEvents-OnBlur="rntDiscount_OnBlur" Style="text-align: right;">
                                                                                        </telerik:RadNumericTextBox>
                                                                                        &nbsp;<asp:LinkButton ID="lnkJournal" runat="server" Text="Journal" Style="vertical-align: bottom;"
                                                                                            Font-Bold="true" ForeColor="#0000ff" OnClientClick="return lnkJournal_OnClientClick(this)"></asp:LinkButton>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td colspan="10" align="right">
                                                                                        <telerik:RadGrid ID="rgNotPostedJournal" runat="server" Width="1100px" AllowSorting="false"
                                                                                            CellSpacing="0" GridLines="None" AllowFilteringByColumn="false" Style="display: none;">
                                                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                                                <ClientEvents OnGridCreated="rgNotPostedJournal_OnGridCreated" OnCommand="rgNotPostedJournal_OnCommand"
                                                                                                    OnRowDataBound="rgNotPostedJournal_OnRowDataBound" />
                                                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                                            </ClientSettings>
                                                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None" ClientDataKeyNames="AmdRecClmDetID">
                                                                                                <Columns>
                                                                                                    <telerik:GridBoundColumn DataField="AllocCode" HeaderText="Code" UniqueName="AllocCode"
                                                                                                        SortExpression="AllocCode">
                                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50px" Wrap="False" />
                                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50px" Wrap="False" />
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
                                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" Wrap="False" />
                                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="true" />
                                                                                                    </telerik:GridBoundColumn>
                                                                                                    <telerik:GridBoundColumn DataField="LastUpdatedBy" HeaderText="User" UniqueName="LastUpdatedBy"
                                                                                                        SortExpression="LastUpdatedBy">
                                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="true" />
                                                                                                    </telerik:GridBoundColumn>
                                                                                                    <telerik:GridBoundColumn DataField="AmdRecClmDetID" HeaderText="Alloc #" UniqueName="AmdRecClmDetID"
                                                                                                        SortExpression="AmdRecClmDetID">
                                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" Wrap="False" />
                                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60px" Wrap="False" />
                                                                                                    </telerik:GridBoundColumn>
                                                                                                    <telerik:GridBoundColumn DataField="OrigAmdRecClmDetID" HeaderText="Origin Alloc #"
                                                                                                        UniqueName="OrigAmdRecClmDetID" SortExpression="OrigAmdRecClmDetID">
                                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" Wrap="true" />
                                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60px" Wrap="False" />
                                                                                                    </telerik:GridBoundColumn>
                                                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" ImageUrl="~/Picture/VoidClaim.png"
                                                                                                        ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="60px" ItemStyle-Width="60px"
                                                                                                        CommandName="Void" UniqueName="Void">
                                                                                                    </telerik:GridButtonColumn>
                                                                                                    <telerik:GridBoundColumn DataField="ProcCode" HeaderText="ProcCode" UniqueName="ProcCode"
                                                                                                        SortExpression="ProcCode">
                                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" Wrap="False" />
                                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" Wrap="False" />
                                                                                                    </telerik:GridBoundColumn>
                                                                                                    <telerik:GridBoundColumn DataField="ShowVoidBtn" HeaderText="ShowVoidBtn" UniqueName="ShowVoidBtn"
                                                                                                        SortExpression="ShowVoidBtn">
                                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" Wrap="False" />
                                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" Wrap="False" />
                                                                                                    </telerik:GridBoundColumn>
                                                                                                </Columns>
                                                                                            </MasterTableView>
                                                                                        </telerik:RadGrid>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <asp:Label ID="lblInsPaid" runat="server" Text="Insurance Paid: "></asp:Label>
                                                                                        <asp:LinkButton ID="lnkInsPaid" runat="server" Text="Insurance Paid: " ForeColor="#0000ff"
                                                                                            Font-Bold="true"></asp:LinkButton>
                                                                                        <asp:HiddenField ID="hfInsPaidMemo" runat="server" />
                                                                                    </td>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <telerik:RadNumericTextBox ID="rntInsPaid" runat="server" MinValue="0" ClientEvents-OnKeyPress="RestrictEnterKeyInUnpost"
                                                                                            onkeydown="PreventBackSpaceInUnpost(this, event);" Width="100px" Value="0" ClientEvents-OnBlur="rntInsPaid_OnBlur"
                                                                                            Style="text-align: right;">
                                                                                        </telerik:RadNumericTextBox>
                                                                                    </td>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <asp:Label ID="lblCopay" runat="server" Text="Copay: "></asp:Label>
                                                                                        <asp:LinkButton ID="lnkCopay" runat="server" Text="Copay: " Font-Bold="true" ForeColor="#0000ff"></asp:LinkButton>
                                                                                        <asp:HiddenField ID="hfCopayMemo" runat="server" />
                                                                                    </td>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <telerik:RadNumericTextBox ID="rntCopay" runat="server" Width="100px" MinValue="0"
                                                                                            ClientEvents-OnKeyPress="RestrictEnterKeyInUnpost" onkeydown="PreventBackSpaceInUnpost(this, event);"
                                                                                            Value="0" ClientEvents-OnBlur="rntCopay_OnBlur" Style="text-align: right;">
                                                                                        </telerik:RadNumericTextBox>
                                                                                    </td>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <asp:Label ID="lblDeduction" runat="server" Text="Deductibles: "></asp:Label>
                                                                                        <asp:LinkButton ID="lnkDeduction" runat="server" Text="Deductibles: " Font-Bold="true"
                                                                                            ForeColor="#0000ff"></asp:LinkButton>
                                                                                        <asp:HiddenField ID="hfDeductionMemo" runat="server" />
                                                                                    </td>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <telerik:RadNumericTextBox ID="rntDeduction" runat="server" ClientEvents-OnBlur="rntDeduction_OnBlur"
                                                                                            Value="0" ClientEvents-OnKeyPress="RestrictEnterKeyInUnpost" onkeydown="PreventBackSpaceInUnpost(this, event);"
                                                                                            Width="100px" MinValue="0" Style="text-align: right;">
                                                                                        </telerik:RadNumericTextBox>
                                                                                    </td>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <asp:Label ID="lblCoIns" runat="server" Text="Co-Insurance: "></asp:Label>
                                                                                        <asp:LinkButton ID="lnkCoIns" runat="server" Text="Co-Insurance: " Font-Bold="true"
                                                                                            ForeColor="#0000ff"></asp:LinkButton>
                                                                                        <asp:HiddenField ID="hfCoInsMemo" runat="server" />
                                                                                    </td>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <telerik:RadNumericTextBox ID="rntCoIns" runat="server" MinValue="0" Width="100px"
                                                                                            Value="0" ClientEvents-OnKeyPress="RestrictEnterKeyInUnpost" onkeydown="PreventBackSpaceInUnpost(this, event);"
                                                                                            ClientEvents-OnBlur="rntCoIns_OnBlur" Style="text-align: right;">
                                                                                        </telerik:RadNumericTextBox>
                                                                                    </td>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <asp:Label ID="lblProcOpen" runat="server" Text="Open: "></asp:Label>
                                                                                    </td>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <asp:Label ID="lblProcOpenValue" runat="server" Text='<%# Eval("clmDetOpenAmt","{0:n}") %>'></asp:Label>
                                                                                        <asp:Label ID="lblProcOpenValueToCalc" runat="server" SkinID="custom" Style="display: none;"
                                                                                            Text='<%# Eval("clmDetOpenAmt","{0:n}") %>'></asp:Label>
                                                                                        <telerik:RadNumericTextBox ID="rntTest" runat="server" ClientEvents-OnKeyPress="RestrictEnterKeyInUnpost"
                                                                                            onkeydown="PreventBackSpaceInUnpost(this, event);" Text='<%# Eval("clmDetOpenAmt","{0:n}") %>'
                                                                                            Width="0px" Style="display: none;">
                                                                                        </telerik:RadNumericTextBox>
                                                                                        <asp:HiddenField ID="hfProcOpenValue" runat="server" Value='<%# Eval("clmDetOpenAmt") %>' />
                                                                                        &nbsp;<asp:LinkButton ID="lnkAddAllocationCodes" runat="server" Text="Allocation Codes"
                                                                                            Font-Bold="true" Style="vertical-align: bottom;" ForeColor="#0000ff" OnClientClick="return lnkAddAllocationCodes_OnClientClick(this)"></asp:LinkButton>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td colspan="10" align="right">
                                                                                        <telerik:RadGrid ID="rgAllocationCodes" runat="server" AllowAutomaticDeletes="True"
                                                                                            Width="730px" AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowSorting="false"
                                                                                            CellSpacing="0" GridLines="None" AllowFilteringByColumn="false" Style="display: none;">
                                                                                            <ValidationSettings ValidationGroup="validateAllocCode" />
                                                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                                                <ClientEvents OnGridCreated="rgAllocationCodes_OnGridCreated" OnBatchEditOpening="rgAllocationCodes_OnBatchEditOpening"
                                                                                                    OnBatchEditOpened="rgAllocationCodes_OnBatchEditOpened" OnBatchEditClosing="rgAllocationCodes_OnBatchEditClosing"
                                                                                                    OnBatchEditClosed="rgAllocationCodes_OnBatchEditClosed" OnRowClick="rgAllocationCodes_OnRowClick"
                                                                                                    OnRowDeleted="rgAllocationCodes_OnRowDeleted" OnRowDataBound="rgAllocationCodes_OnRowDataBound" />
                                                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                                            </ClientSettings>
                                                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="Batch"
                                                                                                ClientDataKeyNames="AmdRecClmDetID">
                                                                                                <CommandItemTemplate>
                                                                                                    <table>
                                                                                                        <tr>
                                                                                                            <td>
                                                                                                                <asp:ImageButton ID="imgAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                                                                    OnClientClick="return AllocInsert_Click(this);" ToolTip="Add Allocation Code" />
                                                                                                            </td>
                                                                                                            <td>
                                                                                                                <asp:LinkButton ID="lnkAddNewRecord" runat="server" Text="Add Allocation Code" OnClientClick="return AllocInsert_Click(this);"></asp:LinkButton>
                                                                                                            </td>
                                                                                                            <td>
                                                                                                                <asp:ImageButton ID="imgCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                                                                    OnClientClick="return CancelChanges_OnClientClick(this)" ToolTip="Cancel Changes" />
                                                                                                            </td>
                                                                                                            <td>
                                                                                                                <asp:LinkButton ID="lnkCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return CancelChanges_OnClientClick(this)"></asp:LinkButton>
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
                                                                                                            <asp:Label ID="lblamdRecClmDetID" runat="server"></asp:Label>
                                                                                                        </EditItemTemplate>
                                                                                                        <ClientItemTemplate>
                                                                                                     #= AmdRecClmDetID #
                                                                                                        </ClientItemTemplate>
                                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="0px" />
                                                                                                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="0px" />
                                                                                                    </telerik:GridTemplateColumn>
                                                                                                    <telerik:GridTemplateColumn HeaderText="Code" UniqueName="AllocCode" DataField="AllocCode">
                                                                                                        <EditItemTemplate>
                                                                                                            <telerik:RadComboBox ID="rcbAllocCodes" runat="server" AppendDataBoundItems="true"
                                                                                                                EmptyMessage="Select" Width="100px" DropDownWidth="240px" OnClientSelectedIndexChanged="rcbAllocCodes_OnClientSelectedIndexChanged"
                                                                                                                OnClientItemsRequesting="rcbAllocCodes_OnClientItemsRequesting" OnClientItemsRequested="rcbAllocCodes_OnClientItemsRequested"
                                                                                                                HighlightTemplatedItems="true" EnableTextSelection="false" TabIndex="1" Filter="StartsWith"
                                                                                                                AutoPostBack="false" EnableLoadOnDemand="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                                                                <HeaderTemplate>
                                                                                                                    <table>
                                                                                                                        <tr>
                                                                                                                            <td align="left" style="width: 100px;">
                                                                                                                                <asp:Label ID="lblAllocCode" runat="server" Text="Code"></asp:Label>
                                                                                                                            </td>
                                                                                                                            <td align="left" style="width: 100px;">
                                                                                                                                <asp:Label ID="lblAllocType" runat="server" Text="Type">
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
                                                                                                            <asp:Label ID="lblAllocCodeMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                                                            <br />
                                                                                                            <asp:RequiredFieldValidator ID="rfvAllocCode" runat="server" Display="Dynamic" ControlToValidate="rcbAllocCodes"
                                                                                                                ErrorMessage="RequiredFieldValidator" ForeColor="Red" ValidationGroup="validateAllocCode">Please select <br /> Allocation Code</asp:RequiredFieldValidator>
                                                                                                        </EditItemTemplate>
                                                                                                        <ClientItemTemplate>
                                                                                                     #= AllocCode #
                                                                                                        </ClientItemTemplate>
                                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="140px" Wrap="false" />
                                                                                                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="140px" HorizontalAlign="Left" />
                                                                                                    </telerik:GridTemplateColumn>
                                                                                                    <telerik:GridTemplateColumn HeaderText="Type" UniqueName="AllocType">
                                                                                                        <EditItemTemplate>
                                                                                                            <asp:Label ID="lblEditAllocType" runat="server" Width="90px" SkinID="NoBold"></asp:Label>
                                                                                                        </EditItemTemplate>
                                                                                                        <ClientItemTemplate>
                                                                                                     #= AllocType #
                                                                                                        </ClientItemTemplate>
                                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="100px" />
                                                                                                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="100px" />
                                                                                                    </telerik:GridTemplateColumn>
                                                                                                    <telerik:GridTemplateColumn HeaderText="Amount" UniqueName="Amount" DataField="Amount">
                                                                                                        <EditItemTemplate>
                                                                                                            <telerik:RadNumericTextBox ID="rntAmount" runat="server" Width="80px" MinValue="0"
                                                                                                                Value="0" ClientEvents-OnBlur="rntAmount_OnBlur" TabIndex="2" Style="text-align: right;">
                                                                                                            </telerik:RadNumericTextBox>
                                                                                                            <asp:Label ID="lblAllocAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                                                            <br />
                                                                                                            <asp:RequiredFieldValidator ID="rfvAllocAmt" runat="server" Display="Dynamic" ControlToValidate="rntAmount"
                                                                                                                ErrorMessage="RequiredFieldValidator" ForeColor="Red" ValidationGroup="validateAllocCode">Please enter Amount</asp:RequiredFieldValidator>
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
                                                                                                    <telerik:GridTemplateColumn HeaderText="Memo" UniqueName="Memo" DataField="Memo">
                                                                                                        <EditItemTemplate>
                                                                                                            <telerik:RadTextBox ID="rtbMemo" runat="server" MaxLength="255" TextMode="MultiLine"
                                                                                                                Height="25px" Width="220px">
                                                                                                            </telerik:RadTextBox>
                                                                                                        </EditItemTemplate>
                                                                                                        <ClientItemTemplate>    
                                                                                                                                                                                                                    #= Memo #        
                                                                                                                                                                                                                                                                                                         
                                                                                                        </ClientItemTemplate>
                                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="220px" Wrap="false" />
                                                                                                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="220px" />
                                                                                                    </telerik:GridTemplateColumn>
                                                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteAllocCodes">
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
                                                                                        <asp:HiddenField ID="hfClaimDetID" runat="server" Value='<%# Eval("amdClmDetID") %>' />
                                                                                        <asp:HiddenField ID="hfBillMethod" runat="server" Value='<%# Eval("billMethod") %>' />
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </fieldset>
                                                                    </ItemTemplate>
                                                                </asp:DataList>
                                                            </fieldset>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td id="tdSaveCancel" runat="server" align="center">
                                                            <telerik:RadButton ID="rbSave" runat="server" Text="Save" Width="100px" OnClientClicked="rbSave_OnClientClicked"
                                                                AutoPostBack="false" ValidationGroup="vgPosting">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" Width="100px" OnClick="rbCancel_Click">
                                                            </telerik:RadButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </div>
                                            <asp:SqlDataSource ID="sdsClaimDetails" runat="server" ProviderName="System.Data.OracleClient">
                                            </asp:SqlDataSource>
                                        </NestedViewTemplate>
                                        <FilterItemStyle HorizontalAlign="Left" VerticalAlign="Top" BorderWidth="100px" />
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Button ID="btnRebindNotPostedClaims" runat="server" Style="display: none;" />
                                <asp:Button ID="btnUnpostedVoid" runat="server" Style="display: none;" />
                            </td>
                        </tr>
                    </table>
                    <telerik:RadWindow ID="rwAllocNotes" runat="server" VisibleStatusbar="false" AutoSize="true"
                        Title="Notes" Behaviors="Close" KeepInScreenBounds="true" Modal="true" OnClientBeforeClose="rwAllocNotes_OnClientClose"
                        OnClientClose="">
                        <ContentTemplate>
                            <table width="100%">
                                <tr>
                                    <td colspan="3" style="white-space: nowrap;">
                                        <table>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblAllocClaimNo" runat="server" Text="Claim #:"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblAllocClaimValue" runat="server" SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblAllocStudentName" runat="server" Text="Student Name:"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblAllocStuNameValue" runat="server" SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblAllocProcCode" runat="server" Text="Procedure Code:"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblAllocProcCodeValue" runat="server" SkinID="NoBold"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="vertical-align: top;">
                                        <asp:Label ID="lblAllocNotes" runat="server" Text="Memo:">
                                        </asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbAllocNotes" runat="server" TextMode="MultiLine" Width="400px"
                                            Height="70px" MaxLength="255">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </telerik:RadPageView>
                <telerik:RadPageView ID="rpvPostERA" runat="server">
                </telerik:RadPageView>
                <telerik:RadPageView ID="rpvPostedClaims" runat="server">
                </telerik:RadPageView>
                <telerik:RadPageView ID="rpvReverseClaims" runat="server">
                </telerik:RadPageView>
            </telerik:RadMultiPage>
        </td>
    </tr>
    <tr>
        <td align="center">
            <asp:HiddenField ID="hfRecGrpID" runat="server" />
            <asp:HiddenField ID="hfStuID" runat="server" />
            <asp:HiddenField ID="hfReceiptID" runat="server" />
            <asp:HiddenField ID="hfChkNum" runat="server" />
            <asp:HiddenField ID="hfClmHdrID" runat="server" />
            <asp:HiddenField ID="hfExpClaimIndex" runat="server" />
            <asp:HiddenField ID="hfUnPostFiltering" runat="server" />
            <asp:HiddenField ID="hfERAFlag" runat="server" />
            <asp:HiddenField ID="hfEDIERAID" runat="server" />
            <asp:HiddenField ID="hfPostingMode" runat="server" />
            <asp:HiddenField ID="hfUnpostBrowserWinWidth" runat="server" />
            <asp:HiddenField ID="hfValInsCarID" runat="server" />
            <asp:HiddenField ID="hfValPMInsCarID" runat="server" />
            <asp:HiddenField ID="hfPostLinkClick" runat="server" />
            <asp:HiddenField ID="hfRcptCarName" runat="server" />
            <asp:HiddenField ID="hfExpCollap" runat="server" />
            <asp:HiddenField ID="hfOpenStudentWindowFlag" runat="server" Value="Y" />
            <asp:HiddenField ID="hfSaveFlag" runat="server" />
            <asp:HiddenField ID="hfNotPostedStuName" runat="server" />
            <asp:HiddenField ID="hfAmdRecClmDetIDAlocCode" runat="server" />
        </td>
    </tr>
</table>
<telerik:RadWindow ID="rwUnPostedVoid" runat="server" VisibleStatusbar="false" AutoSize="true"
    Behaviors="Move" KeepInScreenBounds="true" Modal="true">
    <ContentTemplate>
        <table width="100%">
            <tr>
                <td colspan="3" style="white-space: nowrap;">
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblUnPostedClaimNo" runat="server" Text="Claim #:"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblUnpostedClaimValue" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblUnPostedStuName" runat="server" Text="Student Name:"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblUnPostedStuNameValue" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblUnPostedProcCode" runat="server" Text="Procedure Code:"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblUnPostedProcCodeValue" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblUnPostedAllocCode" runat="server" Text="Allocation Code:"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblUnPostedAllocCodeValue" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblUnPostedAllocNum" runat="server" Text="Alloc #: "></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblUnPostedAllocNumValue" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="vertical-align: top;">
                    <asp:Label ID="lblUnPostedNotes" runat="server" Text="Notes:">
                    </asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbUnPostedNotes" runat="server" TextMode="MultiLine" Width="600px"
                        Height="70px" MaxLength="255">
                    </telerik:RadTextBox>
                </td>
                <td valign="top">
                    <asp:Label ID="ManNotes" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="3" align="center">
                    <telerik:RadButton ID="rbUnPostedOK" runat="server" Text="Void" Width="70px" OnClientClicked="rbUnPostedOK_OnClientClicked"
                        AutoPostBack="false">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbUnPostedCancel" runat="server" Text="Cancel" AutoPostBack="false"
                        Width="70px" OnClientClicked="rbUnPostedCancel_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadButton ID="rbViewERAHidden" runat="server" Style="display: none;">
</telerik:RadButton>
<UC:ucSelectStudent ID="ucSelectStudent" runat="server" />
<asp:SqlDataSource ID="sdsNotPostedClaims" runat="server" ProviderName="System.Data.OracleClient">
</asp:SqlDataSource>
