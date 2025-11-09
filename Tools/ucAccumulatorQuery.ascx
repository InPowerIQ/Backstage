<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucAccumulatorQuery.ascx.vb"
    Inherits="Tools_ucAccumulatorQuery" %>
<%@ Register Src="~/Tools/ucSearchEmployee.ascx" TagName="ucSearchEmployee" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucClaimsAccumsearch.ascx" TagName="ucClaimsAccumsearch"
    TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucVWAttachments.ascx" TagName="ucVWAttachments" TagPrefix="uc" %>
<asp:HiddenField ID="hfAccumPtyID" runat="server" />
<telerik:RadAjaxLoadingPanel ID="ralpAccumulatorQuery" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbAccumQuery" runat="server">
    <script language="javascript" type="text/javascript">

        var Copay = "N";
        var CoIns = "N";
        var sortExpressionsAsSQL, filterExpressionsAsSQL = "";

        function ucAccumulatorsQuery(first_name, Gender, LastName, birth_date, marital_status, fid_ssn, member_id) {
            $find("<%= rtbFirstName.ClientID %>").set_value(first_name);
            $find("<%= rtbLastName.ClientID %>").set_value(LastName);
            if (Gender == "F")
                Gender = "FEMALE";
            else if (Gender == "M")
                Gender = "MALE";
            $find("<%= rtbGender.ClientID %>").set_value(Gender);
            $find("<%= rtbDOB.ClientID %>").set_value(birth_date);
            $find("<%= rtbMarital.ClientID %>").set_value(marital_status);
            $find("<%= rtbSsn.ClientID %>").set_value(fid_ssn);
            $find("<%= rtbMemberId.ClientID%>").set_value(member_id);
            rgAccumBucket_AssignValues();
        }

        function cbCoInsu_onClick(sender) {
            rgAccumBucket_AssignValues();
        }

        function cbCoPay_onClick(sender) {
            rgAccumBucket_AssignValues();
        }

        function rgAccumBucket_AssignValues() {
            if (document.getElementById("<%= cbCoPay.ClientID %>").checked == true)
                Copay = "Y";
            else
                Copay = "N";

            if (document.getElementById("<%= cbCoInsu.ClientID %>").checked == true)
                CoIns = "Y";
            else
                CoIns = "N";

            var sortExpressions = $find("<%= rgAccumBucket.ClientID %>").get_masterTableView().get_sortExpressions();
            var filterExpressions = $find("<%= rgAccumBucket.ClientID %>").get_masterTableView().get_filterExpressions();
            sortExpressionsAsSQL = sortExpressions.toString();
            filterExpressionsAsSQL = filterExpressions.toString();
            $find("<%= ralpAccumulatorQuery.ClientID %>").show("<%= tblAccumulatorQuery.ClientID %>");
            wsBackStage.GetAccumulatorQueryValue(document.getElementById("<%= hfAccumPtyID.ClientID %>").value, CoIns, Copay, sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetAccBucketListSuccess, GetAccBucketListFailure);
        }

        function GetAccBucketListSuccess(dataValues) {
            var rgAccumBucket = $find("<%= rgAccumBucket.ClientID %>");
            if (dataValues.length > 0) {
                if (dataValues[0].ErrMsg == "SUCCESS") {
                    rgAccumBucket.get_masterTableView().set_virtualItemCount(dataValues[0].RowCount);
                    rgAccumBucket.get_masterTableView().set_dataSource(dataValues);
                    rgAccumBucket.get_masterTableView().dataBind();
                    rgAccumBucket_OnGridCreated($find("<%= rgAccumBucket.ClientID %>"), '');
                }
                else {
                    alert(dataValues[0].ErrMsg);
                }
            }
            else {
                BindrgAccTranscationsEmptyGrid();
                BindrgAccumBucketEmptyGrid();
            }
            $find("<%= ralpAccumulatorQuery.ClientID %>").hide("<%= tblAccumulatorQuery.ClientID %>");
        }

        function GetAccBucketListFailure(result) {
            $find("<%= ralpAccumulatorQuery.ClientID %>").hide("<%= tblAccumulatorQuery.ClientID %>");
            alert(result.get_message());
        }

        function rgAccumBucket_OnRowSelected(sender, args) {
            BindrgAccTranscationsGrid();
        }

        function BindrgAccTranscationsGrid() {
            if ($find("<%= rgAccumBucket.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                $find("<%= ralpAccumulatorQuery.ClientID %>").show("<%= tblAccumulatorQuery.ClientID %>");
                var filterExpressions = $find("<%= rgAccTranscations.ClientID %>").get_masterTableView().get_filterExpressions();
                var AccBucId = $find("<%= rgAccumBucket.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AccBucId");
                sortExpressionsAsSQL = $find("<%= rgAccTranscations.ClientID %>").get_masterTableView().get_sortExpressions().toString();
                filterExpressionsAsSQL = filterExpressions.toString();
                wsBackStage.GetAccrualTransactions(AccBucId, sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetAccrualSuccess, GetAccrualFailure);
            }
        }

        function GetAccrualSuccess(dataValues) {
            var rgAccTranscations = $find("<%= rgAccTranscations.ClientID %>");
            var rbAccrualAttachment = $find("<%= rbAccrualAttachment.ClientID %>");

            if (dataValues.length > 0) {
                if (dataValues[0].ErrMsg == "SUCCESS") {
                    rgAccTranscations.get_masterTableView().set_virtualItemCount(dataValues[0].RowCount);
                    rgAccTranscations.get_masterTableView().set_dataSource(dataValues);
                    rgAccTranscations.get_masterTableView().dataBind();
                    rgAccTranscations_OnGridCreated($find("<%= rgAccTranscations.ClientID %>"), '');
                }
                else {
                    alert(dataValues[0].ErrMsg);
                }
            }
            else {
                rbAccrualAttachment.get_element().style.display = "none";
                BindrgAccTranscationsEmptyGrid();
            }
            $find("<%= ralpAccumulatorQuery.ClientID %>").hide("<%= tblAccumulatorQuery.ClientID %>");
        }

        function GetAccrualFailure(result) {
            $find("<%= ralpAccumulatorQuery.ClientID %>").hide("<%= tblAccumulatorQuery.ClientID %>");
            alert(result.get_message());
        }

        function Accum_OnDataBound(sender, args) {
            if ($find(sender.get_id()).get_masterTableView().get_dataItems().length > 0) {
                $find(sender.get_id()).get_masterTableView().selectItem(0);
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

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 13) || (args.get_keyCode == 10)) {
                args.set_cancel(true);
            }
        }

        function rbAccumSearch_OnClientClicked(sender, args) {
            document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfUcName").value = "Search Patient for Accum Query";
            document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfPagevalidator").value = "Accum_Adjust";
            ucSearchEmployee();
        }

        function rbAccmFind_OnClientClicked(sender, args) {
            ucClaimsAccumSearch();
        }

        function ucClaimsAccumSearchReturn(pty_id, first_name, name, gender, fid_ssn, member_id, marital_status, birth_date) {
            $find("<%= rtbFirstName.ClientID %>").set_value(first_name);
            $find("<%= rtbLastName.ClientID %>").set_value(name);
            if (gender == "F")
                gender = "FEMALE";
            else if (gender == "M")
                gender = "MALE"
            $find("<%= rtbGender.ClientID %>").set_value(gender);
            $find("<%= rtbDOB.ClientID %>").set_value(birth_date);
            $find("<%= rtbMarital.ClientID %>").set_value(marital_status);
            $find("<%= rtbSsn.ClientID %>").set_value(fid_ssn);
            $find("<%= rtbMemberId.ClientID %>").set_value(member_id);
            document.getElementById("<%=hfAccumPtyID.ClientID%>").value = pty_id;
            rgAccumBucket_AssignValues();
        }

        function ReturnSearchEmployee(pty_id, FirstName, Name, gender, SSN,member_id, MaritalStatus, DOB) {
            $find("<%= rtbFirstName.ClientID %>").set_value(FirstName);
            $find("<%= rtbLastName.ClientID %>").set_value(Name);
            if (gender == "F")
                gender = "FEMALE";
            else if (gender == "M")
                gender = "MALE"
            $find("<%= rtbGender.ClientID %>").set_value(gender);
            $find("<%= rtbDOB.ClientID %>").set_value(DOB);
            $find("<%= rtbMarital.ClientID %>").set_value(MaritalStatus);
            $find("<%= rtbSsn.ClientID %>").set_value(SSN);
            $find("<%= rtbMemberId.ClientID %>").set_value(member_id);
            document.getElementById("<%=hfAccumPtyID.ClientID%>").value = pty_id;
            rgAccumBucket_AssignValues();
        }

        function rgAccumBucket_OnCommand(sender, args) {
            if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                rgAccumBucket_AssignValues();
                args.set_cancel(true);
            }
        }

        function rgAccTranscations_OnCommand(sender, args) {
            if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                BindrgAccTranscationsGrid();
                args.set_cancel(true);
            }
          }

        function rbAccrualAttachment_OnClientClick(sender) {
            var ptyID = document.getElementById("<%= hfAccumPtyID.ClientID %>").value;
            var rgAccTranscations = $find("<%= rgAccTranscations.ClientID %>").get_masterTableView()
            var GrpID = rgAccTranscations.get_selectedItems()[0].getDataKeyValue("GrpID");
            var plnID = rgAccTranscations.get_selectedItems()[0].getDataKeyValue("PlnID");

            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPtyId").value = ptyID;
            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfGrpId").value = GrpID;
            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPlnId").value = plnID;
            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfWindowTitle").value = $find("<%= rtbSsn.ClientID %>").get_value() + " - " + $find("<%= rtbFirstName.ClientID %>").get_value() + " " + $find("<%= rtbLastName.ClientID %>").get_value() + " , DOB: " + $find("<%= rtbDOB.ClientID %>").get_value();
            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PTY_ID";
            document.getElementById("<%= ucVWAttachments.ClientID %>_hfShowHierarchy").value = "Y";
            ucVWAttachments();
        }

        function BindrgAccumBucketEmptyGrid() {
            var rgAccumBucket = $find("<%= rgAccumBucket.ClientID %>").get_masterTableView();
            rgAccumBucket.set_virtualItemCount(0);
            rgAccumBucket.set_dataSource(new Array());
            rgAccumBucket.dataBind();

            var scrollArea = $find("<%= rgAccumBucket.ClientID %>").GridDataDiv;
            scrollArea.style.height = "30px"
        }

        function rgAccumBucket_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (document.getElementById("<%= hfAccumPtyID.ClientID %>").value == "") {
                BindrgAccumBucketEmptyGrid();

                if ($telerik.findElement($find("<%= rgAccumBucket.ClientID %>").get_element(), "lnkAccumFilter").innerHTML == "Hide Filter")
                    $telerik.findElement($find("<%= rgAccumBucket.ClientID %>").get_element(), "lnkAccumFilter").click();
            }
            else {
                if (150 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = (150 * 0.67) + "px";
                }
                if ($find("<%= rgAccumBucket.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgAccumBucket.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function BindrgAccTranscationsEmptyGrid() {
            var rgAccTranscations = $find("<%= rgAccTranscations.ClientID %>").get_masterTableView();
            rgAccTranscations.set_virtualItemCount(0);
            rgAccTranscations.set_dataSource(new Array());
            rgAccTranscations.dataBind();

            var scrollArea = $find("<%= rgAccTranscations.ClientID %>").GridDataDiv;
            scrollArea.style.height = "30px"
        }

        function rgAccTranscations_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (document.getElementById("<%= hfAccumPtyID.ClientID %>").value == "") {
                BindrgAccTranscationsEmptyGrid();

                if ($telerik.findElement($find("<%= rgAccTranscations.ClientID %>").get_element(), "lnkAccrualFilter").innerHTML == "Hide Filter")
                    $telerik.findElement($find("<%= rgAccTranscations.ClientID %>").get_element(), "lnkAccrualFilter").click();
            }
            else {
                if (150 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = (150 * 0.67) + "px";
                }
                if ($find("<%= rgAccTranscations.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgAccTranscations.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }

            }
        }

        function rgAccTranscations_OnRowSelected(sender, args) {
            var Attach_count = args.getDataKeyValue("Attach_count");
            var rbAccrualAttachment = $find(sender.get_id().replace("rgAccTranscations", "rbAccrualAttachment"));

            if (Attach_count > 0) {
                rbAccrualAttachment.get_element().style.display = '';
            }
            else {
                rbAccrualAttachment.get_element().style.display = "none";
            }
        }

        function ClearAccumFilter() {
            var grid = $find("<%= rgAccumBucket.ClientID %>");
            var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
            var AccumulatorType = $telerik.findElement(filterRow[0], "AccumulatorType");
            var AccumulatorCode = $telerik.findElement(filterRow[0], "AccumulatorCode");
            var AccrualTypCode = $telerik.findElement(filterRow[0], "AccrualTypCode");
            var IndivAccrUnitAmt = $telerik.findElement(filterRow[0], "IndivAccrUnitAmt");
            var FamAccrUnitAmt = $telerik.findElement(filterRow[0], "FamAccrUnitAmt");
            var EffectiveDate = $telerik.findElement(filterRow[0], "EffectiveDate");
            var Termdate = $telerik.findElement(filterRow[0], "Termdate");
            var Description = $telerik.findElement(filterRow[0], "Description");
            var BucketFor = $telerik.findElement(filterRow[0], "BucketFor");
            var lastUpdatedBy = $telerik.findElement(filterRow[0], "lastUpdatedBy");
            var lastUpdateDate = $telerik.findElement(filterRow[0], "lastUpdateDate");
            var createdBy = $telerik.findElement(filterRow[0], "createdBy");
            var creationdate = $telerik.findElement(filterRow[0], "creationdate");

            grid.get_masterTableView().get_filterExpressions().clear();

            if (AccumulatorType.value != "" || AccumulatorCode.value != "" || AccrualTypCode.value != "" || IndivAccrUnitAmt.value != "" || FamAccrUnitAmt.value != "" || EffectiveDate.value != "" || Termdate.value != "" || Description.value != "" || BucketFor.value != "" || lastUpdatedBy.value != "" || lastUpdateDate.value != "" || createdBy.value != "" || creationdate.value != "") {
                rgAccumBucket_AssignValues();
            }

            AccumulatorType.value = "";
            AccumulatorCode.value = "";
            AccrualTypCode.value = "";
            IndivAccrUnitAmt.value = "";
            FamAccrUnitAmt.value = "";
            EffectiveDate.value = "";
            Termdate.value = "";
            Description.value = "";
            BucketFor.value = "";
            lastUpdatedBy.value = "";
            lastUpdateDate.value = "";
            createdBy.value = "";
            creationdate.value = "";
        }


        function lnkAccumClearFilter_OnClientClick(sender) {
            ClearAccumFilter();
            return false;
        }

        function lnkAccumFilter_OnClientClick(sender) {
            if (sender.innerHTML == "Show Filter") {
                $find("<%= rgAccumBucket.ClientID %>").get_masterTableView().showFilterItem();
                sender.innerHTML = "Hide Filter";
                $telerik.findElement($find("<%= rgAccumBucket.ClientID %>").get_element(), "lnkAccumClearFilter").style.display = "";
                rgAccumBucket_OnGridCreated($find("<%= rgAccumBucket.ClientID %>"), '');
            }
            else {
                $find("<%= rgAccumBucket.ClientID %>").get_masterTableView().hideFilterItem();
                sender.innerHTML = "Show Filter";
                $telerik.findElement($find("<%= rgAccumBucket.ClientID %>").get_element(), "lnkAccumClearFilter").style.display = "none";
                ClearAccumFilter();
            }
            return false;
        }

        function ClearAccrualTransacionFilter() {
            var grid = $find("<%= rgAccTranscations.ClientID %>");
            var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
            var grpnum = $telerik.findElement(filterRow[0], "grpnum");
            var PlnNum = $telerik.findElement(filterRow[0], "PlnNum");
            var BenCode = $telerik.findElement(filterRow[0], "BenCode");
            var TransactionUnitAmt = $telerik.findElement(filterRow[0], "TransactionUnitAmt");
            var ClaimRef = $telerik.findElement(filterRow[0], "ClaimRef");
            var DOSFrom = $telerik.findElement(filterRow[0], "DOSFrom");
            var DOSTo = $telerik.findElement(filterRow[0], "DOSTo");
            var PrcCode = $telerik.findElement(filterRow[0], "PrcCode");
            var ProviderName = $telerik.findElement(filterRow[0], "ProviderName");
            var InsuredPtyNum = $telerik.findElement(filterRow[0], "InsuredPtyNum");
            var InsuredName = $telerik.findElement(filterRow[0], "InsuredName");
            var OpenBalIndiv = $telerik.findElement(filterRow[0], "OpenBalIndiv");
            var OpenBalFam = $telerik.findElement(filterRow[0], "OpenBalFam");
            var NoOfMen = $telerik.findElement(filterRow[0], "NoOfMen");
            var IndivMaxAmt = $telerik.findElement(filterRow[0], "IndivMaxAmt");
            var FamMaxAmt = $telerik.findElement(filterRow[0], "FamMaxAmt");
            var IndivMaxUnit = $telerik.findElement(filterRow[0], "IndivMaxUnit");
            var FamMaxUnit = $telerik.findElement(filterRow[0], "FamMaxUnit");
            var rcbActive = $telerik.findControl(filterRow[0], "rcbActive");
            var Stamp = $telerik.findElement(filterRow[0], "Stamp");
            var TrasactionType = $telerik.findElement(filterRow[0], "TrasactionType");
            var Reason = $telerik.findElement(filterRow[0], "Reason");
            var MemberId = $telerik.findElement(filterRow[0], "member_id");

            grid.get_masterTableView().get_filterExpressions().clear();

            if (grpnum.value != "" || PlnNum.value != "" || BenCode.value != "" || TransactionUnitAmt.value != "" || ClaimRef.value != "" || DOSFrom.value != "" || DOSTo.value != "" || PrcCode.value != "" || ProviderName.value != "" || InsuredPtyNum.value != "" || InsuredName.value != "" || OpenBalIndiv.value != "" || OpenBalFam.value != "" || NoOfMen.value != "" || IndivMaxAmt.value != "" || FamMaxAmt.value != "" || IndivMaxUnit.value != "" || FamMaxUnit.value != "" || rcbActive.get_value() != "All" || Stamp.value != "" || TrasactionType.value != "" || Reason.value != "" || MemberId.value != "") {
                BindrgAccTranscationsGrid();
            }

            grpnum.value = "";
            PlnNum.value = "";
            BenCode.value = "";
            TransactionUnitAmt.value = "";
            ClaimRef.value = "";
            DOSFrom.value = "";
            DOSTo.value = "";
            PrcCode.value = "";
            ProviderName.value = "";
            InsuredPtyNum.value = "";
            InsuredName.value = "";
            OpenBalIndiv.value = "";
            OpenBalFam.value = "";
            NoOfMen.value = "";
            IndivMaxAmt.value = "";
            FamMaxAmt.value = "";
            IndivMaxUnit.value = "";
            FamMaxUnit.value = "";
            if (rcbActive.get_value() != "All") {
                rcbActive.findItemByText("All").select();
            }
            Stamp.value = "";
            TrasactionType.value = "";
            Reason.value = "";
            MemberId.value = "";

        }

        function lnkAccrualClearFilter_OnClientClick(sender) {
            ClearAccrualTransacionFilter();
            return false;
        }

        function lnkAccrualFilter_OnClientClick(sender) {
            if (sender.innerHTML == "Show Filter") {
                $find("<%= rgAccTranscations.ClientID %>").get_masterTableView().showFilterItem();
                sender.innerHTML = "Hide Filter";
                $telerik.findElement($find("<%= rgAccTranscations.ClientID %>").get_element(), "lnkAccrualClearFilter").style.display = "";
                rgAccTranscations_OnGridCreated($find("<%= rgAccTranscations.ClientID %>"), '');
            }
            else {
                $find("<%= rgAccTranscations.ClientID %>").get_masterTableView().hideFilterItem();
                sender.innerHTML = "Show Filter";
                $telerik.findElement($find("<%= rgAccTranscations.ClientID %>").get_element(), "lnkAccrualClearFilter").style.display = "none";
                ClearAccrualTransacionFilter();
            }
            return false;
        }

        function rgAccTranscations_OnFilterMenuShowing(sender, eventArgs) {
            column = eventArgs.get_column();
        }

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
                if (column.get_uniqueName() == "Stamp") {
                    if (column.get_uniqueName() == "Stamp") {
                        while (j < items.get_count()) {
                            if (!(items.getItem(j).get_value() in { 'NoFilter': '', 'GreaterThan': 'GreaterThan', 'LessThan': 'LessThan' })) {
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

        function rgAccTranscations_OnRowDataBound(sender, args) {
//            var cbActive = args.get_item().findElement("cbActive");
//            if (cbActive != null) {
//                if (args.get_dataItem()["Active"] == "Y")
//                    cbActive.checked = true;
//                else
//                    cbActive.checked = false;
//            }

            var chkboxActive = document.createElement("input");
            chkboxActive.type = "checkbox";
            chkboxActive.disabled = true;
            var ActiveCell = args.get_item().get_cell("Active");
            if (args.get_dataItem()["Active"] == "Y") {
                chkboxActive.checked = true;
            }
            else {
                chkboxActive.checked = false;
            }
            if (ActiveCell.children.length >= 1) {
                ActiveCell.removeChild(args.get_item().get_cell("Active").childNodes[1]);
            }
            ActiveCell.appendChild(chkboxActive);
        }

    </script>
</telerik:RadScriptBlock>
<div>
    <uc:ucClaimsAccumsearch ID="ucClaimsAccumsearch" runat="server" />
    <uc:ucSearchEmployee ID="ucSearchEmployee" runat="server"></uc:ucSearchEmployee>
    <uc:ucVWAttachments ID="ucVWAttachments" runat="server" />
</div>
<table id="tblAccumulatorQuery" runat="server" width="100%" style="table-layout: fixed;">
    <tr>
        <td>
            <table>
                <tr>
                    <td>
                        <table width="60%">
                            <tr>
                                <td>
                                    <telerik:RadButton ID="rbFind" runat="server" Text="Find" Style="text-align: center"
                                        OnClientClicked="rbAccmFind_OnClientClicked" Width="80px" TabIndex="1" AutoPostBack="false">
                                    </telerik:RadButton>
                                </td>
                                <td style="white-space: nowrap">
                                    <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="200px" MaxLength="40"
                                        ReadOnly="true" TabIndex="2" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                                <td style="white-space: nowrap">
                                    <asp:Label ID="lblLastName" runat="server" Text="Last Name"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbLastName" TabIndex="3" runat="server" Width="200px" MaxLength="40"
                                        ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                                <td style="white-space: nowrap">
                                    <asp:Label ID="lblGender" runat="server" Text="Gender"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbGender" runat="server" ReadOnly="true" Width="100px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <telerik:RadButton ID="rbSearch" TabIndex="5" runat="server" Width="80px" OnClientClicked="rbAccumSearch_OnClientClicked"
                                        Text="Search" AutoPostBack="false">
                                    </telerik:RadButton>
                                </td>
                                <td style="white-space: nowrap">
                                    <asp:Label ID="lblSsn" runat="server" Text="SSN"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbSsn" runat="server" Width="200px" TabIndex="6" MaxLength="12"
                                        ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                                <td style="white-space: nowrap">
                                    <asp:Label ID="lblMarital" runat="server" Text="Marital Status"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbMarital" TabIndex="7" ReadOnly="true" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="200px">
                                    </telerik:RadTextBox>
                                </td>
                                <td style="white-space: nowrap">
                                    <asp:Label ID="lblDOB" runat="server" Text="DOB"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbDOB" TabIndex="8" runat="server" Width="100px" ReadOnly="true"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                           <tr>
                                <td></td>
                                <td style="white-space: nowrap;">
                                    <asp:Label ID="lblMemberId" runat="server" Text="Member ID"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbMemberId" TabIndex="9" runat="server" Width="200px" MaxLength="12" ReadOnly="true"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                                <td valign="middle" colspan="2">
                                    <asp:CheckBox ID="cbCoInsu" runat="server" Text="Co-Ins?" AutoPostBack="false" />
                                    &nbsp;
                                    <asp:CheckBox ID="cbCoPay" runat="server" Text="Co-Pay?" AutoPostBack="false" />
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table id="tblAccumBuckets" runat="server" width="100%" style="table-layout: fixed">
                            <tr>
                                <td>
                                    <asp:Label ID="lblAccBuck" runat="server" Text="Accumulator Buckets"></asp:Label>
                                    <telerik:RadGrid ID="rgAccumBucket" runat="server" Width="100%" AllowFilteringByColumn="true"
                                        AutoGenerateColumns="false" AllowSorting="true">
                                        <ClientSettings EnablePostBackOnRowClick="false">
                                            <Scrolling AllowScroll="true" FrozenColumnsCount="2" UseStaticHeaders="true" />
                                            <ClientEvents OnCommand="rgAccumBucket_OnCommand" OnRowSelected="rgAccumBucket_OnRowSelected"
                                                OnDataBound="Accum_OnDataBound" OnGridCreated="rgAccumBucket_OnGridCreated" />
                                            <Selecting AllowRowSelect="true" />
                                        </ClientSettings>
                                        <GroupingSettings CaseSensitive="false" />
                                        <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="AccId,AccBucId,AccTypeId"
                                            AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                            <NoRecordsTemplate>
                                                No records to display.
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblAccumQuery" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 1%">
                                                        </td>
                                                        <td style="white-space: nowrap">
                                                        </td>
                                                        <td align="right" width="80%">
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 80%">
                                                            <asp:LinkButton ID="lnkAccumClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkAccumClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 80%">
                                                            <asp:LinkButton ID="lnkAccumFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkAccumFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                    AndCurrentFilterFunction="StartsWith" DataField="AccumulatorType" FilterControlAltText="Filter AccumulatorType column"
                                                    FilterControlWidth="70%" HeaderText="Type" SortExpression="AccumulatorType" UniqueName="AccumulatorType">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="AccumulatorCode"
                                                    FilterControlAltText="Filter AccumulatorCode column" HeaderText="Accumulator"
                                                    SortExpression="AccumulatorCode" UniqueName="AccumulatorCode">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="AccrualTypCode"
                                                    FilterControlAltText="Filter AccrualTypCode column" HeaderText="Accrual Type"
                                                    SortExpression="AccrualTypCode" UniqueName="AccrualTypCode">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="IndivAccrUnitAmt"
                                                    FilterControlAltText="Filter IndivAccrUnitAmt column" HeaderText="Individual Unit/Amount"
                                                    SortExpression="IndivAccrUnitAmt" UniqueName="IndivAccrUnitAmt">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="right" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="FamAccrUnitAmt"
                                                    FilterControlAltText="Filter FamAccrUnitAmt column" HeaderText="Family Unit/Amount"
                                                    SortExpression="FamAccrUnitAmt" UniqueName="FamAccrUnitAmt">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="right" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn DataField ="EffectiveDate" HeaderText="Eff Date" DataFormatString ="{0:MM-dd-yyyy}" 
                                                FilterControlWidth="100px" HeaderStyle-Width="150px" DataType="System.DateTime" PickerType ="None" SortExpression="EffectiveDate" 
                                                FilterDateFormat="MM-dd-yyyy" UniqueName ="EffectiveDate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                 ItemStyle-Width ="150px" HeaderStyle-HorizontalAlign ="Center" HeaderStyle-VerticalAlign="Top"
                                                 HeaderStyle-Font-Bold ="true" CurrentFilterFunction ="EqualTo" AndCurrentFilterFunction ="EqualTo" AutoPostBackOnFilter ="true">
                                                 </telerik:GridDateTimeColumn>
                                                  <telerik:GridDateTimeColumn DataField ="Termdate" HeaderText="Term Date" DataFormatString ="{0:MM-dd-yyyy}" 
                                                FilterControlWidth="100px" HeaderStyle-Width="150px" DataType="System.DateTime" PickerType ="None" SortExpression="Termdate" 
                                                FilterDateFormat="MM-dd-yyyy" UniqueName ="Termdate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                 ItemStyle-Width ="150px" HeaderStyle-HorizontalAlign ="Center" HeaderStyle-VerticalAlign="Top"
                                                 HeaderStyle-Font-Bold ="true" CurrentFilterFunction ="EqualTo" AndCurrentFilterFunction ="EqualTo" AutoPostBackOnFilter ="true">
                                                 </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="Description"
                                                    FilterControlAltText="Filter Description column" HeaderText="Description" SortExpression="Description"
                                                    UniqueName="Description">
                                                    <HeaderStyle Width="200px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="BucketFor"
                                                    FilterControlAltText="Filter BucketFor column" HeaderText="Bucket For" SortExpression="BucketFor"
                                                    UniqueName="BucketFor">
                                                    <HeaderStyle Width="250px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="lastUpdatedBy"
                                                    FilterControlAltText="Filter lastUpdatedBy column" HeaderText="Last Updated By"
                                                    SortExpression="lastUpdatedBy" UniqueName="lastUpdatedBy">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                 <telerik:GridDateTimeColumn DataField ="lastUpdateDate" HeaderText="Last Update Date" DataFormatString ="{0:MM-dd-yyyy}" 
                                                FilterControlWidth="100px" HeaderStyle-Width="150px" DataType="System.DateTime" PickerType="None" SortExpression="lastUpdateDate" 
                                                FilterDateFormat="MM-dd-yyyy" UniqueName ="lastUpdateDate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                 ItemStyle-Width ="150px" HeaderStyle-HorizontalAlign ="Center" HeaderStyle-VerticalAlign="Top"
                                                 HeaderStyle-Font-Bold ="true" CurrentFilterFunction ="EqualTo" AndCurrentFilterFunction ="EqualTo" AutoPostBackOnFilter ="true">
                                                 </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="createdBy"
                                                    FilterControlAltText="Filter createdBy column" HeaderText="Created By" SortExpression="createdBy"
                                                    UniqueName="createdBy">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                 <telerik:GridDateTimeColumn DataField ="creationdate" HeaderText="Creation Date" DataFormatString ="{0:MM-dd-yyyy}" 
                                                FilterControlWidth="100px" HeaderStyle-Width="150px" DataType="System.DateTime" PickerType ="None" SortExpression="creationdate" 
                                                FilterDateFormat="MM-dd-yyyy" UniqueName ="creationdate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                 ItemStyle-Width ="150px" HeaderStyle-HorizontalAlign ="Center" HeaderStyle-VerticalAlign="Top"
                                                 HeaderStyle-Font-Bold ="true" CurrentFilterFunction ="EqualTo" AndCurrentFilterFunction ="EqualTo" AutoPostBackOnFilter ="true">
                                                 </telerik:GridDateTimeColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table id="tblAccLvl" runat="server" width="100%" style="table-layout: fixed">
                            <tr>
                                <td>
                                    <asp:Label ID="lblAccrualTransc" runat="server" Text="Accrual Transactions"></asp:Label>
                                    <telerik:RadGrid ID="rgAccTranscations" runat="server" Width="100%" AllowFilteringByColumn="true"
                                        AutoGenerateColumns="false" AllowSorting="true">
                                        <ClientSettings>
                                            <Scrolling AllowScroll="true" FrozenColumnsCount="4" UseStaticHeaders="true" />
                                            <ClientEvents OnCommand="rgAccTranscations_OnCommand" OnDataBound="Accum_OnDataBound"
                                                OnGridCreated="rgAccTranscations_OnGridCreated" OnRowSelected="rgAccTranscations_OnRowSelected" OnRowDataBound="rgAccTranscations_OnRowDataBound" OnFilterMenuShowing ="rgAccTranscations_OnFilterMenuShowing" />
                                            <Selecting AllowRowSelect="true" />
                                        </ClientSettings>
                                        <FilterMenu OnClientShown="MenuShowing" />
                                        <GroupingSettings CaseSensitive="false" />
                                        <MasterTableView AutoGenerateColumns="false" EditMode="EditForms" ClientDataKeyNames="GrpID,PlnID,Attach_count"
                                            AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                            <NoRecordsTemplate>
                                                No records to display.
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblAccrual" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 1%">
                                                        </td>
                                                        <td style="white-space: nowrap; width: 5%">
                                                        </td>
                                                        <td style="width: 80%">
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 80%">
                                                            <asp:LinkButton ID="lnkAccrualClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkAccrualClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 80%">
                                                            <asp:LinkButton ID="lnkAccrualFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkAccrualFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <%--<telerik:GridTemplateColumn UniqueName="ViewAttach" HeaderStyle-HorizontalAlign="Center"
                                                    AllowFiltering="false" HeaderStyle-VerticalAlign="Top" HeaderStyle-Wrap="false"
                                                    HeaderStyle-Font-Bold="true" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="center"
                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="30px" ItemStyle-Wrap="false">
                                                    <ItemTemplate>
                                                        <asp:ImageButton ID="ibAttachment" runat="server" ToolTip="Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                            Width="18px" Height="18px" OnClientClick="return ibAttachment_OnClientClick(this);" />
                                                    </ItemTemplate>
                                                </telerik:GridTemplateColumn>--%>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="60%" DataField="GrpNum"
                                                    FilterControlAltText="Filter GrpNum column" HeaderText="Group" SortExpression="GrpNum"
                                                    UniqueName="grpnum">
                                                    <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="60%" DataField="PlnNum"
                                                    FilterControlAltText="Filter PlnNum column" HeaderText="Plan" SortExpression="PlnNum"
                                                    UniqueName="PlnNum">
                                                    <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="60%" DataField="BenCode"
                                                    FilterControlAltText="Filter BenCode column" HeaderText="Benefit Code" SortExpression="BenCode"
                                                    UniqueName="BenCode">
                                                    <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                    FilterControlWidth="60%" DataField="TransactionUnitAmt" FilterControlAltText="Filter TransactionUnitAmt column"
                                                    HeaderText="Txn Amt/Unit" SortExpression="TransactionUnitAmt" UniqueName="TransactionUnitAmt">
                                                    <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="ClaimRef"
                                                    FilterControlAltText="Filter ClaimRef column" HeaderText="Claim Ref" SortExpression="ClaimRef"
                                                    UniqueName="ClaimRef">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                 <telerik:GridDateTimeColumn DataField ="DOSFrom" HeaderText="DOS From" DataFormatString ="{0:MM-dd-yyyy}" 
                                                FilterControlWidth="100px" HeaderStyle-Width="150px" DataType="System.DateTime" PickerType ="None" SortExpression="DOSFrom" 
                                                FilterDateFormat="MM-dd-yyyy" UniqueName ="DOSFrom" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                 ItemStyle-Width ="150px" HeaderStyle-HorizontalAlign ="Center" HeaderStyle-VerticalAlign="Top"
                                                 HeaderStyle-Font-Bold ="true" CurrentFilterFunction ="EqualTo" AndCurrentFilterFunction ="EqualTo" AutoPostBackOnFilter ="true">
                                                 </telerik:GridDateTimeColumn>
                                                   <telerik:GridDateTimeColumn DataField ="DOSTo" HeaderText="DOS To" DataFormatString ="{0:MM-dd-yyyy}" 
                                                FilterControlWidth="100px" HeaderStyle-Width="150px" DataType="System.DateTime" PickerType ="None" SortExpression="DOSTo" 
                                                FilterDateFormat="MM-dd-yyyy" UniqueName ="DOSTo" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                 ItemStyle-Width ="150px" HeaderStyle-HorizontalAlign ="Center" HeaderStyle-VerticalAlign="Top"
                                                 HeaderStyle-Font-Bold ="true" CurrentFilterFunction ="EqualTo" AndCurrentFilterFunction ="EqualTo" AutoPostBackOnFilter ="true">
                                                 </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="PrcCode"
                                                    FilterControlAltText="Filter PrcCode column" HeaderText="Proc Code" SortExpression="PrcCode"
                                                    UniqueName="PrcCode">
                                                    <HeaderStyle Width="140px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="140px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="ProviderName"
                                                    FilterControlAltText="Filter ProviderName column" HeaderText="Provider Name"
                                                    SortExpression="ProviderName" UniqueName="ProviderName">
                                                    <HeaderStyle Width="250px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="InsuredPtyNum"
                                                    FilterControlAltText="Filter InsuredPtyNum column" HeaderText="Insured SSN" SortExpression="InsuredPtyNum"
                                                    UniqueName="InsuredPtyNum">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" 
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="member_id"
                                                    FilterControlAltText="Filter member_id column" HeaderText="Member ID" SortExpression="member_id" 
                                                    UniqueName="member_id">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="InsuredName"
                                                    FilterControlAltText="Filter InsuredName column" HeaderText="Insured Name" SortExpression="InsuredName"
                                                    UniqueName="InsuredName">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="OpenBalIndiv"
                                                    FilterControlAltText="Filter OpenBalIndiv column" HeaderText="Open Balance Indiv"
                                                    SortExpression="OpenBalIndiv" UniqueName="OpenBalIndiv">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="OpenBalFam"
                                                    FilterControlAltText="Filter OpenBalFam column" HeaderText="Open Balance Family"
                                                    SortExpression="OpenBalFam" UniqueName="OpenBalFam">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="NoOfMen"
                                                    FilterControlAltText="Filter NoOfMen column" HeaderText="No. of Members" SortExpression="NoOfMen"
                                                    UniqueName="NoOfMen">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                    FilterControlWidth="70%" DataField="IndivMaxAmt" FilterControlAltText="Filter IndivMaxAmt column"
                                                    HeaderText="Indiv Max Amt" SortExpression="IndivMaxAmt" UniqueName="IndivMaxAmt">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                    FilterControlWidth="70%" DataField="FamMaxAmt" FilterControlAltText="Filter FamMaxAmt column"
                                                    HeaderText="Family Max Amt" SortExpression="FamMaxAmt" UniqueName="FamMaxAmt">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                    FilterControlWidth="70%" DataField="IndivMaxUnit" FilterControlAltText="Filter IndivMaxUnit column"
                                                    HeaderText="Indiv Max Unit" SortExpression="IndivMaxUnit" UniqueName="IndivMaxUnit">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                    FilterControlWidth="70%" DataField="FamMaxUnit" FilterControlAltText="Filter FamMaxUnit column"
                                                    HeaderText="Family Max Unit" SortExpression="FamMaxUnit" UniqueName="FamMaxUnit">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn DataField="Active" FilterControlAltText="Filter Active column"
                                                    HeaderText="Active" SortExpression="Active" UniqueName="Active" AutoPostBackOnFilter="true"
                                                    FilterControlWidth="40px">
                                                   <%-- <ItemTemplate>
                                                        <asp:CheckBox ID="cbActive" runat="server" Enabled="false" />
                                                     </ItemTemplate>--%>
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbActive" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Active").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbActive_OnClientSelectedIndexChanged">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbActFlag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbActive_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("Active", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("Active", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                </telerik:GridTemplateColumn>
                                                 <telerik:GridDateTimeColumn DataField ="Stamp" HeaderText="Time Stamp" DataFormatString ="{0:MM-dd-yyyy hh:mm:ss tt}"
                                                FilterControlWidth="100px" HeaderStyle-Width="150px" DataType="System.DateTime" PickerType ="None" SortExpression="Stamp" 
                                                FilterDateFormat="MM-dd-yyyy hh:mm:ss tt" UniqueName ="Stamp" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                 ItemStyle-Width ="150px" HeaderStyle-HorizontalAlign ="Center" HeaderStyle-VerticalAlign="Top" 
                                                 HeaderStyle-Font-Bold ="true" CurrentFilterFunction ="EqualTo" AndCurrentFilterFunction ="EqualTo" AutoPostBackOnFilter ="false">
                                                 </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="TrasactionType"
                                                    FilterControlAltText="Filter TrasactionType column" HeaderText="Transaction Type"
                                                    SortExpression="TrasactionType" UniqueName="TrasactionType">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                    AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataField="Reason"
                                                    FilterControlAltText="Filter Reason column" HeaderText="Reason" SortExpression="Reason"
                                                    UniqueName="Reason">
                                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="false" />
                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                            <tr align="right">
                                <td>
                                    <telerik:RadButton ID="rbAccrualAttachment" runat="server" Text="Attachments" AutoPostBack="false"
                                        OnClientClicked="rbAccrualAttachment_OnClientClick" Style="display: none">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
