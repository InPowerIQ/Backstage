<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucClaimQuery.ascx.vb"
    Inherits="Tools_ucClaimQuery" %>
<%@ Register Src="~/Tools/ucClmHistoryView.ascx" TagName="ucClmHistoryView" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientNotes.ascx" TagName="ucClientNote" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucAccumulatorQuery.ascx" TagName="ucAccumulatorQuery" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucExecuteNote.ascx" TagName="ucExecuteNote" TagPrefix="UC" %>
<%@ Register Src ="~/Tools/ucInjuryDetails.ascx" TagName ="ucInjuryDetails" TagPrefix ="UC" %>
<telerik:RadAjaxLoadingPanel ID="ralpClmQry" runat="server" Style="position: absolute;
    top: 0; left: 0; height: 100%; width: 100%;">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbClaimsQry" runat="server">
    <script type="text/javascript">

        var sortExpressionsAsSQL, filterExpressionsAsSQL, PatientPtyId = "";
        var ClmHdrId = "";
        var eobReport = "";
        var attchLoad = "NO";
        var notesLoad = "NO";
        var historyLoad = "NO";
        var browserWinWidth = "";
        var browserWinHeight = "";
        var ViewClaimEntryImg = "";
        var ChkBatID = "";
        var EraBatId = "";
        // This Function called from BackstageMDI - to refresh the grid
        // Clear all the global variables and hidden fields then assign the parameter value

        function RefreshGrid(parameter) {
            sortExpressionsAsSQL = "", filterExpressionsAsSQL = "", PatientPtyId = "", ClmHdrId = "", eobReport = "", attchLoad = "NO", notesLoad = "NO",historyLoad = "NO", browserWinWidth = "",
            browserWinHeight = "", Paramterlist = "", GrpId = "", provider_pty_id = "", gender = "", marital_status = "", birth_date = "", PatientSSN = "",PatientMemberId="", PatientFirstName = "",
            PatientLastName = "", EOBRecCount = "", FlexRecCount = "", isClicked = "", frm_typ_id = "", org_usr_id = "", frm_typ_code = "", frmDesc = "", prv_examiner = "",
            clm_paid_amt = "", ViewClaimEntryImg = "";
            document.getElementById("<%= hfclaimhdrID.ClientID %>").value = "";
            document.getElementById("<%= hfPatientPtyId.ClientID %>").value = "";
            document.getElementById("<%= hfPWhere.ClientID %>").value = "";
            document.getElementById("<%= hfParam.ClientID %>").value = "";

            if (parameter != "") {
                var Param = parameter.split("|");
                if (Param[0] == "PWHERE") {
                    document.getElementById("<%= hfPWhere.ClientID %>").value = Param[1];
                }
                else if (Param[0] == "PTYID") {
                    document.getElementById("<%= hfPatientPtyId.ClientID %>").value = Param[1];
                }
            }
            setTimeout(function () {
                $find("<%= rbClear.ClientID %>").click();
            }, 20);
        }

        function pageLoad() {
            // Initially MBI and Flex tabs are not visible
            var rtsClaimsQuery = $find("<%= rtsClaimsQuery.ClientID %>");
            var EOBtab = rtsClaimsQuery.findTabByValue("EOB");
            var MBITab = rtsClaimsQuery.findTabByValue("MBI");
            var DiagTab = rtsClaimsQuery.findTabByValue("DIAGNOSIS");
            var ClmDettab = rtsClaimsQuery.findTabByValue("CLAIMDETAILS");
            var selTab = rtsClaimsQuery.get_selectedTab().get_value();

            if (EOBRecCount == "0") {
                EOBtab.set_visible(false);
                if (selTab == "EOB") {
                    ClmDettab.set_selected(true);
                }
            }
            else {
                EOBtab.set_visible(true);
            }

            if (FlexRecCount == "0") {
                MBITab.set_visible(false);
                if (selTab == "MBI") {
                    ClmDettab.set_selected(true);
                }
            }
            else {
                MBITab.set_visible(true);
            }
            DiagTab.set_visible(false);
            var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID %>");
            ClmHdrEmptyGrid();
            if (rgClaimHdrs.get_masterTableView().get_dataItems().length == 0) {
                rgClaimHdrs.get_masterTableView().fireCommand("Filter", "");
            }

            var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID %>");
            var filterRow = $telerik.$(rgClaimHdrs.get_element()).find(".rgFilterRow");
            var ProviderFirstName = $telerik.findElement(filterRow[0], "ProviderFirstName");
            var AccLvl = $telerik.findElement(filterRow[0], "AccLvl");
            var InsuredSSN = $telerik.findElement(filterRow[0], "InsuredSSN");
            var InsuredMemberId = $telerik.findElement(filterRow[0], "InsuredMemberId");
            var FrmTypCode = $telerik.findElement(filterRow[0], "FrmTypCode");
            var ediRef = $telerik.findElement(filterRow[0], "ediRef");

            ProviderFirstName.addEventListener("keydown", function (event) {
                if (event.keyCode == 9 && event.shiftKey == false)
                    $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft = $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft + 800;
                else if (event.keyCode == 16 || (event.keyCode == 9 && event.shiftKey == true)) {
                    $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft = $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft - 800;
                    setTimeout(function () {
                        $telerik.findElement(filterRow[0], "ClaimRef").focus();
                    }, 100);
                }
            });
            AccLvl.addEventListener("keydown", function (event) {
                if (event.keyCode == 9 && event.shiftKey == false)
                    $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft = $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft + 800;
                else if (event.keyCode == 16 || (event.keyCode == 9 && event.shiftKey == true)) {
                    $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft = $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft - 800;
                    setTimeout(function () {
                        $telerik.findElement(filterRow[0], "GrpNum").focus();
                    }, 100);
                }                
                
            });
            InsuredSSN.addEventListener("keydown", function (event) {
                if (event.keyCode == 9 && event.shiftKey == false)
                    $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft = $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft + 800;
                else if (event.keyCode == 16 || (event.keyCode == 9 && event.shiftKey == true)) {
                    $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft = $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft - 800;
                    setTimeout(function () {
                        $telerik.findElement(filterRow[0], "flex_claim_ref").focus();
                    }, 100);
                }
                
            });
             InsuredMemberId.addEventListener("keydown", function (event) {
                if (event.keyCode == 9 && event.shiftKey == false)
                    $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft = $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft + 800;
                else if (event.keyCode == 16 || (event.keyCode == 9 && event.shiftKey == true)) {
                    $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft = $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft - 800;
                    setTimeout(function () {
                        $telerik.findElement(filterRow[0], "flex_claim_ref").focus();
                    }, 100);
                }
                
            });
            FrmTypCode.addEventListener("keydown", function (event) {
                if (event.keyCode == 9 && event.shiftKey == false) {
                    $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft = $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft + 400;
                    setTimeout(function () {
                        $telerik.findElement(filterRow[0], "ediRef").focus();
                    }, 100);
                }
            });
            ediRef.addEventListener("keydown", function (event) {
                if (event.keyCode == 16 || (event.keyCode == 9 && event.shiftKey == true)) {
                    $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft = $get(rgClaimHdrs.get_id() + "_Frozen").scrollLeft - 400;
                    setTimeout(function () {
                        $telerik.findElement(filterRow[0], "FrmTypCode").focus();
                    }, 100);
                }
            });
        }
        function ShowCancelAndFlex_onclick(ischecked) {
            alert("Option changed.  Please requery");
        }
        function tblCQuery_onkeydown(sender, e) {
            if (e.keyCode == 9) {
                var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID %>");
                var filterRow = $telerik.$(rgClaimHdrs.get_element()).find(".rgFilterRow");
                var DosFrom = $telerik.findElement(filterRow[0], "DosFrom");
                var DosTo = $telerik.findElement(filterRow[0], "DosTo");
                if (document.activeElement.id == DosFrom.id) {
                    if (DosFrom.value.indexOf("%") < 0 && DosFrom.value.indexOf("-") < 0) {
                        if (DosFrom.value.length >= 6) {
                            DosFrom.value = DosFrom.value.substring(0, 2) + "-" + DosFrom.value.substring(2, 4) + "-" + DosFrom.value.substring(4);
                        }
                    }
                }
                else if (document.activeElement.id == DosTo.id) {
                    if (DosTo.value.indexOf("%") < 0 && DosTo.value.indexOf("-") < 0) {
                        if (DosTo.value.length >= 6) {
                            DosTo.value = DosTo.value.substring(0, 2) + "-" + DosTo.value.substring(2, 4) + "-" + DosTo.value.substring(4);
                        }
                    }
                }
            }

            if (e.keyCode == 119) {
                clmHdrsQuery();
                return false;
            }
        }

        function rbRefresh_OnClientClicked(sender, args) {
            if (document.getElementById("<%= hfPatientPtyId.ClientID %>").value == "" && document.getElementById("<%= hfPWhere.ClientID %>").value == "") {

                var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID %>");
                var filterRow = $telerik.$(rgClaimHdrs.get_element()).find(".rgFilterRow");

                var PatientSSN = $telerik.findElement(filterRow[0], "PatientSSN");
                var PatientMemberId = $telerik.findElement(filterRow[0], "PatientMemberId");
                var PatientFirstName = $telerik.findElement(filterRow[0], "PatientFirstName");
                var PatientLastName = $telerik.findElement(filterRow[0], "PatientLastName");
                var ProviderLastName = $telerik.findElement(filterRow[0], "ProviderLastName");
                var DosFrom = $telerik.findElement(filterRow[0], "DosFrom");
                var DosTo = $telerik.findElement(filterRow[0], "DosTo");
                var TotalCharge = $telerik.findElement(filterRow[0], "TotalCharge");
                var ClaimRef = $telerik.findElement(filterRow[0], "ClaimRef");
                var ProviderFirstName = $telerik.findElement(filterRow[0], "ProviderFirstName");
                var StatusCode = $telerik.findElement(filterRow[0], "StatusCode");
                var PlnTypCode = $telerik.findElement(filterRow[0], "PlnTypCode");
                var ProviderSSN = $telerik.findElement(filterRow[0], "ProviderSSN");
                var ReceivedDate = $telerik.findElement(filterRow[0], "ReceivedDate");
                var RepricedDate = $telerik.findElement(filterRow[0], "RepricedDate");
                var GrpNum = $telerik.findElement(filterRow[0], "GrpNum");
                var AccLvl = $telerik.findElement(filterRow[0], "AccLvl");
                var orig_claim_ref = $telerik.findElement(filterRow[0], "orig_claim_ref");
                var adj_claim_ref = $telerik.findElement(filterRow[0], "adj_claim_ref");
                var repr_claim_ref = $telerik.findElement(filterRow[0], "repr_claim_ref");
                var flex_claim_ref = $telerik.findElement(filterRow[0], "flex_claim_ref");
                var InsuredSSN = $telerik.findElement(filterRow[0], "InsuredSSN");
                var InsuredMemberId = $telerik.findElement(filterRow[0], "InsuredMemberId");
                var InsuredLastName = $telerik.findElement(filterRow[0], "InsuredLastName");
                var InsuredFirstName = $telerik.findElement(filterRow[0], "InsuredFirstName");
                var FrmTypCode = $telerik.findElement(filterRow[0], "FrmTypCode");
                var ediRef = $telerik.findElement(filterRow[0], "ediRef");
                var EdiSource = $telerik.findElement(filterRow[0], "EdiSource");

                //-- Ensure that some criteria was entered
                if (PatientSSN.value == "" && PatientMemberId.value==""&& PatientFirstName.value == "" && PatientLastName.value == "" && ProviderLastName.value == "" && DosFrom.value == "" && DosTo.value == "" && TotalCharge.value == "" && ClaimRef.value == "" && ProviderFirstName.value == "" && StatusCode.value == "" && PlnTypCode.value == "" && ProviderSSN.value == "" && ReceivedDate.value == "" && RepricedDate.value == "" && GrpNum.value == "" && AccLvl.value == "" && orig_claim_ref.value == "" && adj_claim_ref.value == "" && repr_claim_ref.value == "" && flex_claim_ref.value == "" && InsuredSSN.value == "" && InsuredMemberId.value=="" && InsuredLastName.value == "" && InsuredFirstName.value == "" && FrmTypCode.value == "" && ediRef.value == "" && EdiSource.value == "") {
                    alert("Please enter some criteria");
                }
                else {
                    BindClmHdrGrid();
                }
            }
            else {
                clmHdrsQuery();
            }
        }

        function hideAjax() {
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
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

        function RestrictEnterKey(sender, args) {
            if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                args.set_cancel(true);
            }
        }

        //---------------------------Claim Hdrs-Begin ----------------------------//
        //-- To implement named routine, show equal to filter function only, for dos from and dos to columns.

        function MenuShowing(sender, args) {
            if (column == null) return;
            var menu = sender;
            var items = menu.get_items();
            if (column.get_dataType() == "System.String") {
                var i = 0;
                while (i < items.get_count()) {
                    if (!(items.getItem(i).get_value() in { 'Custom': '' })) {
                        var item = items.getItem(i);
                        if (item != null)
                            item.set_visible(true);
                    }
                    else {
                        var item = items.getItem(i);
                        if (item != null)
                            item.set_visible(false);
                    }
                    i++;
                }
            }
            if (column.get_dataType() == "System.DateTime") {
                var j = 0;
                if (column.get_uniqueName() != "ReceivedDate") {
                    if (column.get_uniqueName() != "RepricedDate") {
                        while (j < items.get_count()) {
                            if (!(items.getItem(j).get_value() in { 'NoFilter': '', 'EqualTo': '' })) {
                                var item = items.getItem(j); if (item != null)
                                    item.set_visible(false);
                            }
                            else {
                                var item = items.getItem(j);
                                if (item != null)
                                    item.set_visible(true);
                            }

                            j++;
                        }
                    }
                }

            }

            column = null;
            menu.repaint();
        }

        function rgClaimHdrs_filterMenuShowing(sender, eventArgs) {
            column = eventArgs.get_column();
        }

        function rbClear_OnClientClicked(sender, args) {
            var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID %>");
            var rgClaimDetails = $find("<%= rgClaimDetails.ClientID %>").get_masterTableView();
            var colRemarkCode = rgClaimDetails.getColumnByUniqueName("remark_code");
            rgClaimDetails.hideColumn(colRemarkCode.get_element().cellIndex);
            var filterRow = $telerik.$(rgClaimHdrs.get_element()).find(".rgFilterRow");
            rgClaimHdrs.get_masterTableView().get_filterExpressions().clear();
            $telerik.findElement(filterRow[0], "PatientSSN").value = "";
            $telerik.findElement(filterRow[0], "PatientMemberId").value = "";
            $telerik.findElement(filterRow[0], "PatientFirstName").value = "";
            $telerik.findElement(filterRow[0], "PatientLastName").value = "";
            $telerik.findElement(filterRow[0], "ProviderLastName").value = "";
            $telerik.findElement(filterRow[0], "DosFrom").value = "";
            $telerik.findElement(filterRow[0], "DosTo").value = "";
            $telerik.findElement(filterRow[0], "TotalCharge").value = "";
            $telerik.findElement(filterRow[0], "ClaimRef").value = "";
            $telerik.findElement(filterRow[0], "ProviderFirstName").value = "";
            $telerik.findElement(filterRow[0], "StatusCode").value = "";
            $telerik.findElement(filterRow[0], "PlnTypCode").value = "";
            $telerik.findElement(filterRow[0], "ProviderSSN").value = "";
            $telerik.findElement(filterRow[0], "ReceivedDate").value = "";
            $telerik.findElement(filterRow[0], "RepricedDate").value = "";
            $telerik.findElement(filterRow[0], "GrpNum").value = "";
            $telerik.findElement(filterRow[0], "AccLvl").value = "";
            $telerik.findElement(filterRow[0], "orig_claim_ref").value = "";
            $telerik.findElement(filterRow[0], "adj_claim_ref").value = "";
            $telerik.findElement(filterRow[0], "repr_claim_ref").value = "";
            $telerik.findElement(filterRow[0], "flex_claim_ref").value = "";
            $telerik.findElement(filterRow[0], "InsuredSSN").value = "";
            $telerik.findElement(filterRow[0], "InsuredMemberId").value = "";
            $telerik.findElement(filterRow[0], "InsuredLastName").value = "";
            $telerik.findElement(filterRow[0], "InsuredFirstName").value = "";
            $telerik.findElement(filterRow[0], "FrmTypCode").value = "";
            $telerik.findElement(filterRow[0], "ediRef").value = "";
            $telerik.findElement(filterRow[0], "EdiSource").value = "";
            clmHdrsQuery();
            $telerik.findElement(filterRow[0], "PatientSSN").focus();
        }
        function rgClaimHdrs_GridCreated(sender, args) {            
            BrowserHeight();
            if ($find("<%= rgClaimHdrs.ClientID %>") != null && $find("<%= rgClaimDetails.ClientID %>") != null && $find("<%= rgCheckDetails.ClientID %>") != null && $find("<%= rgRefundReq.ClientID %>") != null && $find("<%= rgRMI.ClientID %>") != null && $find("<%= rgDiag.ClientID%>") != null && $find("<%= rgMBI.ClientID %>") != null && $find("<%= rgEOB.ClientID %>") != null) {
                var ClmHdrdataHeight = $find("<%= rgClaimHdrs.ClientID %>").get_masterTableView().get_element().clientHeight;
                var ClmHdrDecidedHt;
                var ClmDetDecidedHgt;

                if ($find("<%= rgClaimDetails.ClientID %>").get_id() == sender.get_id() || $find("<%= rgCheckDetails.ClientID %>").get_id() == sender.get_id() || $find("<%= rgRefundReq.ClientID %>").get_id() == sender.get_id() || $find("<%= rgRMI.ClientID %>").get_id() == sender.get_id() || $find("<%= rgDiag.ClientID%>").get_id() == sender.get_id() || $find("<%= rgMBI.ClientID %>").get_id() == sender.get_id() || $find("<%= rgEOB.ClientID %>").get_id() == sender.get_id()) {
                    var ClmDetdataHeight = sender.get_masterTableView().get_element().clientHeight;
                   // To show only 2 child record
                    if (ClmDetdataHeight > 50) {
                        ClmDetDecidedHgt = 45;
                    }
                    else {
                        ClmDetDecidedHgt = ClmDetdataHeight;
                    }
                    // To decide the claim hdr height
                    if ($find("<%= rtsClaimsQuery.ClientID %>") != null) {
                        if ($find("<%= rtsClaimsQuery.ClientID %>").get_selectedTab().get_value() != "CLAIMDETAILS") {
                            ClmHdrDecidedHt = (browserWinHeight - 250) - ClmDetDecidedHgt;
                        }
                        else {
                            if (browserWinWidth > 1470) {
                                ClmHdrDecidedHt = (browserWinHeight - 260) - ClmDetDecidedHgt;
                            }
                            else {
                                ClmHdrDecidedHt = (browserWinHeight - 275) - ClmDetDecidedHgt;
                            }
                        }
                    }
                    // to decide the claim detail height if claim header has less records
                    if (ClmHdrdataHeight < ClmHdrDecidedHt) {
                        if ($find("<%= rtsClaimsQuery.ClientID %>").get_selectedTab().get_value() != "CLAIMDETAILS") {
                            ClmDetDecidedHgt = (browserWinHeight - 250) - ClmHdrdataHeight;
                        }
                        else {
                            if (browserWinWidth > 1470) {
                                ClmDetDecidedHgt = (browserWinHeight - 260) - ClmHdrdataHeight;
                            }
                            else {
                                ClmDetDecidedHgt = (browserWinHeight - 275) - ClmHdrdataHeight;
                            }
                        }
                    }

                    var ClmDetScrollArea = sender.GridDataDiv;
                    if (ClmDetDecidedHgt > ClmDetdataHeight) {
                        ClmDetScrollArea.style.height = ClmDetdataHeight + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        ClmDetScrollArea.style.height = ClmDetDecidedHgt + "px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
                var ClmHdrScrollArea = $find("<%= rgClaimHdrs.ClientID %>").GridDataDiv;
                if (ClmHdrDecidedHt > ClmHdrdataHeight) {

                    ClmHdrScrollArea.style.height = ClmHdrdataHeight + "px";
                    $find("<%= rgClaimHdrs.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgClaimHdrs.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    ClmHdrScrollArea.style.height = ClmHdrDecidedHt + "px";
                    $find("<%= rgClaimHdrs.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }
        }

        function BrowserHeight() {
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
        }

        function rgClaimHdrs_OnCommand(sender, args) {
           args.set_cancel(true);
            if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                clmHdrsQuery();
            }
        }

        function clmHdrsQuery() {
            
            if (document.getElementById("<%= hfPatientPtyId.ClientID %>").value == "" && document.getElementById("<%= hfPWhere.ClientID %>").value == "") {

                var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID %>");
                var filterRow = $telerik.$(rgClaimHdrs.get_element()).find(".rgFilterRow");

                var PatientSSN = $telerik.findElement(filterRow[0], "PatientSSN");
                var PatientMemberId = $telerik.findElement(filterRow[0], "PatientMemberId");
                var PatientFirstName = $telerik.findElement(filterRow[0], "PatientFirstName");
                var PatientLastName = $telerik.findElement(filterRow[0], "PatientLastName");
                var ProviderLastName = $telerik.findElement(filterRow[0], "ProviderLastName");
                var DosFrom = $telerik.findElement(filterRow[0], "DosFrom");
                var DosTo = $telerik.findElement(filterRow[0], "DosTo");
                var TotalCharge = $telerik.findElement(filterRow[0], "TotalCharge");
                var ClaimRef = $telerik.findElement(filterRow[0], "ClaimRef");
                var ProviderFirstName = $telerik.findElement(filterRow[0], "ProviderFirstName");
                var StatusCode = $telerik.findElement(filterRow[0], "StatusCode");
                var PlnTypCode = $telerik.findElement(filterRow[0], "PlnTypCode");
                var ProviderSSN = $telerik.findElement(filterRow[0], "ProviderSSN");
                var ReceivedDate = $telerik.findElement(filterRow[0], "ReceivedDate");
                var RepricedDate = $telerik.findElement(filterRow[0], "RepricedDate");
                var GrpNum = $telerik.findElement(filterRow[0], "GrpNum");
                var AccLvl = $telerik.findElement(filterRow[0], "AccLvl");
                var orig_claim_ref = $telerik.findElement(filterRow[0], "orig_claim_ref");
                var adj_claim_ref = $telerik.findElement(filterRow[0], "adj_claim_ref");
                var repr_claim_ref = $telerik.findElement(filterRow[0], "repr_claim_ref");
                var flex_claim_ref = $telerik.findElement(filterRow[0], "flex_claim_ref");
                var InsuredSSN = $telerik.findElement(filterRow[0], "InsuredSSN");
                var InsuredMemberId = $telerik.findElement(filterRow[0], "InsuredMemberId");
                var InsuredLastName = $telerik.findElement(filterRow[0], "InsuredLastName");
                var InsuredFirstName = $telerik.findElement(filterRow[0], "InsuredFirstName");
                var FrmTypCode = $telerik.findElement(filterRow[0], "FrmTypCode");
                var ediRef = $telerik.findElement(filterRow[0], "ediRef");
                var EdiSource = $telerik.findElement(filterRow[0], "EdiSource");

                var rtsClaimsQuery = $find("<%= rtsClaimsQuery.ClientID %>")
                var EOBtab = rtsClaimsQuery.findTabByValue("EOB");
                var MBItab = rtsClaimsQuery.findTabByValue("MBI");
                var ClmDettab = rtsClaimsQuery.findTabByValue("CLAIMDETAILS");
                var Diag = rtsClaimsQuery.findTabByValue("DIAGNOSIS");
                var selTab = rtsClaimsQuery.get_selectedTab().get_value();

                var filterExpressions = rgClaimHdrs.get_masterTableView().get_filterExpressions();
                filterExpressionsAsSQL = filterExpressions.toString();
                //-- Ensure that some criteria was entered

                if (PatientSSN.value == "" && PatientMemberId.value == "" && PatientFirstName.value == "" && PatientLastName.value == "" && ProviderLastName.value == "" && DosFrom.value == "" && DosTo.value == "" && TotalCharge.value == "" && ClaimRef.value == "" && ProviderFirstName.value == "" && StatusCode.value == "" && PlnTypCode.value == "" && ProviderSSN.value == "" && ReceivedDate.value == "" && RepricedDate.value == "" && GrpNum.value == "" && AccLvl.value == "" && orig_claim_ref.value == "" && adj_claim_ref.value == "" && repr_claim_ref.value == "" && flex_claim_ref.value == "" && InsuredSSN.value == "" && InsuredMemberId.value=="" && InsuredLastName.value == "" && InsuredFirstName.value == "" && FrmTypCode.value == "" && ediRef.value == "" && EdiSource.value == "") {
                    ClmHdrEmptyGrid();
                    ClaimDetailsEmptyGrid();
                    ChkDetailsEmptyGrid();
                    RefundReqEmptyGrid();
                    RMIEmptyGrid();
                    DiagnosisEmptyGrid();
                    document.getElementById("<%= lblTotalCharge.ClientID %>").innerHTML = "";
                    document.getElementById("<%= lblTotalPaid.ClientID %>").innerHTML = "";
                    filterExpressionsAsSQL = "";
                    ClmHdrId = "";
                    document.getElementById("<%= hfclaimhdrID.ClientID %>").value = "";
                    if (selTab == "EOB" || selTab == "MBI" || selTab == "DIAGNOSIS") {
                        ClmDettab.set_selected(true);
                    }

                    EOBtab.set_visible(false);
                    MBItab.set_visible(false);
                    Diag.set_visible(false);
                }
                else {
                    BindClmHdrGrid();
                }
            }
            else {
                BindClmHdrGrid();
            }

        }

        function BindClmHdrGrid() {        
            var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID %>");
            rgClaimHdrs.get_masterTableView().clearSelectedItems();
            SameRowSelected = "NO";
            var filterRow = $telerik.$(rgClaimHdrs.get_element()).find(".rgFilterRow");
            var DosFrom = $telerik.findElement(filterRow[0], "DosFrom");
            var DosTo = $telerik.findElement(filterRow[0], "DosTo");
            var sortExpressions = rgClaimHdrs.get_masterTableView().get_sortExpressions();
            sortExpressionsAsSQL = sortExpressions.toString();
            var l_refundFrmTypId = document.getElementById("<%= hfRefundFrmTypId.ClientID %>").value;
            var l_cancelClmStaId = document.getElementById("<%= hfCancelClmStaId.ClientID %>").value;
            var l_flexFrmTypId = document.getElementById("<%= hfFlexFrmTypId.ClientID %>").value;
            var cbShowCancel = document.getElementById("<%= cbShowCancel.ClientID %>");
            var cbShowFlex = document.getElementById("<%= cbShowFlex.ClientID %>");
            var pWhere = document.getElementById("<%= hfPWhere.ClientID %>").value;
            var l_patientPtyId = document.getElementById("<%= hfPatientPtyId.ClientID %>").value;
            var where = "";
            document.getElementById("<%= hfDosFrom.ClientID %>").value = DosFrom.value;
            document.getElementById("<%= hfDosTo.ClientID %>").value = DosTo.value;

            if (pWhere == "" && l_patientPtyId == "") { }
            else {
                if (pWhere != "") {
                    where = pWhere;
                }
                if (l_patientPtyId != "") {
                    where = " ch.patient_pty_id = " + l_patientPtyId;
                }
            }

            if (pWhere == "") {
                if (where == "") {
                    where = "1 = 1 ";
                }
                if (DosFrom.value.indexOf("%") < 0 && DosFrom.value.indexOf("-") < 0) {
                    if (DosFrom.value.length >= 6) {
                        DosFrom.value = DosFrom.value.substring(0, 2) + "-" + DosFrom.value.substring(2, 4) + "-" + DosFrom.value.substring(4);
                    }
                }
                if (DosTo.value.indexOf("%") < 0 && DosTo.value.indexOf("-") < 0) {
                    if (DosTo.value.length >= 6) {
                        DosTo.value = DosTo.value.substring(0, 2) + "-" + DosTo.value.substring(2, 4) + "-" + DosTo.value.substring(4);
                    }
                }
                filterExpressionsAsSQL = getFilterExpression();
                //-- Do not show reversal claims
                where = where + " AND NOT EXISTS (SELECT 1 FROM claim_hdrs ch_rev WHERE ch_rev.reversal_clm_hdr_id = ch.clm_hdr_id) ";
                //-- get the claim status id for cancel
                if (!cbShowCancel.checked) {
                    where = where + " AND ch.clm_sta_id <> " + l_cancelClmStaId;
                }

                if (!cbShowFlex.checked) {
                    where = where + " AND ch.frm_typ_id <> " + l_flexFrmTypId;
                }

                where = where + " AND insured_pty_id IN (SELECT pty_id FROM parties pty WHERE pty.pty_id = ch.insured_pty_id) ";
            }

            document.getElementById("<%= tblCQuery.ClientID %>").style.height = 490 + "px";
            if ((DosFrom.value != "" && DosFrom.value.indexOf("%") < 0 && DosFrom.value.indexOf("-") < 0) || (DosTo.value != "" && DosTo.value.indexOf("%") < 0 && DosTo.value.indexOf("-") < 0)) {
                alert("Date must be entered in a format like MM-DD-RRRR");
            }
            else {
                $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
                wsClaims.GetClaimHdrs(rgClaimHdrs.get_masterTableView().get_currentPageIndex(), rgClaimHdrs.get_masterTableView().get_pageSize(), l_refundFrmTypId, where, document.getElementById("<%= hfMedvivfrmTypId.ClientID %>").value,sortExpressionsAsSQL, filterExpressionsAsSQL, GetClmHdrSuccess, GetClmHdrFailure);
            }
            return false;
        }

        function getFilterExpression() {
            var FilterExpressionQuery = "";
            var l_filterExpression = "";
            var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID %>");
            var filterRow = $telerik.$(rgClaimHdrs.get_element()).find(".rgFilterRow");

            var PatientSSN = $telerik.findElement(filterRow[0], "PatientSSN");
            var PatientMemberId = $telerik.findElement(filterRow[0], "PatientMemberId");
            var PatientFirstName = $telerik.findElement(filterRow[0], "PatientFirstName");
            var PatientLastName = $telerik.findElement(filterRow[0], "PatientLastName");
            var ProviderLastName = $telerik.findElement(filterRow[0], "ProviderLastName");
            var DosFrom = $telerik.findElement(filterRow[0], "DosFrom");
            var DosTo = $telerik.findElement(filterRow[0], "DosTo");
            var TotalCharge = $telerik.findElement(filterRow[0], "TotalCharge");
            var ClaimRef = $telerik.findElement(filterRow[0], "ClaimRef");
            var ProviderFirstName = $telerik.findElement(filterRow[0], "ProviderFirstName");
            var StatusCode = $telerik.findElement(filterRow[0], "StatusCode");
            var PlnTypCode = $telerik.findElement(filterRow[0], "PlnTypCode");
            var ProviderSSN = $telerik.findElement(filterRow[0], "ProviderSSN");
            var ReceivedDate = $telerik.findElement(filterRow[0], "ReceivedDate");
            var RepricedDate = $telerik.findElement(filterRow[0], "RepricedDate");
            var GrpNum = $telerik.findElement(filterRow[0], "GrpNum");
            var AccLvl = $telerik.findElement(filterRow[0], "AccLvl");
            var orig_claim_ref = $telerik.findElement(filterRow[0], "orig_claim_ref");
            var adj_claim_ref = $telerik.findElement(filterRow[0], "adj_claim_ref");
            var repr_claim_ref = $telerik.findElement(filterRow[0], "repr_claim_ref");
            var flex_claim_ref = $telerik.findElement(filterRow[0], "flex_claim_ref");
            var InsuredSSN = $telerik.findElement(filterRow[0], "InsuredSSN");
            var InsuredMemberId = $telerik.findElement(filterRow[0], "InsuredMemberId");
            var InsuredLastName = $telerik.findElement(filterRow[0], "InsuredLastName");
            var InsuredFirstName = $telerik.findElement(filterRow[0], "InsuredFirstName");
            var FrmTypCode = $telerik.findElement(filterRow[0], "FrmTypCode");
            var ediRef = $telerik.findElement(filterRow[0], "ediRef");
            var EdiSource = $telerik.findElement(filterRow[0], "EdiSource");

            if (PatientSSN.value != "") {                
                FilterExpressionQuery = getFilterQuery("PatientSSN", PatientSSN.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("PatientSSN").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (PatientMemberId.value != "") {
                FilterExpressionQuery = getFilterQuery("PatientMemberId", PatientMemberId.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("PatientMemberId").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (PatientFirstName.value != "") {
                FilterExpressionQuery = getFilterQuery("PatientFirstName", PatientFirstName.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("PatientFirstName").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (PatientLastName.value != "") {
                FilterExpressionQuery = getFilterQuery("PatientLastName", PatientLastName.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("PatientLastName").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (ProviderLastName.value != "") {
                FilterExpressionQuery = getFilterQuery("ProviderLastName", ProviderLastName.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("ProviderLastName").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (DosFrom.value != "") {
                if (DosFrom.value.indexOf("%") >= 0) {
                    FilterExpressionQuery = " TO_CHAR(dos_from,'MM-DD-YYYY') LIKE '" + DosFrom.value.trim() + "'";
                }
                else {
                    if (DosFrom.value.length >= 6) {
                        FilterExpressionQuery = " TO_DATE('" + new Date(DosFrom.value.trim()).format("dd-MMM-yy") + "') BETWEEN q.dos_from AND q.dos_to  ";
                    }
                    else if (DosFrom.value.length == 10) {
                        FilterExpressionQuery = " TO_DATE('" + new Date(DosFrom.value.trim()).format("dd-MMM-yyyy") + "') BETWEEN q.dos_from AND q.dos_to  ";
                    }
                }
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (DosTo.value != "") {
                if (DosTo.value.indexOf("%") >= 0) {
                    FilterExpressionQuery = " TO_CHAR(DosTo,'MM-DD-YYYY') LIKE '" + DosTo.value.trim() + "'";
                }
                else {
                    if (DosTo.value.length >= 6) {
                        FilterExpressionQuery = " TO_DATE('" + new Date(DosTo.value.trim()).format("dd-MMM-yy") + "') BETWEEN q.dos_from AND q.dos_to  ";
                    }
                    else if (DosTo.value.length == 10) {
                        FilterExpressionQuery = " TO_DATE('" + new Date(DosTo.value.trim()).format("dd-MMM-yyyy") + "') BETWEEN q.dos_from AND q.dos_to  ";
                    }
                }
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (TotalCharge.value != "") {
                FilterExpressionQuery = getFilterQuery("TotalCharge", TotalCharge.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("TotalCharge").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (ClaimRef.value != "") {
                FilterExpressionQuery = getFilterQuery("ClaimRef", ClaimRef.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("ClaimRef").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (ProviderFirstName.value != "") {
                FilterExpressionQuery = getFilterQuery("ProviderFirstName", ProviderFirstName.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("ProviderFirstName").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (StatusCode.value != "") {
                FilterExpressionQuery = getFilterQuery("StatusCode", StatusCode.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("StatusCode").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (PlnTypCode.value != "") {
                FilterExpressionQuery = getFilterQuery("PlnTypCode", PlnTypCode.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("PlnTypCode").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (ProviderSSN.value != "") {
                FilterExpressionQuery = getFilterQuery("ProviderSSN", ProviderSSN.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("ProviderSSN").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (ReceivedDate.value != "") {
                FilterExpressionQuery = getFilterQuery("ReceivedDate", new Date(ReceivedDate.value.trim()).format("dd-MMM-yyyy"), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("ReceivedDate").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (RepricedDate.value != "") {
                FilterExpressionQuery = getFilterQuery("RepricedDate", new Date(RepricedDate.value.trim()).format("dd-MMM-yyyy"), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("RepricedDate").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (GrpNum.value != "") {
                FilterExpressionQuery = getFilterQuery("GrpNum", GrpNum.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("GrpNum").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (AccLvl.value != "") {
                FilterExpressionQuery = getFilterQuery("AccLvl", AccLvl.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("AccLvl").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (orig_claim_ref.value != "") {
                FilterExpressionQuery = getFilterQuery("orig_claim_ref", orig_claim_ref.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("orig_claim_ref").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (adj_claim_ref.value != "") {
                FilterExpressionQuery = getFilterQuery("adj_claim_ref", adj_claim_ref.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("adj_claim_ref").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (repr_claim_ref.value != "") {
                FilterExpressionQuery = getFilterQuery("repr_claim_ref", repr_claim_ref.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("repr_claim_ref").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (flex_claim_ref.value != "") {
                FilterExpressionQuery = getFilterQuery("flex_claim_ref", flex_claim_ref.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("flex_claim_ref").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (InsuredSSN.value != "") {
                FilterExpressionQuery = getFilterQuery("InsuredSSN", InsuredSSN.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("InsuredSSN").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (InsuredMemberId.value != "") {
                FilterExpressionQuery = getFilterQuery("InsuredMemberId", InsuredMemberId.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("InsuredMemberId").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (InsuredLastName.value != "") {
                FilterExpressionQuery = getFilterQuery("InsuredLastName", InsuredLastName.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("InsuredLastName").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (InsuredFirstName.value != "") {
                FilterExpressionQuery = getFilterQuery("InsuredFirstName", InsuredFirstName.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("InsuredFirstName").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (FrmTypCode.value != "") {
                FilterExpressionQuery = getFilterQuery("FrmTypCode", FrmTypCode.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("FrmTypCode").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (ediRef.value != "") {
                FilterExpressionQuery = getFilterQuery("ediRef", ediRef.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("ediRef").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (EdiSource.value != "") {
                FilterExpressionQuery = getFilterQuery("EdiSource", EdiSource.value.trim(), rgClaimHdrs.get_masterTableView().getColumnByUniqueName("EdiSource").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            return l_filterExpression;
        }

        function getFilterQuery(fieldName, FieldValue, filterFunction) {
            var FilterExpressionVal = "";
            var strExpression;
            switch (filterFunction) {
                case "NoFilter":
                    FilterExpressionVal = "1 = 1";
                    break;
                case "Contains":
                    if (FieldValue != "") {
                        FilterExpressionVal = String.format(" {0} LIKE '%{1}%' ", fieldName, FieldValue);
                        break;
                    }
                case "DoesNotContain":
                    if (FieldValue != "") {
                        FilterExpressionVal = String.format(" {0} NOT LIKE '%{1}%' ", fieldName, FieldValue);
                        break;
                    }
                case "StartsWith":
                    if (FieldValue != "") {
                        FilterExpressionVal = String.format(" {0} LIKE '{1}%' ", fieldName, FieldValue);
                        break;
                    }
                case "EndsWith":
                    if (FieldValue != "") {
                        FilterExpressionVal = String.format(" {0} LIKE '%{1}' ", fieldName, FieldValue);
                        break;
                    }
                case "EqualTo":
                    if (FieldValue != "") {
                        FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                        break;
                    }
                case "NotEqualTo":
                    if (FieldValue != "") {
                        FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                        break;
                    }
                case "GreaterThan":
                    if (FieldValue != "") {
                        FilterExpressionVal = String.format(" {0} > '{1}' ", fieldName, FieldValue);
                        break;
                    }
                case "LessThan":
                    if (FieldValue != "") {
                        FilterExpressionVal = String.format(" {0} < '{1}' ", fieldName, FieldValue);
                        break;
                    }
                case "GreaterThanOrEqualTo":
                    if (FieldValue != "") {
                        FilterExpressionVal = String.format(" {0} >= '{1}' ", fieldName, FieldValue);
                        break;
                    }
                case "LessThanOrEqualTo":
                    if (FieldValue != "") {
                        FilterExpressionVal = String.format(" {0} <= '{1}' ", fieldName, FieldValue);
                        break;
                    }
                case "Between":
                    if (FieldValue != "") {
                        strExpression = FieldValue.split(" ")
                        FilterExpressionVal = String.format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression[0], strExpression[1]);
                        break;
                    }
                case "NotBetween":
                    if (FieldValue != "") {
                        strExpression = FieldValue.split(" ")
                        FilterExpressionVal = String.format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression[0], strExpression[1]);
                        break;
                    }
                case "IsEmpty":
                    if (FieldValue != "") {
                        FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                        break;
                    }
                case "NotIsEmpty":
                    if (FieldValue != "") {
                        FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                        break;
                    }
                case "IsNull":
                    if (FieldValue != "") {
                        FilterExpressionVal = String.format(" {0} IS NULL ", fieldName);
                        break;
                    }
                case "NotIsNull":
                    if (FieldValue != "") {
                        FilterExpressionVal = String.format(" NOT {0} IS NULL ", fieldName);
                        break;
                    }
            }
            return FilterExpressionVal;
        }
        function GetClmHdrSuccess(claimHdrsList) {
            
            var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID %>");

            if (claimHdrsList.length > 0) {
                if (claimHdrsList[0].ErrMsg == "SUCCESS") {
                    rgClaimHdrs.get_masterTableView().set_virtualItemCount(claimHdrsList[0].RowCount);
                    rgClaimHdrs.get_masterTableView().set_dataSource(claimHdrsList);
                    rgClaimHdrs.get_masterTableView().dataBind();
                    rgClaimHdrs_GridCreated(rgClaimHdrs, '');
                }
                else {
                    alert(claimHdrsList[0].ErrMsg);
                }
            }
            else {               
                ClmHdrEmptyGrid();
                ClaimDetailsEmptyGrid();
                ChkDetailsEmptyGrid();
                RefundReqEmptyGrid();
                RMIEmptyGrid();
                DiagnosisEmptyGrid();
                var rtsClaimsQuery = $find("<%= rtsClaimsQuery.ClientID %>")
                var EOBtab = rtsClaimsQuery.findTabByValue("EOB");
                var MBItab = rtsClaimsQuery.findTabByValue("MBI");
                var ClmDettab = rtsClaimsQuery.findTabByValue("CLAIMDETAILS");
                var Diag = rtsClaimsQuery.findTabByValue("DIAGNOSIS");
                var selTab = rtsClaimsQuery.get_selectedTab().get_value();
                if (selTab == "EOB" || selTab == "MBI") {
                    ClmDettab.set_selected(true);
                }

                EOBtab.set_visible(false);
                MBItab.set_visible(false);
                Diag.set_visible(false);
                document.getElementById("<%= lblTotalCharge.ClientID %>").innerHTML = "";
                document.getElementById("<%= lblTotalPaid.ClientID %>").innerHTML = "";
                ClmHdrId = "";
                document.getElementById("<%= hfclaimhdrID.ClientID %>").value = "";
            }
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
        }

        function GetClmHdrFailure(result) {
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
            alert(result.get_message());
        }

        function ClmHdrEmptyGrid() {       
            var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID %>");
            rgClaimHdrs.get_masterTableView().clearSelectedItems();
            rgClaimHdrs.get_masterTableView().set_virtualItemCount(0);
            rgClaimHdrs.get_masterTableView().set_dataSource(new Array());
            rgClaimHdrs.get_masterTableView().dataBind();
            rgClaimHdrs_GridCreated(rgClaimHdrs, '');
        }

        function rgClaimHdrs_OnRowDataBound(sender, args) {
            var rgClaimHdrs = $find(sender.get_id());
            var ComFlag = args.get_dataItem()["ComFlag"];
            var EdiNwFlag = args.get_dataItem()["EdiNwFlag"];
            var FrmTypId = args.get_dataItem()["FrmTypId"];
            var claimNum = args.get_dataItem()["ClaimRef"];
            var l_refundFrmTypId = document.getElementById("<%= hfRefundFrmTypId.ClientID %>").value;
            var color = args.get_dataItem()["color"];
            var Count = args.get_dataItem()["Count"];
            var ClaimRef = args.get_item().get_cell("ClaimRef");
            var StatusCode = args.get_item().get_cell("StatusCode");

            args.get_item().get_cell("PatientLastName").title = args.get_dataItem()["PatientLastName"];
            args.get_item().get_cell("ProviderLastName").title = args.get_dataItem()["ProviderLastName"];
            var reprClmCount = args.get_dataItem()["reprClmCount"];
            if (parseInt(reprClmCount) > 1) {
                alert("chk_Pkg.get_repr_claim_ref: Too many ''REPROCESS'' claims returned.");
            }
            //             Create checkbox here to avoid page size problem in client side
            var chkControl = document.createElement("input");
            chkControl.type = "checkbox";
            chkControl.disabled = true;
            chkControl.style.height = '10px';
            chkControl.style.width = '10px';
            var chkNet = document.createElement("input");
            chkNet.type = "checkbox";
            chkNet.disabled = true;
            chkNet.style.height = '10px';
            chkNet.style.width = '10px';

            if (ComFlag == "Y") {
                chkControl.checked = true;
            }
            else {
                chkControl.checked = false;
            }

            if (EdiNwFlag == "Y") {
                chkNet.checked = true;
            }
            else {
                chkNet.checked = false;
            }

            if (args.get_item().get_cell("ComFlag").children.length >= 1) {
                args.get_item().get_cell("ComFlag").removeChild(args.get_item().get_cell("ComFlag").childNodes[1]);
            }
            args.get_item().get_cell("ComFlag").appendChild(chkControl);

            if (args.get_item().get_cell("EdiNwFlag").children.length >= 1) {
                args.get_item().get_cell("EdiNwFlag").removeChild(args.get_item().get_cell("EdiNwFlag").childNodes[1]);
            }
            args.get_item().get_cell("EdiNwFlag").appendChild(chkNet);

            ClaimRef.style.backgroundColor = "";
            ClaimRef.style.color = "";

            if (color == "BLACK_ON_GRAY") {
                ClaimRef.style.backgroundColor = "#808080";
            }

            if (color == "WHITE_ON_DARKRED") {
                ClaimRef.style.backgroundColor = "#8B0000";
                ClaimRef.style.color = "white";
            }

            if (color == "WHITE_ON_BLACK") {
                ClaimRef.style.backgroundColor = "#000000";
                ClaimRef.style.color = "white";
            }

            if (color == "BLACK_ON_LIGHTYELLOW") {
                ClaimRef.style.backgroundColor = "#FFFFAD";
            }

            if (color == "WHITE_ON_BLACK_Rev") {
                ClaimRef.style.backgroundColor = "#000000";
                ClaimRef.style.color = "white";
            }

            if (color == "UNKNOWN") {
                $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
                alert("Claims_Query: Color_Code: Unknown Child type");
            }

            if (color == "BLACK_ON_LIGHTMAGENTA") {
                ClaimRef.style.backgroundColor = "#FFBBFF";

            }

            if (color == "BLACK_ON_LIGHTGREEN") {
                ClaimRef.style.backgroundColor = "#90EE90";
            }

            if (color == "WHITE_ON_BLUE") {
                ClaimRef.style.backgroundColor = "#4C4CFF";
                ClaimRef.style.color = "white";
            }

            StatusCode.style.backgroundColor = "";
            StatusCode.style.color = "";
            var cnt = parseInt(Count);

            if (cnt > 0) {
                StatusCode.style.backgroundColor = "#FFBBFF";
            }
        }
        function rgClaimHdrs_OnDataBound(sender, args) {
            var rgClaimHdrs = $find("<%=rgClaimHdrs.ClientID%>").get_masterTableView();
            if (rgClaimHdrs.get_dataItems().length > 0) {
                rgClaimHdrs.selectItem(0);
            }
        }

        var Paramterlist;
        var GrpId = "";
        var provider_pty_id = "";
        var gender = "";
        var marital_status = "";
        var birth_date = "";
        var PatientSSN = "";
        var PatientMemberId = "";
        var PatientFirstName = "";
        var PatientLastName = "";
        var EOBRecCount = "";
        var FlexRecCount = "";

        var SameRowSelected = "NO";
        function rgClaimHdrs_OnRowClick(sender, args) {
            if (args.get_itemIndexHierarchical() == sender.get_masterTableView().get_selectedItems()[0].get_itemIndex()) {
                SameRowSelected = "YES";
            }
            else {
                SameRowSelected = "NO";
            }
        }

        function rgClaimHdrs_OnRowSelected(sender, args) {
            ClmHdrId = args.getDataKeyValue("ClmHdrId");
            PatientPtyId = args.getDataKeyValue("PatientPtyId");
            GrpId = args.getDataKeyValue("GrpId");
            provider_pty_id = args.getDataKeyValue("provider_pty_id");
            gender = args.getDataKeyValue("gender");
            marital_status = args.getDataKeyValue("marital_status");
            birth_date = args.getDataKeyValue("birth_date");
            PatientSSN = args.getDataKeyValue("PatientSSN");
            PatientMemberId = args.getDataKeyValue("PatientMemberId");
            PatientFirstName = args.getDataKeyValue("PatientFirstName");
            PatientLastName = args.getDataKeyValue("PatientLastName");
            EOBRecCount = args.getDataKeyValue("EOBRecCount");
            FlexRecCount = args.getDataKeyValue("FlexRecCount");
            document.getElementById("<%= hfclaimhdrID.ClientID %>").value = args.getDataKeyValue("ClmHdrId");
            if (eobReport == "yes") {
                var clmProcessed = "";
                var rgCheckDetails = $find("<%= rgCheckDetails.ClientID %>").get_masterTableView();
                wsClaims.GetEOBReportDet(args.getDataKeyValue("ClmHdrId"), "YES", GetEOBRepSuccess, GetEOBRepFailure);
                function GetEOBRepSuccess(returnvalue) {
                    if (returnvalue != null) {
                        var result = returnvalue.split("|");
                        if (result[0] == "SUCCESS") {
                            clmProcessed = result[1];
                            ChkBatID = result[2];
                            EraBatId = result[3];
                        }
                        else {
                            alert(result[0]);
                            return false;
                        }
                    }

                    //Added by M.Ushanandhini on(12-09-2016) To generate the RMI Report - Begin
                    if (args.getDataKeyValue("ClmHdrId") != "") {
                        if (args.getDataKeyValue("FrmTypId") == document.getElementById("<%= hfRefundFrmTypId.ClientID %>").value) {
                            alert("Refund Claims do not have an EOB.");
                        }
                        else if (args.getDataKeyValue("ProMethod") == "P") {
                            Parameterlist = "+P_CLM_HDR_ID=" + args.getDataKeyValue("ClmHdrId");
                            CallReport("eob_estimate", Parameterlist);
                        }
                        else if ((EraBatId != "") && (ChkBatID != "")) {
                            Parameterlist = "+P_INS_PTY_ID=" + args.getDataKeyValue("InsPtyId") + "+P_ERA_BAT_ID=" + EraBatId;
                            CallReport("eob_med", Parameterlist);
                        }
                        else if (ChkBatID != "") {
                            Parameterlist = "+P_INS_PTY_ID=" + args.getDataKeyValue("InsPtyId") + "+P_CHK_BAT_ID=" + ChkBatID;
                            CallReport("eob_med", Parameterlist);
                        }
                        else if ((clmProcessed == "TRUE") && args.getDataKeyValue("StatusCode") != "CANCEL") {
                            Parameterlist = "+P_CLM_HDR_ID=" + args.getDataKeyValue("ClmHdrId");
                            CallReport("eob_trial", Parameterlist);
                        }
                        else {
                            alert("The claim is not processed yet");
                        }
                    }
                }

                function GetEOBRepFailure(result) {
                    $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
                    alert(result.get_message());
                }

            }
            eobReport = "";
            var rtsClaimsQuery = $find("<%= rtsClaimsQuery.ClientID %>");
            var EOBtab = rtsClaimsQuery.findTabByValue("EOB");
            var MBITab = rtsClaimsQuery.findTabByValue("MBI");
            var ClmDettab = rtsClaimsQuery.findTabByValue("CLAIMDETAILS");
            var selTab = rtsClaimsQuery.get_selectedTab().get_value();
            var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID%>").get_masterTableView();
            var FrmTypCode = args.getDataKeyValue("FrmTypCode");                
            var Diag = rtsClaimsQuery.findTabByValue("DIAGNOSIS");

            if (EOBRecCount == "0") {
                EOBtab.set_visible(false);
                if (selTab == "EOB") {
                    ClmDettab.set_selected(true);
                }
            }
            else {
                EOBtab.set_visible(true);
            }

            if (FlexRecCount == "0") {
                MBITab.set_visible(false);
                if (selTab == "MBI") {
                    ClmDettab.set_selected(true);
                }
            }
            else {
                MBITab.set_visible(true);
            }
            if (FrmTypCode == "HCFA" || FrmTypCode == "SUPER" || FrmTypCode == "MEDVIV" || FrmTypCode == "UB92") {
                Diag.set_visible(true);
            }
            else {
                Diag.set_visible(false);
            }

            if (SameRowSelected == "NO") {
                if (selTab == "CLAIMDETAILS") {
                    BindClmDetailsGrid(ClmHdrId);
                }
                else if (selTab == "CHECKDETAILS") {
                    BindChkDetailsGrid(ClmHdrId);
                }
                else if (selTab == "REFUNDREQUESTS") {
                    BindRefundReqGrid(ClmHdrId);
                }
                else if (selTab == "RMI") {
                    BindRMIGrid(ClmHdrId);
                }
                else if (selTab == "DIAGNOSIS") {
                    if (FrmTypCode == "HCFA" || FrmTypCode == "SUPER" || FrmTypCode == "MEDVIV" || FrmTypCode == "UB92") {
                        BindDiagnosisGrid(ClmHdrId);
                    }
                    else {
                        ClmDettab.set_selected(true);
                    }
                }
                else if (selTab == "EOB") {
                    BindEOBGrid(ClmHdrId);
                }
                else if (selTab == "MBI") {
                    BindMBIGrid(ClmHdrId);
                }
            }
        }
        //End
        //---------------------------Claim Hdrs-End ----------------------------//

        // To call the Report  - Begin 
        function CallReport(ReportName, Param) {
            if (ReportName == "eob_trial" || ReportName == "rmi_letter" || ReportName == "rpt_ref_req_new" || ReportName == "eob_med" || ReportName == "eob_estimate" || ReportName == "check" || ReportName == "ACH") {
                var trdxReportName;
                if (ReportName == "eob_trial") {
                    trdxReportName = "EobTrial";
                }
                else if (ReportName == "rmi_letter") {
                    trdxReportName = "RmiLetter";
                }
                else if (ReportName == "rpt_ref_req_new") {
                    trdxReportName = "RptRefReqNew";
                }
                else if (ReportName == "eob_med") {
                    trdxReportName = "EobMed";
                }
                else if (ReportName == "eob_estimate") {
                    trdxReportName = "EobEstimate";
                }
                else if (ReportName == "check") {
                    trdxReportName = "Check";
                }
                else if (ReportName == "ACH") {
                    trdxReportName = "ACH";
                }
                //Report Conversion
                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                // If NewTechnolgy and rdf radio buttons are created
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                if (ReportName == "rmi_letter") {
                                    var trdxparamlist = "+P_RMI_HDR_ID=" + $find("<%= rgRMI.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("RMINo") + "+P_VIEW_ONLY=Y";
                                    Param = trdxparamlist;
                                }
                                else if (ReportName == "eob_med") {
                                     Param = Parameterlist;
                                    }
                                else if (ReportName == "check") {
                                    Param = Param + "+P_CHK_REG_ID=" + $find("<%= rgCheckDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ChkRegId") + "+P_PRINT_CHECK_STUBS=Y+P_PRINT_ZERO_DOLLAR_FLEX_CHECK=N";
                                }
                                wsClaims.RunClaimsEntryReport(Param, trdxReportName, RunReportsSuccess, RunReportsFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName(ReportName, "PDF", Param, RunReportsSuccess, RunReportsFailure);
                                break;
                            }
                        }

                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName(ReportName, "PDF", Param, RunReportsSuccess, RunReportsFailure);
                    }
                    else {
                        if (ReportName == "rmi_letter") {
                            var trdxparamlist = "+P_RMI_HDR_ID=" + $find("<%= rgRMI.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("RMINo") + "+P_VIEW_ONLY=Y";
                            Param = trdxparamlist;
                        }
                        else if (ReportName == "eob_med") {                           
                            Param = Parameterlist;
                        }
                        else if (ReportName == "check") {
                            Param = Param + "+P_CHK_REG_ID=" + $find("<%= rgCheckDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ChkRegId") + "+P_PRINT_CHECK_STUBS=Y+P_PRINT_ZERO_DOLLAR_FLEX_CHECK=N";
                        }
                        wsClaims.RunClaimsEntryReport(Param, trdxReportName, RunReportsSuccess, RunReportsFailure);
                    }
                }
            }
            else {
                wsBackStage.GetReportFileName(ReportName, "PDF", Param, RunReportsSuccess, RunReportsFailure);
            }
        }
        function RunReportSuccess(retval) {
           if (retval.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                $find("<%= rbFile.ClientID %>").click();
              
            }
            else {
                alert(retval.split("|")[1]);
                 $find('<%= ralpclmHdrGrid.ClientID %>').hide('<%= tblCQuery.ClientID %>');
            }
             $find('<%= ralpclmHdrGrid.ClientID %>').hide('<%= tblCQuery.ClientID %>');
        }
        function RunReportFailure(retval) {
                $find('<%= ralpclmHdrGrid.ClientID %>').hide('<%= tblCQuery.ClientID %>');
                alert(retval.get_message());
        }
        // End
        // Added  by S.Naveen kumar  on  22-Jun-2020 
       function RunReportsSuccess(retval) {
          if (retval.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                $find("<%= rbFile.ClientID %>").click();
              
            }
            else {
                alert(retval.split("|")[0]);
                 $find('<%= ralpclmHdrGrid.ClientID %>').hide('<%= tblCQuery.ClientID %>');
            }
             $find('<%= ralpclmHdrGrid.ClientID %>').hide('<%= tblCQuery.ClientID %>');
        }
        function RunReportsFailure(retval) {
                $find('<%= ralpclmHdrGrid.ClientID %>').hide('<%= tblCQuery.ClientID %>');
                alert(retval.get_message());
        }
        function rtsClaimsQuery_OnClientTabSelected(sender, args) {
            var selTab = sender.get_selectedTab().get_value();
            var ClmHdrLen = $find('<%= rgClaimHdrs.ClientID %>').get_masterTableView().get_dataItems().length;            
            if (selTab == "CLAIMDETAILS") {
                if (ClmHdrLen > 0) {
                    BindClmDetailsGrid(ClmHdrId);
                }
                else {
                    ClaimDetailsEmptyGrid();
                }
            }

            else if (selTab == "CHECKDETAILS") {
                if (ClmHdrLen > 0) {
                    BindChkDetailsGrid(ClmHdrId);
                } else {
                    ChkDetailsEmptyGrid();
                }
            }

            else if (selTab == "REFUNDREQUESTS") {
                if (ClmHdrLen > 0) {
                    BindRefundReqGrid(ClmHdrId);
                }
                else {
                    RefundReqEmptyGrid();
                }
            }

            else if (selTab == "RMI") {
                if (ClmHdrLen > 0) {
                    BindRMIGrid(ClmHdrId);
                }
                else {
                    RMIEmptyGrid();
                }
            }
            else if (selTab == "DIAGNOSIS") {               
                    if (ClmHdrLen > 0) {
                        BindDiagnosisGrid(ClmHdrId);
                    }
                    else {
                        DiagnosisEmptyGrid();
                    }             
            }

            else if (selTab == "EOB") {
                BindEOBGrid(ClmHdrId);
            }

            else if (selTab == "MBI") {
                BindMBIGrid(ClmHdrId);
            }
        }
        //---------------------------Claim Details-Begin-----------------------------------//

        function rgClaimDetails_OnCommand(sender, args) {
            args.set_cancel(true);
            BindClmDetailsGrid(ClmHdrId);
        }

        function BindClmDetailsGrid(ClmHdrId) {
            if (attchLoad == "NO" && notesLoad == "NO"&&historyLoad=="NO") {
                $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
            }
            attchLoad = "NO";
            notesLoad = "NO";
            historyLoad = "NO";
            sortExpressionsAsSQL = $find("<%= rgClaimDetails.ClientID %>").get_masterTableView().get_sortExpressions().toString();
            wsClaims.GetClaimDetails(ClmHdrId, sortExpressionsAsSQL, GetClmDetailSuccess, GetClmDetailFailure);
            return false;
        }

        function GetClmDetailSuccess(ClmDetailList) {
            var rgClaimDetails = $find("<%= rgClaimDetails.ClientID %>");
            var FrmTypCode = $find("<%= rgClaimHdrs.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("FrmTypCode");
            var claimDetailGrid = rgClaimDetails.get_masterTableView();
            var colRemarkCode = claimDetailGrid.getColumnByUniqueName("remark_code");
            claimDetailGrid.hideColumn(colRemarkCode.get_element().cellIndex);
            if (FrmTypCode == "HCFA" || FrmTypCode == "SUPER" || FrmTypCode == "MEDVIV") {
                claimDetailGrid.showColumn(colRemarkCode.get_element().cellIndex);
             }
            if (FrmTypCode == "UB92") {
                claimDetailGrid.showColumn(colRemarkCode.get_element().cellIndex);
             }
            if (FrmTypCode == "HCFA" || FrmTypCode == "SUPER" || FrmTypCode == "MEDVIV" || FrmTypCode == "UB92") {
                document.getElementById("<%= tdTotal.ClientID %>").style.width = "257px";
            }
            else {
                document.getElementById("<%= tdTotal.ClientID %>").style.width = "190px";
            }                 
              
            if (ClmDetailList.length > 0) {
                if (ClmDetailList[0].ErrMsg == "SUCCESS") {
                    rgClaimDetails.get_masterTableView().set_virtualItemCount(ClmDetailList[0].RowCount);
                    rgClaimDetails.get_masterTableView().set_dataSource(ClmDetailList);
                    rgClaimDetails.get_masterTableView().dataBind();
                    rgClaimHdrs_GridCreated(rgClaimDetails, '');
                }
                else {
                    alert(ClmDetailList[0].ErrMsg);
                }
            }
            else {
                ClaimDetailsEmptyGrid();
                document.getElementById("<%= lblTotalCharge.ClientID %>").innerHTML = "";
                document.getElementById("<%= lblTotalPaid.ClientID %>").innerHTML = "";
            }
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
        }

        function GetClmDetailFailure(result) {
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
            alert(result.get_message());
        }

        function ClaimDetailsEmptyGrid() {
            var rgClaimDetails = $find("<%= rgClaimDetails.ClientID %>");
            rgClaimDetails.get_masterTableView().clearSelectedItems();
            rgClaimDetails.get_masterTableView().set_virtualItemCount(0);
            rgClaimDetails.get_masterTableView().set_dataSource(new Array());
            rgClaimDetails.get_masterTableView().dataBind();
            rgClaimHdrs_GridCreated(rgClaimDetails, '');
        }

        function rgClaimDetails_OnRowDataBound(sender, args) {
            document.getElementById("<%= lblTotalCharge.ClientID %>").innerHTML = args.get_dataItem()["totalAmtCharged"];
            document.getElementById("<%= lblTotalPaid.ClientID %>").innerHTML = args.get_dataItem()["totalPayment"];
            //Added By Kavitha N On 09-09-2019 - For showing Injury ID  
            var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
            var lnkInjIncId = args.get_item().findElement("lnkInjIncId");
            if (lnkInjIncId != null) {
                if (args.get_dataItem()["InjIncId"] != null) {
                    args.get_item().findElement("lnkInjIncId").innerHTML = args.get_dataItem()["InjIncId"];
                    args.get_item().findElement("lnkInjIncId").style.cursor = "";
                    args.get_item().findElement("lnkInjIncId").style.textDecoration = "underline"
                    args.get_item().findElement("lnkInjIncId").style.color = "blue"
                    args.get_item().findElement("lnkInjIncId").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                }
                else {
                    args.get_item().findElement("lnkInjIncId").innerHTML = "";
                }                                
            }            
        }

        //Added By Kavitha N On 09-09-2019 - For showing Injury Details
        function lnkInjIncId_OnClientClick(sender) {              
            if (sender.innerHTML != "") {  
                var rgClaimDetails = $find("<%= rgClaimDetails.ClientID %>");
                var rowindex = sender.getAttribute("RowIndex");
                $find("<% =rgClaimDetails.ClientID %>").clearSelectedItems();
                rgClaimDetails.get_masterTableView().get_dataItems()[rowindex].set_selected(true);
                var PatientFirstName = $find("<% = rgClaimHdrs.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PatientFirstName");
                var PatientLastName = $find("<% = rgClaimHdrs.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PatientLastName");
                var birth_date = $find("<% = rgClaimHdrs.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("birth_date");
                var gender = $find("<% = rgClaimHdrs.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("gender");
                var DOSFrom = "";
                var DOSTo = "";
                var clmDetID = "";
                if (gender == "M") {
                    gender = "MALE"
                }
                else {
                        gender = "FEMALE"
                    }
                var MemberName = PatientLastName + "," + PatientFirstName + " : " + birth_date + " , " + gender + DOSFrom + DOSTo + clmDetID ;
                getInjuryDetails(sender.innerHTML,MemberName );
                $find("<%= ucInjuryDetails.ClientID %>" + "_rwInjury").show();                
                document.getElementById("<%= ucInjuryDetails.ClientID %>" + "_rwInjury_C_lblInjuryID").style.display = "none";
                document.getElementById("<%= ucInjuryDetails.ClientID %>" + "_rwInjury_C_rcbInjuryID").style.display = "none";
                document.getElementById("<%= ucInjuryDetails.ClientID %>" + "_rwInjury_C_rbInjSelect").style.display = "none";                
                 return false;
            }
            else {
                return false;
            }
        }

        function rbClmDetAttachment_OnClientClicked(sender, args) {
            var plnId = "";
            var grpId = "";
            if (ClmHdrId != "") {
                var rgClaimDetails = $find("<%= rgClaimDetails.ClientID %>");
                if (rgClaimDetails.get_masterTableView().get_selectedItems().length > 0) {
                    plnId = rgClaimDetails.get_masterTableView().get_selectedItems()[0].getDataKeyValue("plnId");
                    grpId = rgClaimDetails.get_masterTableView().get_selectedItems()[0].getDataKeyValue("grpId");
                }
                if (plnId == null) {
                    plnId = "";
                }
                if (grpId == null) {
                    grpId = "";
                }
                // Added Vijayalakshmi on 12-Dec-2016-ucAttachment changed to ucClientAttachment
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfClmHdrId").value = ClmHdrId;
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "CLM_HDR_ID";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "Y";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfGrpId").value = grpId;
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPlnId").value = plnId;
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPtyId").value = PatientPtyId;
                $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                GetBindAttachments();
                return false;
            }
            else {
                alert("Please select a claim");
            }
        }

        //---------------------------Claim Details-End-----------------------------------//

        //---------------------------Check Register-Begin-----------------------------------//

        function rgCheckDetails_OnCommand(sender, args) {
            args.set_cancel(true);
            BindChkDetailsGrid(ClmHdrId);
        }

        function BindChkDetailsGrid(ClmHdrId) {
            if (attchLoad == "NO" && notesLoad == "NO") {
                $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
            }
            attchLoad = "NO";
            notesLoad = "NO";
            sortExpressionsAsSQL = $find("<%= rgCheckDetails.ClientID %>").get_masterTableView().get_sortExpressions().toString();
            wsClaims.GetChkDetails(ClmHdrId, sortExpressionsAsSQL, GetChkDetailSuccess, GetChkDetailFailure);
            return false;
        }

        function GetChkDetailSuccess(ChkDetailList) {
            var rgCheckDetails = $find("<%= rgCheckDetails.ClientID %>");
              if (ChkDetailList.length > 0) {
                if (ChkDetailList[0].ErrMsg == "SUCCESS") {
                    rgCheckDetails.get_masterTableView().set_virtualItemCount(ChkDetailList[0].RowCount);
                    rgCheckDetails.get_masterTableView().set_dataSource(ChkDetailList);
                    rgCheckDetails.get_masterTableView().dataBind();
                    rgClaimHdrs_GridCreated(rgCheckDetails, '');
                }
                else {
                    alert(ChkDetailList[0].ErrMsg);
                }
            }
            else {
                ChkDetailsEmptyGrid();
            }
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
        }

        function GetChkDetailFailure(result) {
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
            alert(result.get_message());
        }

        function ChkDetailsEmptyGrid() {
            var rgCheckDetails = $find("<%= rgCheckDetails.ClientID %>");
            rgCheckDetails.get_masterTableView().clearSelectedItems();
            rgCheckDetails.get_masterTableView().set_virtualItemCount(0);
            rgCheckDetails.get_masterTableView().set_dataSource(new Array());
            rgCheckDetails.get_masterTableView().dataBind();
            rgClaimHdrs_GridCreated(rgCheckDetails, '');
        }

        function rgCheckDetails_OnRowDataBound(sender, args) {
            var lblCCMemo = document.createElement("span");            
            if (args.get_item().get_cell("CCMemo").children.length >= 1) {
                args.get_item().get_cell("CCMemo").removeChild(args.get_item().get_cell("CCMemo").childNodes[1]);
            }
            args.get_item().get_cell("CCMemo").appendChild(lblCCMemo);

            var CkhDetView = document.createElement("input");
            CkhDetView.src = "../Picture/ViewIcon.png";
            CkhDetView.type = "image";
            CkhDetView.style.height = '12px';
            CkhDetView.style.width = '15px';
            CkhDetView.title = "View";
            CkhDetView.setAttribute("onclick", "imgChkView_OnClientClick(this); return false;");
            if (args.get_item().get_cell("CkhDetailView").children.length >= 1) {
                args.get_item().get_cell("CkhDetailView").removeChild(args.get_item().get_cell("CkhDetailView").childNodes[1]);
            }
            args.get_item().get_cell("CkhDetailView").appendChild(CkhDetView);

            var MemoCnt = args.get_dataItem()["MemoCnt"];
            if (MemoCnt == "1") {
                BindCCMemo(lblCCMemo);
            }
            else {
                lblCCMemo.innerHTML = "";
            }

        }

        function BindCCMemo(lblCCMemo) {
            wsClaims.GetCCMemo(ClmHdrId, GetCCMemoSuccess, GetCCMemoFailure);
            return false;

            function GetCCMemoSuccess(CCMemo) {
                if (CCMemo != null) {
                    lblCCMemo.innerHTML = CCMemo;
                }
            }

            function GetCCMemoFailure(result) {
                $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
                alert(result.get_message());
            }
        }

        //Added by M.Ushanandhini on(12-08-2016) To generate the RMI Report - Begin
        function imgChkView_OnClientClick(sender) {
            var ChkRegId = "";
            var ChkRegType = "";
            var EraTxnId = "";
            var EraBatId =  "";
            var rowindex = sender.parentNode.parentNode.rowIndex;
            var rgCheckDetails = $find("<%= rgCheckDetails.ClientID %>").get_masterTableView();
            if (rgCheckDetails.get_dataItems().length > 0) {
                rgCheckDetails.selectItem(rowindex - 1);
            }
            if (rgCheckDetails.get_selectedItems()[0].getDataKeyValue("ChkRegId") != null) {
                ChkRegId = rgCheckDetails.get_selectedItems()[0].getDataKeyValue("ChkRegId");
            }
            if (rgCheckDetails.get_selectedItems()[0].getDataKeyValue("ChkRegType") != null) {
                ChkRegType = rgCheckDetails.get_selectedItems()[0].getDataKeyValue("ChkRegType");
            }
            if (rgCheckDetails.get_selectedItems()[0].getDataKeyValue("EraTxnId") != null) {
                EraTxnId = rgCheckDetails.get_selectedItems()[0].getDataKeyValue("EraTxnId");
            }
            if (ChkRegId != "" && (ChkRegType == "PAYMENT") && EraTxnId == "") {
                $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
                wsClaims.GetprtbatID(ChkRegId, getprtbatidSuccess, getprtbatidFailure);
            }
            else if (ChkRegId != "" && (ChkRegType == "PAYMENT") && EraTxnId != "") {
                if (rgCheckDetails.get_selectedItems()[0].getDataKeyValue("EraBatId") != null) {
                    EraBatId = rgCheckDetails.get_selectedItems()[0].getDataKeyValue("EraBatId");
                }
                var paramlist = "+P_ERA_BAT_ID=" + EraBatId + "+P_ERA_TXN_ID=" + EraTxnId + "+P_PRINT_CHECK_STUBS=Y" + "+P_VIEW_ONLY=Y" + "+P_PRINT_ZERO_DOLLAR_FLEX_CHECK=N"
                CallReport("ACH", paramlist);
            }

        }

        function getprtbatidSuccess(retmsg) {
            var reportname;
            if (retmsg.split("|")[0] == "ERROR") {
                alert(retmsg.split("|")[1]);
                $find('<%= ralpclmHdrGrid.ClientID%>').hide('<%= tblCQuery.ClientID%>');
            }
            else if (retmsg.split("|")[0] == "SUCCESS") {
                var ChkDetSelectedItem = $find("<%= rgCheckDetails.ClientID %>").get_masterTableView().get_selectedItems()[0];
                var selchk = retmsg.split("|")[1];
                var BatchId = "";
                var BatchType = "";
                if (ChkDetSelectedItem.getDataKeyValue("BatchId") != null) {
                    BatchId = ChkDetSelectedItem.getDataKeyValue("BatchId");
                }
                if (ChkDetSelectedItem.getDataKeyValue("BatchType") != null) {
                    BatchType = ChkDetSelectedItem.getDataKeyValue("BatchType");
                }
                var paramlist = "+P_CHK_BAT_ID=" + BatchId + "+P_SEL_CHK=" + selchk + "+P_VIEW_ONLY=Y";
                if (BatchType == "CC_PAY")
                    reportname = "cc_prov_eob";
                else
                    reportname = "check";
                CallReport(reportname, paramlist);
            }
        }

        function getprtbatidFailure(retmsg) {
            $find("<%= ralpclmHdrGrid.ClientID%>").hide("<%= tblCQuery.ClientID%>");
            alert(retmsg.get_message());
        }
        //End

        //---------------------------Check Register-End-----------------------------------//

        //---------------------------Refund Request-Begin-----------------------------------//

        function BindRefundReqGrid(ClmHdrId) {
            if (attchLoad == "NO" && notesLoad == "NO") {
                $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
            }
            attchLoad = "NO";
            notesLoad = "NO";
            sortExpressionsAsSQL = $find("<%= rgRefundReq.ClientID %>").get_masterTableView().get_sortExpressions().toString();
            wsClaims.GetRefundReq(ClmHdrId, sortExpressionsAsSQL, GetRefundReqSuccess, GetRefundReqFailure);
            return false;
        }

        function GetRefundReqSuccess(RefundReqList) {
            var rgRefundReq = $find("<%= rgRefundReq.ClientID %>");

            if (RefundReqList.length > 0) {
                if (RefundReqList[0].ErrMsg == "SUCCESS") {
                    rgRefundReq.get_masterTableView().set_virtualItemCount(RefundReqList[0].RowCount);
                    rgRefundReq.get_masterTableView().set_dataSource(RefundReqList);
                    rgRefundReq.get_masterTableView().dataBind();
                    rgClaimHdrs_GridCreated(rgRefundReq, '');
                }
                else {
                    alert(RefundReqList[0].ErrMsg);
                }
            }
            else {
                RefundReqEmptyGrid();
            }
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
        }

        function GetRefundReqFailure(result) {
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
            alert(result.get_message());
        }



        function rgRefundReq_OnCommand(sender, args) {
            args.set_cancel(true);
            BindRefundReqGrid(ClmHdrId);
        }

        function rgRefundReq_OnRowDataBound(sender, args) {
            var RefundReqView = document.createElement("input");
            RefundReqView.src = "../Picture/ViewIcon.png";
            RefundReqView.type = "image";
            RefundReqView.style.height = '12px';
            RefundReqView.style.width = '15px';
            RefundReqView.title = "View";
            RefundReqView.setAttribute("onclick", "return imgViewRefundReq_OnClientClick(this); return false;");
            if (args.get_item().get_cell("RefundReqView").children.length >= 1) {
                args.get_item().get_cell("RefundReqView").removeChild(args.get_item().get_cell("RefundReqView").childNodes[1]);
            }
            args.get_item().get_cell("RefundReqView").appendChild(RefundReqView);
        }

        //Added by M.Ushanandhini on(12-08-2016) To generate the RMI Report - Begin
        function imgViewRefundReq_OnClientClick(sender) {
            var rowindex = sender.parentNode.parentNode.rowIndex;
            var rgRefundReqItems = $find("<%= rgRefundReq.ClientID%>").get_masterTableView().get_dataItems();

            if (rgRefundReqItems.length > 0) {
                $find("<%= rgRefundReq.ClientID%>").get_masterTableView().selectItem(rowindex - 1);
            }
            var PayEveHistId = $find("<%= rgRefundReq.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PayEveHistId");
            if (PayEveHistId != "" && PayEveHistId != null) {
                $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
                var paramlist = "+P_PAY_EVE_HIST_ID=" + PayEveHistId;
                CallReport("rpt_ref_req_new", paramlist);
            }
        }

        function RefundReqEmptyGrid() {
            var rgRefundReq = $find("<%= rgRefundReq.ClientID %>");
            rgRefundReq.get_masterTableView().clearSelectedItems();
            rgRefundReq.get_masterTableView().set_virtualItemCount(0);
            rgRefundReq.get_masterTableView().set_dataSource(new Array());
            rgRefundReq.get_masterTableView().dataBind();
            rgClaimHdrs_GridCreated(rgRefundReq, '');
        }

        //---------------------------Refund Request-End-----------------------------------//

        //---------------------------RMI-Begin-----------------------------------//

        function BindRMIGrid(ClmHdrId) {
            if (attchLoad == "NO" && notesLoad == "NO") {
                $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
            }
            attchLoad = "NO";
            notesLoad = "NO";
            sortExpressionsAsSQL = $find("<%= rgRMI.ClientID %>").get_masterTableView().get_sortExpressions().toString();
            wsClaims.GetRMI(ClmHdrId, sortExpressionsAsSQL, GetRMISuccess, GetRMIFailure);
            return false;
        }

        function GetRMISuccess(RMIList) {
            var rgRMI = $find("<%= rgRMI.ClientID %>");

            if (RMIList.length > 0) {
                if (RMIList[0].ErrMsg == "SUCCESS") {
                    rgRMI.get_masterTableView().set_virtualItemCount(RMIList[0].RowCount);
                    rgRMI.get_masterTableView().set_dataSource(RMIList);
                    rgRMI.get_masterTableView().dataBind();
                    rgClaimHdrs_GridCreated(rgRMI, '');
                }
                else {
                    alert(RMIList[0].ErrMsg);
                }
            }
            else {
                RMIEmptyGrid();
            }
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
        }

        function GetRMIFailure(result) {
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
            alert(result.get_message());
        }

        function rgRMI_OnCommand(sender, args) {
            args.set_cancel(true);
            BindRMIGrid(ClmHdrId);
        }

        function rgRMI_OnRowDataBound(sender, args) {
            var imgRMIView = document.createElement("input");
            imgRMIView.src = "../Picture/ViewIcon.png";
            imgRMIView.type = "image";
            imgRMIView.style.height = '12px';
            imgRMIView.style.width = '15px';
            imgRMIView.title = "View";
            imgRMIView.setAttribute("onclick", "return imgViewRMI_OnClientClick(this); return false;");
            if (args.get_item().get_cell("RMIView").children.length >= 1) {
                args.get_item().get_cell("RMIView").removeChild(args.get_item().get_cell("RMIView").childNodes[1]);
            }
            args.get_item().get_cell("RMIView").appendChild(imgRMIView);
        }

        function imgViewRMI_OnClientClick(sender) {
            var rowindex = sender.parentNode.parentNode.rowIndex;
            var rgRMI = $find("<%= rgRMI.ClientID%>").get_masterTableView();

            if (rgRMI.get_dataItems().length > 0) {
                rgRMI.selectItem(rowindex - 1);
            }
            var RMINo = $find("<%= rgRMI.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("RMINo");
            if (document.getElementById("<%= hfclaimhdrID.ClientID %>").value != "") {
                if (RMINo != "" && RMINo != null) {
                    $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
                    var paramlist = "+P_RMI_HDR_ID=" + RMINo;
                    CallReport("rmi_letter", paramlist);
                }
                else {
                    alert("Please select an RMI");
                }
            }
        }

        function RMIEmptyGrid() {
            var rgRMI = $find("<%= rgRMI.ClientID %>");
            rgRMI.get_masterTableView().clearSelectedItems();
            rgRMI.get_masterTableView().set_virtualItemCount(0);
            rgRMI.get_masterTableView().set_dataSource(new Array());
            rgRMI.get_masterTableView().dataBind();
            rgClaimHdrs_GridCreated(rgRMI, '');
        }

        //---------------------------RMI-End-----------------------------------//


        //---------------------------Diagnosis - Begin-----------------------------------//

        function rgDiag_OnCommand(sender, args) {
            
            var FrmTypCode = $find("<%= rgClaimHdrs.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("FrmTypCode");
            if (FrmTypCode == "HCFA" || FrmTypCode == "SUPER" || FrmTypCode == "MEDVIV" || FrmTypCode == "UB92" || args.get_commandName() == "Sort" ) {
                args.set_cancel(true);
                BindDiagnosisGrid(ClmHdrId);
            }
        }

        function BindDiagnosisGrid(ClmHdrId) {
            
            if (attchLoad == "NO" && notesLoad == "NO") {
                $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
            }
            attchLoad = "NO";
            notesLoad = "NO";
            var FrmTypCode = $find("<%= rgClaimHdrs.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("FrmTypCode");
            sortExpressionsAsSQL = $find("<%= rgDiag.ClientID%>").get_masterTableView().get_sortExpressions().toString();
            wsClaims.GetDiagnosis(ClmHdrId, FrmTypCode, sortExpressionsAsSQL, GetDiagSuccess, GetDiagFailure);
            return false;
        }

        function GetDiagSuccess(DiagList) {
            
            var rgDiag = $find("<%= rgDiag.ClientID%>");
            var FrmTypCode = $find("<%= rgClaimHdrs.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("FrmTypCode");
            var radGrid = $find('<%= rgDiag.ClientID%>');
            var table = radGrid.get_masterTableView();
            var colDesc = table.getColumnByUniqueName("description");
            var colSeq = table.getColumnByUniqueName("dxCodeSeq");
            var colDx = table.getColumnByUniqueName("enteredDxCode");
            var colDiagDesc = table.getColumnByUniqueName("diagDescription");          
            table.showColumn(colDesc.get_element().cellIndex);
            table.showColumn(colSeq.get_element().cellIndex);
            table.showColumn(colDx.get_element().cellIndex);
            table.showColumn(colDiagDesc.get_element().cellIndex);          
            if (FrmTypCode == "HCFA" || FrmTypCode == "SUPER" || FrmTypCode == "MEDVIV") {
                table.hideColumn(colDesc.get_element().cellIndex);               
            }
            if (FrmTypCode == "UB92") {
                table.hideColumn(colSeq.get_element().cellIndex);              
            }
            if (DiagList.length > 0) {
                if (DiagList[0].ErrMsg == "SUCCESS") {
                    rgDiag.get_masterTableView().set_virtualItemCount(DiagList[0].RowCount);
                    rgDiag.get_masterTableView().set_dataSource(DiagList);
                    rgDiag.get_masterTableView().dataBind();
                    rgClaimHdrs_GridCreated(rgDiag, '');
                    
                }
                else {
                    alert(DiagList[0].ErrMsg);
                }
            }
            else {
                DiagnosisEmptyGrid();
            }
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
        }

        function GetDiagFailure(result) {
            
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
            alert(result.get_message());
        }

        function DiagnosisEmptyGrid() {
            var rgDiag = $find("<%= rgDiag.ClientID%>");
            rgDiag.get_masterTableView().clearSelectedItems();
            rgDiag.get_masterTableView().set_virtualItemCount(0);
            rgDiag.get_masterTableView().set_dataSource(new Array());
            rgDiag.get_masterTableView().dataBind();
            rgClaimHdrs_GridCreated(rgDiag, '');
          }

        //---------------------------Diagnosis - End-----------------------------------//



        //---------------------------EOB-Begin-----------------------------------//

        function BindEOBGrid(ClmHdrId) {
            if (attchLoad == "NO" && notesLoad == "NO") {
                $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
            }
            attchLoad = "NO";
            notesLoad = "NO";
            sortExpressionsAsSQL = $find("<%= rgEOB.ClientID %>").get_masterTableView().get_sortExpressions().toString();
            wsClaims.GetEOBComment(ClmHdrId, sortExpressionsAsSQL, GetEOBCommentSuccess, GetEOBCommentFailure);
            return false;
        }

        function GetEOBCommentSuccess(EOBCommentList) {
            var rgEOB = $find("<%= rgEOB.ClientID %>");

            if (EOBCommentList.length > 0) {
                if (EOBCommentList[0].ErrMsg == "SUCCESS") {
                    rgEOB.get_masterTableView().set_virtualItemCount(EOBCommentList[0].RowCount);
                    rgEOB.get_masterTableView().set_dataSource(EOBCommentList);
                    rgEOB.get_masterTableView().dataBind();
                    rgClaimHdrs_GridCreated(rgEOB, '');
                }
                else {
                    alert(EOBCommentList[0].ErrMsg);
                }
            }
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
        }

        function GetEOBCommentFailure(result) {
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
            alert(result.get_message());
        }

        function rgEOB_OnCommand(sender, args) {
            args.set_cancel(true);
            BindEOBGrid(ClmHdrId);
        }

        function EOBEmptyGrid() {
            var rgEOB = $find("<%= rgEOB.ClientID %>");
            rgEOB.get_masterTableView().clearSelectedItems();
            rgEOB.get_masterTableView().set_virtualItemCount(0);
            rgEOB.get_masterTableView().set_dataSource(new Array());
            rgEOB.get_masterTableView().dataBind();
            rgClaimHdrs_GridCreated(rgEOB, '');
        }

        //---------------------------EOB-End-----------------------------------//

        //---------------------------MBI-Begin-----------------------------------//

        function BindMBIGrid(ClmHdrId) {
            if (attchLoad == "NO" && notesLoad == "NO") {
                $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
            }
            attchLoad = "NO";
            notesLoad = "NO";
            sortExpressionsAsSQL = $find("<%= rgMBI.ClientID %>").get_masterTableView().get_sortExpressions().toString();
            wsClaims.GetMBI(ClmHdrId, sortExpressionsAsSQL, GetMBICommentSuccess, GetMBICommentFailure);
            return false;
        }

        function GetMBICommentSuccess(MBIList) {
            var rgMBI = $find("<%= rgMBI.ClientID %>");
            if (MBIList.length > 0) {
                if (MBIList[0].ErrMsg == "SUCCESS") {
                    rgMBI.get_masterTableView().set_virtualItemCount(MBIList[0].RowCount);
                    rgMBI.get_masterTableView().set_dataSource(MBIList);
                    rgMBI.get_masterTableView().dataBind();
                    rgClaimHdrs_GridCreated(rgMBI, '');
                }
                else {
                    alert(MBIList[0].ErrMsg);
                }
            }
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
        }

        function GetMBICommentFailure(result) {
            $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
            alert(result.get_message());
        }

        function ClaimQuery_OnDataBound(sender, args) {

            if ($find(sender.get_id()).get_masterTableView().get_dataItems().length > 0) {
                $find(sender.get_id()).get_masterTableView().selectItem(0);
            }
        }

        function rgMBI_OnCommand(sender, args) {
            args.set_cancel(true);
            BindMBIGrid(ClmHdrId);
        }

        function MBIEmptyGrid() {
            var rgMBI = $find("<%= rgMBI.ClientID %>");
            rgMBI.get_masterTableView().clearSelectedItems();
            rgMBI.get_masterTableView().set_virtualItemCount(0);
            rgMBI.get_masterTableView().set_dataSource(new Array());
            rgMBI.get_masterTableView().dataBind();
            rgClaimHdrs_GridCreated(rgMBI, '');
        }

        //---------------------------MBI-End-----------------------------------//

        function imgClmHdrsAttachment_OnClientClick(sender) {
            if (ClmHdrId != "") {
                var rowindex = sender.parentNode.parentNode.rowIndex;
                var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID%>").get_masterTableView();
                if (rgClaimHdrs.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                    if (rgClaimHdrs.get_dataItems().length > 0) {
                        attchLoad = "YES";
                        rgClaimHdrs.selectItem(rowindex - 1);
                    }
                }
                // Added Vijayalakshmi on 12-Dec-2016-ucAttachment changed to ucClientAttachment
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfClmHdrId").value = ClmHdrId;
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfGrpId").value = "";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPlnId").value = "";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPtyId").value = "";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "CLM_HDR_ID";
                $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                GetBindAttachments();
                return false;
            }
            else {
                alert("Please select a claim");
                return false;
            }
        }


        function imgClmHdrsNotes_OnClientClick(sender) {
            if (ClmHdrId != "") {
                var rowindex = sender.parentNode.parentNode.rowIndex;
                var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID%>").get_masterTableView();
                if (rgClaimHdrs.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                    if (rgClaimHdrs.get_dataItems().length > 0) {
                        notesLoad = "YES";
                        rgClaimHdrs.selectItem(rowindex - 1);
                    }
                }
                BindEmptyNotesGrid();
                document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfExecFlag").value = "N";
                document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfContextId").value = "CLM_HDR_ID";
                document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfClmHdrID").value = ClmHdrId;
                document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfPtyID").value = PatientPtyId;
                document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfProviderPtyId").value = provider_pty_id;
                if (GrpId == null) {
                    document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfGrpID").value = "";
                }
                else {
                    document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfGrpID").value = GrpId;
                }
                document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfPlnClmInfoId").value = "";
                $find("<%= ucClientNotes.ClientID %>" + "_rwNotes").show();
                GetBindNotes();
                return false;
            }
            else {
                alert("Please select a claim");
                return false;
            }
        }

        function imgClmHdrAccumulator_OnClientClick(sender) {
            if (ClmHdrId != "") {
                var rowindex = sender.parentNode.parentNode.rowIndex;
                var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID%>").get_masterTableView();
                if (rgClaimHdrs.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                    if (rgClaimHdrs.get_dataItems().length > 0) {
                        rgClaimHdrs.selectItem(rowindex - 1);
                    }
                }
                document.getElementById("<%= ucAccumulatorQuery.ClientID %>" + "_hfAccumPtyID").value = PatientPtyId;
                ucAccumulatorsQuery(PatientFirstName, gender, PatientLastName, birth_date, marital_status, PatientSSN, PatientMemberId);
                $find("<%= rwAccumulator.ClientID %>").show();

                return false;
            }
            else {
                alert("Please select a claim");
                return false;
            }
        }
        var isClicked = "";
        function imgViewClaim_OnClientClick(sender) {
            ViewClaimEntryImg = sender;
            sender.disabled = true;
            var rowindex = sender.parentNode.parentNode.rowIndex;
            var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID%>").get_masterTableView();
            if (rgClaimHdrs.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                if (rgClaimHdrs.get_dataItems().length > 0) {
                    rgClaimHdrs.selectItem(rowindex - 1);
                }
            }
            var PatientPtyId = rgClaimHdrs.get_selectedItems()[0].getDataKeyValue("PatientPtyId");
            var provider_pty_id = rgClaimHdrs.get_selectedItems()[0].getDataKeyValue("provider_pty_id");
            var grp_id = rgClaimHdrs.get_selectedItems()[0].getDataKeyValue("GrpId");
            var FrmTypCode = rgClaimHdrs.get_selectedItems()[0].getDataKeyValue("FrmTypCode");

            GetRadWindow().BrowserWindow.pageLoad();
            var page = GetRadWindow().BrowserWindow.CheckWindowOpen("Claims/ClaimsEntry.aspx?Formvalue=" + FrmTypCode);
            if (page != "already_exist") {
                document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfAllowSeq").value = "";
                document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfExecFlag").value = "Y";
                document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfContextId").value = "CLM_HDR_ID";
                document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfClmHdrID").value = document.getElementById("<%= hfclaimhdrID.ClientID %>").value;
                document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfGrpID").value = grp_id;
                document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfProviderPtyId").value = provider_pty_id;
                document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfPtyID").value = PatientPtyId;
                //-- To reset the Note Index value in ucExecuteNote
                NoteIndex = 0;
                ucExecuteNote();
                isClicked = "TRUE";
            }
            else if (page == "already_exist") {
                sender.disabled = false;
            }
            return false;
        }
        var frm_typ_id = "";
        var org_usr_id = "";
        var frm_typ_code = "";
        var frmDesc = "";
        var prv_examiner = "";
        var clm_paid_amt = "";

        function ucExecuteNoteReturn() {
            if (isClicked == "TRUE") {
                isClicked = "FALSE";
                wsClaims.GetClaimHdrDetails(document.getElementById("<%= hfclaimhdrID.ClientID %>").value, GetClaimHdrDtSuccess, GetClaimHdrDtFailure);
            }
        }

        function GetClaimHdrDtSuccess(returnvalue) {
         var ReportType ="";
            if (returnvalue.length > 0) {
                if (returnvalue[0].ErrMsg == "SUCCESS") {
                    frm_typ_id = returnvalue[0].frm_typ_id;
                    org_usr_id = returnvalue[0].org_usr_id;
                    frm_typ_code = returnvalue[0].frm_typ_code;
                    frmDesc = returnvalue[0].frmDesc;
                    var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID %>").get_masterTableView();
                    var orig_clm_hdr_id = "";
                    if (rgClaimHdrs.get_selectedItems()[0].getDataKeyValue("orig_clm_hdr_id") != null) {
                        orig_clm_hdr_id = rgClaimHdrs.get_selectedItems()[0].getDataKeyValue("orig_clm_hdr_id");
                    }
                    var clm_hdr_id = rgClaimHdrs.get_selectedItems()[0].getDataKeyValue("ClmHdrId");
                     if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                ReportType = "trdx";
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                ReportType = "rdf";                                
                            }
                        }
                       
                    }
                    }
                     else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                           ReportType = "rdf";
                        }
                        else {
                            ReportType = "trdx";  
                        }
                    }
                    wsClaims.GetClaimImage(clm_hdr_id, orig_clm_hdr_id,ReportType,
                                                function GetClaimAttachmentSuccess(result) {
                                                    if (result.split("|")[0] == "SUCCESS" != "") {
                                                        if (result.split("|")[1] != "") {
                                                            document.getElementById("<%= hfParam.ClientID %>").value = result.split("|")[1];
                                                            document.getElementById("<%= btnform.ClientID %>").click();
                                                            GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + document.getElementById("<%= hfclaimhdrID.ClientID %>").value + "," + frm_typ_code + "," + frm_typ_id + "," + org_usr_id + ",EDIT,ClaimQuery", frmDesc, null);
                                                            ViewClaimEntryImg.disabled = false;
                                                        }
                                                        else if (result.split("|")[2] != "") {
                                                            wsClaims.GetAttachmentImage(result.split("|")[2],
                                                                    function RunAttachmentSuccess(retval) {
                                                                        if (retval.split("|")[0] == "SUCCESS") {
                                                                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                                                                            $find("<%= rbFile.ClientID %>").click();
                                                                            GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + document.getElementById("<%= hfclaimhdrID.ClientID %>").value + "," + frm_typ_code + "," + frm_typ_id + "," + org_usr_id + ",EDIT,ClaimQuery", frmDesc, null);
                                                                            ViewClaimEntryImg.disabled = false;
                                                                        }
                                                                        else {
                                                                            alert(retval.split("|")[0]);
                                                                            GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + document.getElementById("<%= hfclaimhdrID.ClientID %>").value + "," + frm_typ_code + "," + frm_typ_id + "," + org_usr_id + ",EDIT,ClaimQuery", frmDesc, null);
                                                                            ViewClaimEntryImg.disabled = false;
                                                                        }
                                                                    },
                                                                    function RunAttachmentFailure(retval) {
                                                                        ViewClaimEntryImg.disabled = false;
                                                                        alert(retval.get_message());
                                                                    });
                                                        }
                                                        else {
                                                            GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + document.getElementById("<%= hfclaimhdrID.ClientID %>").value + "," + frm_typ_code + "," + frm_typ_id + "," + org_usr_id + ",EDIT,ClaimQuery", frmDesc, null);
                                                            ViewClaimEntryImg.disabled = false;
                                                        }
                                                    }
                                                    else {
                                                        alert(result);
                                                        GetRadWindow().BrowserWindow.openNewWindow("Claims/ClaimsEntry.aspx?Formvalue=" + document.getElementById("<%= hfclaimhdrID.ClientID %>").value + "," + frm_typ_code + "," + frm_typ_id + "," + org_usr_id + ",EDIT,ClaimQuery", frmDesc, null);
                                                        ViewClaimEntryImg.disabled = false;
                                                    }
                                                },
                                                function GetClaimAttachmentFailure(result) {
                                                    ViewClaimEntryImg.disabled = false;
                                                    alert(result.get_message());
                                                });

                }
            }
        }

        function GetRadWindow() {
            var oWindow = null;
            if (window.radWindow) oWindow = window.radWindow; //Will work in Moz in all cases, including clasic dialog
            else if (window.frameElement.radWindow) oWindow = window.frameElement.radWindow; //IE (and Moz az well) 
            return oWindow;
        }

        function GetClaimHdrDtFailure(result) {
            alert(result.get_message());
        }
        function imgClmHdrHistory_OnClientClick(sender) {
            historyLoad = "YES"
            if (ClmHdrId != "") {
                var rowindex = sender.parentNode.parentNode.rowIndex;
                var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID%>").get_masterTableView();
                if (rgClaimHdrs.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                    if (rgClaimHdrs.get_dataItems().length > 0) {
                        rgClaimHdrs.selectItem(rowindex - 1);
                    }
                }
                document.getElementById("<%= ucClmHistoryView.ClientID %>" + "_hfClmHdrId").value = ClmHdrId;
                $find("<%= ucClmHistoryView.ClientID %>" + "_rwHistory").show();
                ucClmHistory();
                return false;
            }
            else {
                alert("Please select a claim");
                return false;
            }
        }

        function imgClmHdrEOB_OnClientClick(sender) {
            if (ClmHdrId != "") {
                var rowindex = sender.parentNode.parentNode.rowIndex;
                var rgClaimHdrs = $find("<%= rgClaimHdrs.ClientID%>").get_masterTableView();
                if ($find("<%= rtsClaimsQuery.ClientID %>").get_selectedTab().get_value() != "CHECKDETAILS" || rgClaimHdrs.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                    if (rgClaimHdrs.get_dataItems().length > 0) {
                        eobReport = "yes";
                        rgClaimHdrs.selectItem(rowindex - 1);
                    }
                }
                else {
                    var clmProcessed = "";
                    var rgCheckDetails = $find("<%= rgCheckDetails.ClientID %>").get_masterTableView();                    
                    if (rgCheckDetails.get_dataItems().length > 0) {
                        ChkBatID = rgCheckDetails.get_selectedItems()[0].getDataKeyValue("BatchId");
                        if (rgCheckDetails.get_selectedItems()[0].getDataKeyValue("EraBatId") != null)
                            EraBatId = rgCheckDetails.get_selectedItems()[0].getDataKeyValue("EraBatId");
                        else
                            EraBatId = "";
                    }
                    var ClmHdrId = rgClaimHdrs.get_selectedItems()[0].getDataKeyValue("ClmHdrId");
                    wsClaims.GetEOBReportDet(ClmHdrId, "NO", GetEOBRepSuccess, GetEOBRepFailure);
                    function GetEOBRepSuccess(returnvalue) {
                        if (returnvalue != null) {
                            var result = returnvalue.split("|");
                            if (result[0] == "SUCCESS") {
                                clmProcessed = result[1];
                            }
                            else {
                                alert(result[0]);
                                return false;
                            }
                        }
                        if (ClmHdrId != "") {
                            if (rgClaimHdrs.get_selectedItems()[0].getDataKeyValue("FrmTypId") == document.getElementById("<%= hfRefundFrmTypId.ClientID %>").value) {
                                alert("Refund Claims do not have an EOB.");
                            }
                            else if (rgClaimHdrs.get_selectedItems()[0].getDataKeyValue("ProMethod") == "P") {
                                $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
                                Parameterlist = "+P_CLM_HDR_ID=" + ClmHdrId;
                                CallReport("eob_estimate", Parameterlist);
                            }
                            else if ((EraBatId!= "") && (ChkBatID!= "")) {
                                $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
                                Parameterlist = "+P_INS_PTY_ID=" + rgClaimHdrs.get_selectedItems()[0].getDataKeyValue("InsPtyId") + "+P_ERA_BAT_ID=" + EraBatId;
                                CallReport("eob_med", Parameterlist);
                            }
                            else if (ChkBatID != "") {
                                $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
                                Parameterlist = "+P_INS_PTY_ID=" + rgClaimHdrs.get_selectedItems()[0].getDataKeyValue("InsPtyId") + "+P_CHK_BAT_ID=" + ChkBatID;
                                CallReport("eob_med", Parameterlist);
                            }
                            else if ((clmProcessed == "TRUE") && rgClaimHdrs.get_selectedItems()[0].getDataKeyValue("StatusCode") != "CANCEL") {
                                $find("<%= ralpclmHdrGrid.ClientID %>").show("<%= tblCQuery.ClientID %>");
                                Parameterlist = "+P_CLM_HDR_ID=" + ClmHdrId;
                                CallReport("eob_trial", Parameterlist);
                            }
                            else {
                                alert("The claim is not processed yet");
                            }
                        }
                    }

                    function GetEOBRepFailure(result) {
                        $find("<%= ralpclmHdrGrid.ClientID %>").hide("<%= tblCQuery.ClientID %>");
                        alert(result.get_message());
                    }

                }
            }
            else {
                alert("Please select a claim");
                return false;
            }
            return false;
        }

        function ibExportToExcel_OnClientClick(sender) {           
            sortExpressionsAsSQL = $find("<%= rgClaimDetails.ClientID %>").get_masterTableView().get_sortExpressions().toString();
            document.getElementById("<%= hfWherecond.ClientID%>").value = getFilterExpression();
            $find("<%= rbHiddenExportExcel.ClientID %>").click();
            return false;
        }
         function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }
    </script>
</telerik:RadScriptBlock>
<table id="tblCQuery" runat="server" cellpadding="0" cellspacing="0" width="100%"
    onkeydown="return tblCQuery_onkeydown(this, event);" tabindex="0" style="table-layout: fixed;">
    <tr>
        <td style="vertical-align: top">
            <table id="tblClaimsQry" cellpadding="0" cellspacing="0" runat="server" width="100%"
                style="table-layout: fixed;">
                <tr>
                    <td style="width: 170px;" align="left" valign="top">
                        <asp:CheckBox ID="cbShowCancel" runat="server" Text="Show Cancelled Claims?" onclick="ShowCancelAndFlex_onclick(this.checked)" />
                    </td>
                    <td style="width: 130px;" align="left" valign="top">
                        <asp:CheckBox ID="cbShowFlex" runat="server" Text="Show Flex Claims?" onclick="ShowCancelAndFlex_onclick(this.checked)" />
                    </td>
                    <td align="left" width="110px" valign="top" style="padding-bottom: 2px">
                        <telerik:RadButton ID="rbRefresh" runat="server" AutoPostBack="false" OnClientClicked="rbRefresh_OnClientClicked"
                            Width="90px" Text="Get Claims - F8">
                        </telerik:RadButton>
                    </td>
                    <td valign="top" align="left" style="padding-bottom: 2px">
                        <telerik:RadButton ID="rbClear" runat="server" AutoPostBack="false" OnClientClicked="rbClear_OnClientClicked"
                            Width="90px" Text="Clear">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td colspan="5">
                        <telerik:RadGrid ID="rgClaimHdrs" runat="server" AutoGenerateColumns="false" AllowFilteringByColumn="true"
                            PageSize="25" AllowSorting="True" Width="100%" AllowPaging="true" PagerStyle-Mode="NumericPages"
                            PagerStyle-PageButtonCount="10" Font-Size="8pt" PagerStyle-AlwaysVisible="true">
                            <ClientSettings EnablePostBackOnRowClick="false">
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="True" FrozenColumnsCount="3" UseStaticHeaders="true" />
                                <ClientEvents OnCommand="rgClaimHdrs_OnCommand" OnRowDataBound="rgClaimHdrs_OnRowDataBound"
                                    OnGridCreated="rgClaimHdrs_GridCreated" OnRowSelected="rgClaimHdrs_OnRowSelected"
                                    OnDataBound="rgClaimHdrs_OnDataBound" OnFilterMenuShowing="rgClaimHdrs_filterMenuShowing"
                                    OnRowClick="rgClaimHdrs_OnRowClick" />
                            </ClientSettings>
                            <FilterMenu OnClientShown="MenuShowing" />
                            <MasterTableView AllowMultiColumnSorting="true" ClientDataKeyNames="ClmHdrId, orig_clm_hdr_id,PatientPtyId, FrmTypCode,provider_pty_id, GrpId, EOBRecCount, FlexRecCount, FrmTypId, ProMethod,  StatusCode, ClmHdrId, InsPtyId, gender, marital_status, birth_date, PatientSSN,PatientMemberId, PatientFirstName, PatientLastName"
                                AutoGenerateColumns="false" ItemStyle-Wrap="false" CommandItemDisplay="Top">
                                <NoRecordsTemplate>
                                    No records to display.
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table style="width: 100%">
                                        <tr>
                                            <td  align="right" style="white-space: nowrap; width: 20px">
                                                <asp:ImageButton ID="ibExportToExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif" Height="20px" Width="20px" 
                                                     OnClientClick="return ibExportToExcel_OnClientClick(this)" ToolTip ="Export To Excel" />
                                            </td>
                                        </tr>
                                     </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridBoundColumn DataField="PatientSSN" HeaderText="Patient SSN" SortExpression="PatientSSN"
                                        UniqueName="PatientSSN" FilterControlWidth="70%" FilterControlAltText="Filter PatientSSN column"
                                        HeaderStyle-Width="100px" CurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="PatientMemberId" HeaderText="Patient Member ID"  SortExpression="PatientMemberId"
                                        UniqueName="PatientMemberId" FilterControlWidth="70%" FilterControlAltText="Filter PatientMemberId column"
                                        HeaderStyle-Width="130px" CurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="PatientFirstName" HeaderText="Patient F Name"
                                        SortExpression="PatientFirstName" UniqueName="PatientFirstName" FilterControlWidth="70%"
                                        HeaderStyle-Width="110px" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="PatientLastName" UniqueName="PatientLastName"
                                        HeaderText="Patient L Name" FilterControlWidth="70%" HeaderStyle-Width="110px"
                                        CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="ProviderLastName" HeaderText="Provider L Name"
                                        SortExpression="ProviderLastName" UniqueName="ProviderLastName" FilterControlWidth="80%"
                                        HeaderStyle-Width="130px" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="DosFrom" HeaderText="DOS From" DataFormatString="{0:MM-dd-yyyy}"
                                        DataType="System.DateTime" SortExpression="DosFrom" UniqueName="DosFrom" FilterControlWidth="75%"
                                        HeaderStyle-Width="100px" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="DosTo" HeaderText="DOS To" DataFormatString="{0:MM-dd-yyyy}"
                                        DataType="System.DateTime" SortExpression="DosTo" UniqueName="DosTo" FilterControlWidth="75%"
                                        HeaderStyle-Width="100px" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="TotalCharge" UniqueName="TotalCharge" HeaderText="Charge"
                                        FilterControlWidth="60%" HeaderStyle-Width="70px" SortExpression="TotalCharge"
                                        CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo">
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="ClaimRef" HeaderText="Claim Num" SortExpression="ClaimRef"
                                        UniqueName="ClaimRef" FilterControlWidth="80%" HeaderStyle-Width="130px" DataType="System.String"
                                        CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn UniqueName="ViewClaim" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgEdit" runat="server" ToolTip="View Claim" ImageUrl="~/Picture/ClaimEntry.png"
                                                OnClientClick="return imgViewClaim_OnClientClick(this)" Width="15px" Height="12px" />
                                        </ItemTemplate>
                                        <HeaderStyle VerticalAlign="Top" Wrap="false" Width="35px"></HeaderStyle>
                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="35px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="ClmHdrsAttachment" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgAttachment" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                OnClientClick="return imgClmHdrsAttachment_OnClientClick(this)" Width="15px"
                                                Height="12px" />
                                        </ItemTemplate>
                                        <HeaderStyle VerticalAlign="Top" Wrap="false" Width="30px"></HeaderStyle>
                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="30px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="ClmHdrsNotes" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgNotes" runat="server" ToolTip="Notes" ImageUrl="~/Picture/Notes.png"
                                                OnClientClick="return imgClmHdrsNotes_OnClientClick(this)" Width="15px" Height="12px" />
                                        </ItemTemplate>
                                        <HeaderStyle VerticalAlign="Top" Wrap="false" Width="35px"></HeaderStyle>
                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="35px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="ClmHdrAccum" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgAccum" runat="server" ToolTip="Accumulator" ImageUrl="~/Picture/Accumulator.png"
                                                OnClientClick="return imgClmHdrAccumulator_OnClientClick(this)" Width="15px"
                                                Height="12px" />
                                        </ItemTemplate>
                                        <HeaderStyle VerticalAlign="Top" Wrap="false" Width="35px"></HeaderStyle>
                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="35px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="ClmHdrHistory" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgHistory" runat="server" ToolTip="History" ImageUrl="~/Picture/History.jpg"
                                                OnClientClick="return imgClmHdrHistory_OnClientClick(this)" Width="15px" Height="12px" />
                                        </ItemTemplate>
                                        <HeaderStyle VerticalAlign="Top" Wrap="false" Width="35px"></HeaderStyle>
                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="35px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="ClmHdrEOB" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgEOB" runat="server" ToolTip="EOB" ImageUrl="~/Picture/EOB.jpg"
                                                OnClientClick="return imgClmHdrEOB_OnClientClick(this)" Width="15px" Height="12px" />
                                        </ItemTemplate>
                                        <HeaderStyle VerticalAlign="Top" Wrap="false" Width="30px"></HeaderStyle>
                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="30px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="ProviderFirstName" HeaderText="Provider F Name"
                                        SortExpression="ProviderFirstName" UniqueName="ProviderFirstName" FilterControlWidth="70%"
                                        HeaderStyle-Width="120px" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="StatusCode" HeaderText="Status" SortExpression="StatusCode"
                                        UniqueName="StatusCode" FilterControlWidth="75%" HeaderStyle-Width="100px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="ComFlag" HeaderText="Comp?" UniqueName="ComFlag"
                                        AllowFiltering="false">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" VerticalAlign="Top" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="PlnTypCode" HeaderText="Plan Type" SortExpression="PlnTypCode"
                                        UniqueName="PlnTypCode" FilterControlWidth="70%" HeaderStyle-Width="100px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="ProviderSSN" HeaderText="TIN/SSN" SortExpression="ProviderSSN"
                                        UniqueName="ProviderSSN" FilterControlWidth="70%" HeaderStyle-Width="100px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridDateTimeColumn DataField="ReceivedDate" HeaderText="Received Date" DataFormatString="{0:MM-dd-yyyy}"
                                        FilterControlWidth="70%" HeaderStyle-Width="110px" DataType="System.DateTime"
                                        PickerType="None" SortExpression="ReceivedDate" FilterDateFormat="MM-dd-yyyy"
                                        UniqueName="ReceivedDate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Width="110px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                        HeaderStyle-Font-Bold="true" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo">
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridDateTimeColumn DataField="RepricedDate" HeaderText="Repriced Date" DataFormatString="{0:MM-dd-yyyy}"
                                        FilterControlWidth="70%" HeaderStyle-Width="110px" DataType="System.DateTime"
                                        PickerType="None" SortExpression="RepricedDate" FilterDateFormat="MM-dd-yyyy"
                                        UniqueName="RepricedDate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Width="110px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                        HeaderStyle-Font-Bold="true" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo">
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridBoundColumn DataField="GrpNum" HeaderText="Group" SortExpression="GrpNum"
                                        UniqueName="GrpNum" FilterControlWidth="70%" HeaderStyle-Width="100px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="AccLvl" HeaderText="Level" SortExpression="AccLvl"
                                        UniqueName="AccLvl" FilterControlWidth="70%" HeaderStyle-Width="100px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="orig_claim_ref" HeaderText="Adjustment For" SortExpression="orig_claim_ref"
                                        UniqueName="orig_claim_ref" FilterControlWidth="80%" HeaderStyle-Width="150px"
                                        CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="adj_claim_ref" HeaderText="Adjustment" SortExpression="adj_claim_ref"
                                        UniqueName="adj_claim_ref" FilterControlWidth="80%" HeaderStyle-Width="150px"
                                        CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="reprClmRef" HeaderText="Reprocessed Claim" SortExpression="reprClmRef"
                                        UniqueName="reprClmRef" HeaderStyle-Width="150px" AllowFiltering="false">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="repr_claim_ref" HeaderText="Reprocessed For"
                                        SortExpression="repr_claim_ref" UniqueName="repr_claim_ref" FilterControlWidth="80%"
                                        HeaderStyle-Width="150px" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="flex_claim_ref" HeaderText="Flex Source" SortExpression="flex_claim_ref"
                                        UniqueName="flex_claim_ref" FilterControlWidth="80%" HeaderStyle-Width="150px"
                                        CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="InsuredSSN" HeaderText="Insured SSN" SortExpression="InsuredSSN"
                                        UniqueName="InsuredSSN" FilterControlWidth="70%" HeaderStyle-Width="100px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="InsuredMemberId" HeaderText="Insured Member ID" SortExpression="InsuredMemberId"
                                        UniqueName="InsuredMemberId" FilterControlWidth="70%" HeaderStyle-Width="130px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="InsuredLastName" HeaderText="Insured LName" SortExpression="InsuredLastName"
                                        UniqueName="InsuredLastName" FilterControlWidth="70%" HeaderStyle-Width="110px"
                                        CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="InsuredFirstName" HeaderText="Insured FName"
                                        SortExpression="InsuredFirstName" UniqueName="InsuredFirstName" FilterControlWidth="70%"
                                        HeaderStyle-Width="110px" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="FrmTypCode" HeaderText="Type" SortExpression="FrmTypCode"
                                        UniqueName="FrmTypCode" FilterControlWidth="70%" HeaderStyle-Width="100px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="RefundClm" HeaderText="Refund Claim" SortExpression="RefundClm"
                                        UniqueName="RefundClm" FilterControlWidth="80%" HeaderStyle-Width="150px" AllowFiltering="false">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="refundFor" HeaderText="Refund For" SortExpression="refundFor"
                                        UniqueName="refundFor" FilterControlWidth="80%" HeaderStyle-Width="150px" AllowFiltering="false">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="SuspendClaim" HeaderText="Route Status" SortExpression="SuspendClaim"
                                        UniqueName="SuspendClaim" FilterControlWidth="80%" HeaderStyle-Width="150px"
                                        AllowFiltering="false">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="ediRef" HeaderText="EDI Claim Ref" SortExpression="ediRef"
                                        UniqueName="ediRef" FilterControlWidth="80%" HeaderStyle-Width="150px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="EdiSource" HeaderText="EDI Source" SortExpression="EdiSource"
                                        UniqueName="EdiSource" FilterControlWidth="80%" HeaderStyle-Width="150px" CurrentFilterFunction="StartsWith"
                                        AndCurrentFilterFunction="StartsWith">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn HeaderText="Net?" HeaderStyle-Font-Bold="true" UniqueName="EdiNwFlag"
                                        AllowFiltering="false">
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="PtyNum" HeaderText="Trading Partner" SortExpression="PtyNum"
                                        UniqueName="PtyNum" AllowFiltering="false" HeaderStyle-Width="150px">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                            <HeaderContextMenu EnableImageSprites="true" CssClass="GridContextMenu GridContextMenu_Default">
                            </HeaderContextMenu>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td colspan="5">
                        <telerik:RadTabStrip ID="rtsClaimsQuery" runat="server" MultiPageID="rmpClaimQuery"
                            Width="100%" SelectedIndex="0" OnClientTabSelected="rtsClaimsQuery_OnClientTabSelected">
                            <Tabs>
                                <telerik:RadTab Text="Claim Details" Value="CLAIMDETAILS" PageViewID="rpvClaimDetails"
                                    Selected="true">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Payment Details" Value="CHECKDETAILS" PageViewID="rpvCheckDetails">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Refund Requests" Value="REFUNDREQUESTS" PageViewID="rpvRefundRequests">
                                </telerik:RadTab>
                                <telerik:RadTab Text="RMI" Value="RMI" PageViewID="rpvRMI">
                                </telerik:RadTab>
                                <telerik:RadTab Text="DX Codes" Value="DIAGNOSIS" PageViewID="rpvDiagnosis">
                                </telerik:RadTab>
                                <telerik:RadTab Text="MBI" Value="MBI" PageViewID="rpvMBI">
                                </telerik:RadTab>
                                <telerik:RadTab Text="EOB Comments" Value="EOB" PageViewID="rpvEOB">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmpClaimQuery" runat="server" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvClaimDetails" runat="server">
                                <table id="tblClaimDetails" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td colspan="2">
                                            <telerik:RadGrid ID="rgClaimDetails" runat="server" AllowSorting="True" AutoGenerateColumns="false"
                                                AllowPaging="false" Width="100%">
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="True" FrozenColumnsCount="5" UseStaticHeaders="true" />
                                                    <ClientEvents OnCommand="rgClaimDetails_OnCommand" OnGridCreated="rgClaimHdrs_GridCreated"
                                                        OnRowDataBound="rgClaimDetails_OnRowDataBound" OnDataBound="ClaimQuery_OnDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" ClientDataKeyNames="plnId, grpId, PlnClmInfoId"
                                                    ItemStyle-Wrap="false">
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="dosfrom" HeaderText="DOS From" SortExpression="dosfrom"
                                                            UniqueName="dosfrom" HeaderStyle-Width="90px">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="dosto" HeaderText="DOS To" SortExpression="dosto"
                                                            UniqueName="dosto" HeaderStyle-Width="90px">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="proccode" HeaderText="Proc Code" SortExpression="proccode"
                                                            UniqueName="proccode" HeaderStyle-Width="80px">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="remark_code" HeaderText="Remark" SortExpression="remark_code"
                                                            UniqueName="remark_code" HeaderStyle-Width="70px" Display="false">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="amtCharged" UniqueName="amtCharged" SortExpression="amtCharged"
                                                            HeaderText="Charge" HeaderStyle-Width="70px">
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Payment" UniqueName="Payment" HeaderText="Payment"
                                                            HeaderStyle-Width="70px" SortExpression="Payment">
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bencode" HeaderText="Benefit" SortExpression="bencode"
                                                            UniqueName="bencode" HeaderStyle-Width="90px">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="inecode" UniqueName="inecode" HeaderText="Inel"
                                                            HeaderStyle-Width="90px" SortExpression="inecode">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="RepricedAmt" UniqueName="RepricedAmt" HeaderText="Reprice"
                                                            HeaderStyle-Width="70px" SortExpression="RepricedAmt">
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="contractDiscount" UniqueName="contractDiscount"
                                                            HeaderText="Contract Discount" HeaderStyle-Width="120px" SortExpression="contractDiscount">
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="ineligibleAmount" UniqueName="ineligibleAmount"
                                                            HeaderText="Inel" HeaderStyle-Width="60px" SortExpression="ineligibleAmount">
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="deductibleAmount" UniqueName="deductibleAmount"
                                                            HeaderText="Deduct" HeaderStyle-Width="60px" SortExpression="deductibleAmount">
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="copayAmount" UniqueName="copayAmount" HeaderText="Copay"
                                                            HeaderStyle-Width="60px" SortExpression="copayAmount">
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="coInsuranceAmount" UniqueName="coInsuranceAmount"
                                                            HeaderText="Co-Ins" HeaderStyle-Width="60px" SortExpression="coInsuranceAmount">
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="uAndcAmount" UniqueName="uAndcAmount" HeaderText="U & C Amount"
                                                            HeaderStyle-Width="100px" SortExpression="uAndcAmount">
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="uAndcOverriddenBy" UniqueName="uAndcOverriddenBy"
                                                            HeaderText="U And C OverriddenBy" HeaderStyle-Width="150px" SortExpression="uAndcOverriddenBy">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="InjIncId" FilterControlAltText="Filter InjIncId column"
                                                            HeaderText="Injury Id" SortExpression="InjIncId" UniqueName="InjIncId" >
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="lnkInjIncId" runat="server" ForeColor="Blue" Font-Bold="false"
                                                                     OnClientClick="return lnkInjIncId_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </ItemTemplate>
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="center" Wrap="true"
                                                                Width="80px" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="OtherCarrierPaidAmount" UniqueName="OtherCarrierPaidAmount"
                                                            HeaderText="Other Carrier" HeaderStyle-Width="100px" SortExpression="OtherCarrierPaidAmount">
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="networkHoldAmount" UniqueName="networkHoldAmount"
                                                            HeaderText="Network Hold" HeaderStyle-Width="100px" SortExpression="networkHoldAmount">
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td runat="server">
                                            <table>
                                                <tr>
                                                    <td id="tdTotal" runat="server" style="width: 190px;">
                                                    </td>
                                                    <td style="width: 60px;" align="center">
                                                        <asp:Label ID="lblTotal" runat="server" Text="Total"></asp:Label>
                                                    </td>
                                                    <td style="width: 65px;" align="right">
                                                        <asp:Label ID="lblTotalCharge" runat="server" Style="text-align: right;" SkinID="NoBold"></asp:Label>
                                                    </td>
                                                    <td style="width: 65px;" align="right">
                                                        <asp:Label ID="lblTotalPaid" runat="server" Style="text-align: right;" SkinID="NoBold"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td align="right">
                                            <telerik:RadButton ID="rbClmDetAttachment" runat="server" Text="Attachments" AutoPostBack="false"
                                                OnClientClicked="rbClmDetAttachment_OnClientClicked" Width="90px">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvCheckDetails" runat="server" Width="100%">
                                <table id="tblCheckDetails" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgCheckDetails" runat="server" AllowSorting="True" Width="100%">
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="True" FrozenColumnsCount="3" UseStaticHeaders="true" />
                                                    <ClientEvents OnCommand="rgCheckDetails_OnCommand" OnGridCreated="rgClaimHdrs_GridCreated"
                                                        OnDataBound="ClaimQuery_OnDataBound" OnRowDataBound="rgCheckDetails_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" ClientDataKeyNames="BatchId, BnkAccId, BatchType, ChkRegId, ChkRegType,EraTxnId,EraBatId"
                                                    ItemStyle-Wrap="false">
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                         <telerik:GridBoundColumn DataField="PaymtType" HeaderText="Payment Type" SortExpression="PaymtType"
                                                            UniqueName="instrument_type">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="PaymtNum" HeaderText="Payment#" SortExpression="PaymtNum"
                                                            UniqueName="PaymtNum">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="ChkDate" HeaderText="Payment Date" SortExpression="ChkDate"
                                                            UniqueName="ChkDate">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="ChkAmt" HeaderText="Payment Amount" SortExpression="ChkAmt"
                                                            UniqueName="ChkAmt">
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="DepAmt" HeaderText="Deposit Amt" SortExpression="DepAmt"
                                                            UniqueName="DepAmt">
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="status" HeaderText="Status" SortExpression="status"
                                                            UniqueName="status">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="VoidDate" HeaderText="Void Date" SortExpression="VoidDate"
                                                            UniqueName="VoidDate">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="VoidAmt" HeaderText="Void Amt" SortExpression="VoidAmt"
                                                            UniqueName="VoidAmt">
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn ItemStyle-VerticalAlign="Top" UniqueName="CkhDetailView"
                                                            AllowFiltering="false">
                                                            <HeaderStyle Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="reconStatus" HeaderText="Reconciliation Status"
                                                            SortExpression="reconStatus">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="EraClrDate" HeaderText="ERA Clearance Date" SortExpression="EraClrDate"
                                                            UniqueName="EraClrDate">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="AccCode" HeaderText="Bank Account" SortExpression="AccCode"
                                                            UniqueName="AccCode">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="AccDesc" HeaderText="Description" SortExpression="AccDesc"
                                                            UniqueName="AccDesc">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="ChkRegType" HeaderText="Type" SortExpression="ChkRegType"
                                                            UniqueName="ChkRegType">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="BatchId" HeaderText="Inst. Batch ID" SortExpression="BatchId"
                                                            UniqueName="BatchId">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="PaymntBatchId" HeaderText="Payment Batch ID" SortExpression="PaymntBatchId"
                                                            UniqueName="PaymntBatchId">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Memo" HeaderText="Memo" SortExpression="Memo"
                                                            UniqueName="Memo">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="BatchType" HeaderText="Batch Type" SortExpression="BatchType"
                                                            UniqueName="BatchType">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="CC Memo" HeaderStyle-Font-Bold="true" UniqueName="CCMemo"
                                                            AllowFiltering="false">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                        </telerik:GridTemplateColumn>                                                         
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvRefundRequests" runat="server">
                                <table id="tblRefundRequest" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgRefundReq" runat="server" AllowSorting="True" Width="100%">
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="true" />
                                                    <ClientEvents OnCommand="rgRefundReq_OnCommand" OnGridCreated="rgClaimHdrs_GridCreated"
                                                        OnDataBound="ClaimQuery_OnDataBound" OnRowDataBound="rgRefundReq_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" ClientDataKeyNames="PayEveHistId"
                                                    ItemStyle-Wrap="false">
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="EventType" HeaderText="Event" SortExpression="EventType"
                                                            UniqueName="EventType">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="BatchDate" HeaderText="Sent on" SortExpression="BatchDate"
                                                            UniqueName="BatchDate" DataFormatString="{0:MM-dd-yyyy}">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="BatchStatus" HeaderText="Status" SortExpression="BatchStatus"
                                                            UniqueName="BatchStatus">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="RefBatId" HeaderText="Refund Batch ID" SortExpression="RefBatId"
                                                            UniqueName="RefBatId">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="PaymntBatchId" HeaderText="Payment Batch ID" SortExpression="PaymntBatchId"
                                                            UniqueName="PaymntBatchId">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn ItemStyle-VerticalAlign="Top" UniqueName="RefundReqView"
                                                            AllowFiltering="false">
                                                            <HeaderStyle Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvRMI" runat="server">
                                <table id="tblRMI" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgRMI" runat="server" AllowSorting="True" Width="100%">
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="True" FrozenColumnsCount="3" UseStaticHeaders="true" />
                                                    <ClientEvents OnCommand="rgRMI_OnCommand" OnGridCreated="rgClaimHdrs_GridCreated"
                                                        OnDataBound="ClaimQuery_OnDataBound" OnRowDataBound="rgRMI_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" ClientDataKeyNames="RMINo"
                                                    ItemStyle-Wrap="false">
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridTemplateColumn ItemStyle-VerticalAlign="Top" UniqueName="RMIView" AllowFiltering="false">
                                                            <HeaderStyle Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="comments" HeaderText="Examiner Comment" SortExpression="comments"
                                                            UniqueName="comments">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="RMINo" HeaderText="RMI Number" SortExpression="RMINo"
                                                            UniqueName="RMINo">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="recipient" HeaderText="Recipient" SortExpression="recipient"
                                                            UniqueName="recipient">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="status" HeaderText="Status" SortExpression="status"
                                                            UniqueName="status">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Left" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="ssn" HeaderText="Other Prov SSN" SortExpression="ssn"
                                                            UniqueName="ssn">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Left" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="rmiDate" HeaderText="RMI Date" SortExpression="rmiDate"
                                                            UniqueName="rmiDate">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="requester" HeaderText="Requester" SortExpression="requester"
                                                            UniqueName="requester">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Left" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="PrintedDate" HeaderText="Printed Date" SortExpression="PrintedDate"
                                                            UniqueName="PrintedDate">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="RecComments" HeaderText="Receiver Comments" SortExpression="RecComments"
                                                            UniqueName="RecComments">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Left" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="ReceivedDate" HeaderText="Received Date" SortExpression="ReceivedDate"
                                                            UniqueName="ReceivedDate">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="receiver" HeaderText="Receiver" SortExpression="receiver"
                                                            UniqueName="receiver">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Left" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="RouteDate" HeaderText="Route Date" SortExpression="RouteDate"
                                                            UniqueName="RouteDate">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="RoutedDate" HeaderText="Routed Date" SortExpression="RoutedDate"
                                                            UniqueName="RoutedDate">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="DenielDate" HeaderText="Denial Date" SortExpression="DenielDate"
                                                            UniqueName="DenielDate">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="DeniedDate" HeaderText="Denied Date" SortExpression="DeniedDate"
                                                            UniqueName="DeniedDate">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="VoidDate" HeaderText="Void Date" SortExpression="VoidDate"
                                                            UniqueName="VoidDate">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            
                            <telerik:RadPageView ID="rpvDiagnosis" runat="server">
                               <table id="tblDiag" runat="server" width="100%" style="table-layout: fixed;">
                                   <tr>
                                       <td>
                                           <telerik:RadGrid ID="rgDiag" runat="server" AllowSorting="True" Width="50%">
                                               <ClientSettings EnablePostBackOnRowClick="false">
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnCommand="rgDiag_OnCommand" OnDataBound="ClaimQuery_OnDataBound" 
                                                        OnGridCreated="rgClaimHdrs_GridCreated" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" ItemStyle-Wrap="false">
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                          <telerik:GridBoundColumn DataField="dxCodeSeq" HeaderText="Seq" 
                                                              SortExpression="dxCodeSeq" UniqueName="dxCodeSeq">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Right" VerticalAlign="Top" Width="5%"/>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                        </telerik:GridBoundColumn>  
                                                        <telerik:GridBoundColumn DataField="description" HeaderText="DX Ref" SortExpression="description"
                                                            UniqueName="description">
                                                            <ItemStyle Wrap="true" HorizontalAlign="Left" VerticalAlign="Top" Width="35%"/>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="35%" />
                                                        </telerik:GridBoundColumn>                                                     
                                                        <telerik:GridBoundColumn DataField="enteredDxCode" HeaderText="DX Code" SortExpression="enteredDxCode"
                                                            UniqueName="enteredDxCode">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Left" VerticalAlign="Top" Width="10%"  />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                        </telerik:GridBoundColumn>                                                       
                                                         <telerik:GridBoundColumn DataField="diagDescription" HeaderText="DX Description" SortExpression="diagDescription"
                                                            UniqueName="diagDescription">
                                                            <ItemStyle Wrap="true" HorizontalAlign="Left" VerticalAlign="Top" Width="30%"/>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                                        </telerik:GridBoundColumn>                                                        
                                                        </Columns>
                                                    </MasterTableView>
                                           </telerik:RadGrid>
                                       </td>
                                   </tr>
                                   </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvMBI" runat="server">
                                <table id="tblMBI" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgMBI" runat="server" AllowSorting="True" Width="100%">
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                    <ClientEvents OnCommand="rgMBI_OnCommand" OnDataBound="ClaimQuery_OnDataBound" OnGridCreated="rgClaimHdrs_GridCreated" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" ItemStyle-Wrap="false">
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="batch_date" HeaderText="Batch Date" SortExpression="batch_date"
                                                            UniqueName="batch_date">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="requested_claim_amount" HeaderText="Requested Amount"
                                                            SortExpression="requested_claim_amount" UniqueName="requested_claim_amount">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Right" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="approved_claim_amount" HeaderText="Approved Amount"
                                                            SortExpression="approved_claim_amount" UniqueName="approved_claim_amount">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Right" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="denied_claim_amount" HeaderText="Denied Amount"
                                                            SortExpression="denied_claim_amount" UniqueName="denied_claim_amount">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Right" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="status" HeaderText="Status" SortExpression="status"
                                                            UniqueName="status">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Left" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="mbi_resp_code" HeaderText="Resp Code" SortExpression="mbi_resp_code"
                                                            UniqueName="mbi_resp_code">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Left" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="resp_description" HeaderText="Response" SortExpression="resp_description"
                                                            UniqueName="resp_description">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Left" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvEOB" runat="server">
                                <table id="tblEOB" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgEOB" runat="server" AllowSorting="True" Width="100%">
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="true" />
                                                    <ClientEvents OnCommand="rgEOB_OnCommand" OnDataBound="ClaimQuery_OnDataBound" OnGridCreated="rgClaimHdrs_GridCreated" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" ItemStyle-Wrap="false">
                                                    <NoRecordsTemplate>
                                                        No records to display.
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="Code" HeaderText="Code" SortExpression="Code"
                                                            UniqueName="Code">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Left" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Comments" HeaderText="Comment" SortExpression="Comments"
                                                            UniqueName="Comments">
                                                            <ItemStyle Wrap="false" HorizontalAlign="Left" VerticalAlign="Top" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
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
            </table>
        </td>
    </tr>
</table>
<asp:CustomValidator ID="cvClaim" runat="server" EnableClientScript="true"></asp:CustomValidator>
<asp:HiddenField ID="hfRefundFrmTypId" runat="server" />
<asp:HiddenField ID="hfCancelClmStaId" runat="server" />
<asp:HiddenField ID="hfFlexFrmTypId" runat="server" />
<asp:HiddenField ID="hfMedvivfrmTypId" runat="server" />
<asp:HiddenField ID="hfclaimhdrID" runat="server" />
<asp:HiddenField ID="hfPatientPtyId" runat="server" />
<asp:HiddenField ID="hfPWhere" runat="server" />
<asp:HiddenField ID="hfDosFrom" runat="server" />
<asp:HiddenField ID="hfDosTo" runat="server" />
<asp:HiddenField ID="hfWherecond" runat="server" />
<asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
<asp:Button ID="btnform" runat="server" Style="display: none" />
<%--<asp:HiddenField ID="hfOrigClmHdrID" runat="server" />--%>
<asp:HiddenField ID="hfParam" runat="server" />
<telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
</telerik:RadButton>
<telerik:RadButton ID="rbHiddenExportExcel" runat="server" style="display: none;">
</telerik:RadButton>
<uc:ucClmHistoryView ID="ucClmHistoryView" runat="server" />
<uc:ucExecuteNote ID="ucExecuteNote" runat="server" />
<div id="divAttach" runat="server" style="display: none">
    <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
</div>
<div id="divNotes" runat="server" style="display: none">
    <uc:ucClientNote ID="ucClientNotes" runat="server" />
</div>
<telerik:RadWindow ID="rwAccumulator" runat="server" Modal="true" VisibleStatusbar="false"
    Style="display: none" Title="Accumulator Query" Width="938px" Behaviors="Close, Move"
    KeepInScreenBounds="true" Height="580px">
    <ContentTemplate>
        <table>
            <tr>
                <td>
                    <uc:ucAccumulatorQuery ID="ucAccumulatorQuery" runat="server" />
                    <UC:ucInjuryDetails ID="ucInjuryDetails" runat="server" />
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadAjaxLoadingPanel ID="ralpclmHdrGrid" runat="server">
</telerik:RadAjaxLoadingPanel>
