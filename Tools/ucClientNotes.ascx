<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucClientNotes.ascx.vb"
    Inherits="Tools_ucClientNotes" %>
<style type="text/css">
    #ucClientNotes_rwNotes_C_rgNotes .rgAdvPart
    {
        display: none;
    }
</style>
<telerik:RadAjaxLoadingPanel ID="ralpNotes" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbNotes" runat="server">
    <script language="javascript" type="text/javascript">


        var browserWinNotesHeight;
        var browserWinNotesWidth;
        var NotesMode;

        function rgNotes_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var gridMaxHt = 280;
            var rwNotes = $find("<%= rwNotes.ClientID %>");

            if (sender.get_masterTableView() != null) {
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            }

            if (scrollArea != null && dataHeight != null) {
                if (gridMaxHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = gridMaxHt + "px";
                }
            }

            if (rwNotes != null) {
                rwNotes.set_height(document.getElementById("<%= tblUpdateNotes.ClientID %>").clientHeight + 70 + "px");
            }
        }

        function ResizeNoteWindow() {
            if (typeof (window.innerWidth) == 'number') {
                //Non-IE                  
                browserWinNotesHeight = window.innerHeight;
                browserWinNotesWidth = window.innerWidth;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'                   
                browserWinNotesHeight = document.documentElement.clientHeight;
                browserWinNotesWidth = document.documentElement.clientWidth;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                browserWinNotesHeight = document.body.clientHeight;
                browserWinNotesWidth = document.body.clientWidth;
            }
        }

        function rwNotes_OnClientShow(sender, args) {
            document.getElementById("<%= tblAddNotes.ClientID %>").style.display = "none";
            if ($telerik.findElement($find("<%= rgNotes.ClientID %>").get_element(), "lnkNotesFltr").innerHTML == "Hide Filter")
                $telerik.findElement($find("<%= rgNotes.ClientID %>").get_element(), "lnkNotesFltr").click();
            ResizeNoteWindow();
            rgNotes_OnGridCreated($find("<%= rgNotes.ClientID %>"), '');
            document.getElementById("<%=divNotes.ClientID %>").style.Width = browserWinNotesWidth - 500 + "px";
            document.getElementById("<%=divNotes.ClientID %>").style.Height = browserWinNotesHeight - 100 + "px";
        }

        function lnkCSComment_OnClientClick(sender) {
            var Browser = navigator.userAgent;
            var ItemIndex = sender.parentElement.parentElement.rowIndex - 1;
            $find("<%= rgNotes.ClientID %>").get_masterTableView().clearSelectedItems();
            $find("<%= rgNotes.ClientID %>").get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);

            var comment = $find("<%= rgNotes.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("comments");
            $get("divCSComment").innerText = comment;
            $find("<%= rwCSComment.ClientID %>").show();
            return false;
        }


        function rcbNotType_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                var lblAction = sender.get_selectedItem().get_attributes().getAttribute("not_action_type")
                document.getElementById(sender.get_id().replace("rcbNotType", "lblActions")).innerHTML = lblAction;

                var lblDesc = sender.get_selectedItem().get_attributes().getAttribute("description")
                document.getElementById(sender.get_id().replace("rcbNotType", "lblDescriptions")).innerHTML = lblDesc;
            }
        }

        function rcbNotType_OnClientTextChange(sender, args) {
            if (sender.get_value() == "") {
                document.getElementById(sender.get_id().replace("rcbNotType", "lblActions")).innerHTML = "";
                document.getElementById(sender.get_id().replace("rcbNotType", "lblDescriptions")).innerHTML = "";
            }
        }

        function rbConfirm_OnClientClicked(sender, args) {
            if ($find("<%= rgNotes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                var not_id = $find("<%= rgNotes.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("not_id");
                wsBackStage.GetNoteConfirmation(not_id, GetNoteSuccess, GetNoteFailure);
            }
            else {
                alert("Please select the record");
            }
        }

        function GetNoteSuccess(dataValues) {
            if ($find("<%= rgNoteConfirmation.ClientID %>") != null) {
                var tableView = $find("<%= rgNoteConfirmation.ClientID %>").get_masterTableView();
                tableView.set_dataSource(new Array());
                tableView.dataBind();

                if (dataValues[0] != undefined) {
                    if (dataValues[0].Err_msg == "SUCCESS") {
                        tableView.set_dataSource(dataValues);
                        tableView.dataBind();
                        $find("<%=rwNoteConfirm.ClientID %>").show();
                    }
                    else if (dataValues[0].Err_msg == "NO RECORD") {
                        alert("Notes confirmations does not exists");
                    }
                }
                else {
                    alert(dataValues.get_message());
                }
            }
        }

        function GetNoteFailure(result) {
            alert(result.get_message());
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

        function rgNoteConfirmation_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (scrollArea != null) {
                if (150 > dataHeight) {
                    scrollArea.style.height = dataHeight + 100 + "px";
                }
                else {
                    scrollArea.style.height = (150 * 0.6) + "px";
                }
            }

        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 13) || (args.get_keyCode == 10)) {
                args.set_cancel(true);
            }
        }

        function rgNotes_OnCommand(sender, args) {
            if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                GetBindNotes();
                args.set_cancel(true);
            }

            if (args.get_commandName() == "Edit") {
                var CusteditedIndex = args.get_commandArgument();

                sender.get_masterTableView().clearSelectedItems();
                sender.get_masterTableView().get_dataItems()[CusteditedIndex].set_selected(true);
                NotesMode = "UPDATE";



                var Effective_date = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("effective_date");
                var Rev_Date = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("review_date");
                var Comment = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("comments");
                var not_action_type = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("not_action_type");
                var description = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description");
                var not_type_code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("not_type_code");
                var not_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("not_id");
                var termination_date;


                if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("termination_date") != null) {
                    termination_date = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("termination_date");
                }
                else {
                    termination_date = null;
                }


                var rdpEffDate = $find("<%= rwNotes.ClientID %>" + "_C_rdpEffDate")
                var rdpReviewDate = $find("<%= rwNotes.ClientID %>" + "_C_rdpReviewDate")
                var rcbNotType = $find("<%= rwNotes.ClientID %>" + "_C_rcbNotType")
                var lblActions = document.getElementById("<%= rwNotes.ClientID %>" + "_C_lblActions")
                var lblDescriptions = document.getElementById("<%= rwNotes.ClientID %>" + "_C_lblDescriptions")
                var rtbNotesComment = $find("<%= rwNotes.ClientID %>" + "_C_rtbNotesComment")
                var rdpTermDate = $find("<%= rwNotes.ClientID %>" + "_C_rdpTermDate")
                var lblNoteTypeCode = document.getElementById("<%= rwNotes.ClientID %>" + "_C_lblNoteTypeCode")


                lblNoteTypeCode.style.display = ""
                lblNoteTypeCode.innerHTML = not_type_code;
                rdpEffDate.get_dateInput().disable();
                rdpReviewDate.get_dateInput().disable();
                rcbNotType.set_visible(false);
                rtbNotesComment._textBoxElement.readOnly = true;

                $telerik.findElement(document, "tblUpdateNotes").style.display = "none"
                document.getElementById("<%= tblAddNotes.ClientID %>").style.display = "";
                $find("<%= rwNotes.ClientID %>").set_height("300px");

                var EffDate = new Date(Effective_date);
                var RevDate = new Date(Rev_Date);
                var TermDate;
                if (termination_date == null) {
                    TermDate = null;
                }
                else {
                    TermDate = new Date(termination_date);
                }

                rdpEffDate.set_selectedDate(EffDate);
                rdpTermDate.set_selectedDate(TermDate);
                rdpReviewDate.set_selectedDate(RevDate);
                rtbNotesComment.set_value(Comment);
                rcbNotType.set_value(not_id);
                rcbNotType.set_text(not_type_code);
                lblActions.innerHTML = not_action_type;
                lblDescriptions.innerHTML = description;
                args.set_cancel(true);
            }
        }

        function rwNotes_OnClientClose(sender, args) {
            var rgNotes = $find("<%= rgNotes.ClientID %>").get_masterTableView();
            document.getElementById("<%= hfContextId.ClientID %>").value = "";
            document.getElementById("<%= hfGrpID.ClientID %>").value = "";
            document.getElementById("<%= hfPlnClmInfoId.ClientID %>").value = "";
            document.getElementById("<%= hfPtyID.ClientID %>").value = "";
            document.getElementById("<%= hfProviderPtyId.ClientID %>").value = "";
            document.getElementById("<%= hfClmHdrID.ClientID %>").value = "";
            document.getElementById("<%= hfBnkAccID.ClientID %>").value = "";
            document.getElementById("<%= hfExecFlag.ClientID %>").value = "";

            if (rgNotes != null) {
                rgNotes.set_dataSource(new Array());
                rgNotes.dataBind();
                $find("<%= rwNotes.ClientID%>").Close();
            }

            // While closing the notes radwindow, Added by karthick
            if (typeof ucNotesClose == 'function')
                ucNotesClose();
        }


        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function rtbComment_OnBlur(sender, args) {
            var rtbCommt = sender;
            rtbCommt.set_value(rtbCommt.get_value().replace(/\< /g, '<'));
            rtbCommt.set_value(rtbCommt.get_value().replace(/\</g, '< '));
        }

        function rwCSComment_OnClientBeforeShow(sender, args) {
            sender.set_height($find("<%= rwNotes.ClientID %>").get_height());
        }

        function rwCSComment_OnClientClose(sender, args) {
            $get("divCSComment").innerText = "";
        }

        function rwNotes_OnClientBeforeClose(sender, args) {
            if (($find("<%= rgNotes.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgNotes.ClientID %>").get_masterTableView().get_editItems().length > 0)) {
                alert("Please save or cancel the changes");
                args.set_cancel(true);
            }
        }

        function BindEmptyNotesGrid() {
            document.getElementById("<%= tblUpdateNotes.ClientID %>").style.display = "";
            var rgNotes = $find("<%= rgNotes.ClientID %>").get_masterTableView();
            rgNotes.set_virtualItemCount(0);
            rgNotes.set_dataSource(new Array());
            rgNotes.dataBind();

            var scrollArea = $find("<%= rgNotes.ClientID %>").GridDataDiv;
            scrollArea.style.height = "30px";
        }

        function GetBindNotes() {
            $find("<%= ralpNotes.ClientID %>").show("<%= tblUpdateNotes.ClientID %>");
            var context = document.getElementById("<%= hfContextId.ClientID %>").value;
            var GrpID = document.getElementById("<%= hfGrpID.ClientID %>").value;
            var PlnClmInfoID = document.getElementById("<%= hfPlnClmInfoId.ClientID %>").value;
            var PtyID = document.getElementById("<%= hfPtyID.ClientID %>").value;
            var ProViderPtyID = document.getElementById("<%= hfProviderPtyId.ClientID %>").value;
            var ClmHdrID = document.getElementById("<%= hfClmHdrID.ClientID %>").value;
            var BnkAccID = document.getElementById("<%= hfBnkAccID.ClientID %>").value;
            var ExeFlag = document.getElementById("<%= hfExecFlag.ClientID %>").value;
            var filterExpressions = "";
            var CurrentPageIndex = $find("<%= rgNotes.ClientID %>").get_masterTableView().get_currentPageIndex();
            var pageSize = $find("<%= rgNotes.ClientID %>").get_masterTableView().get_pageSize();
            var sortExpressions = $find("<%= rgNotes.ClientID %>").get_masterTableView().get_sortExpressions();
            filterExpressions = $find("<%= rgNotes.ClientID %>").get_masterTableView().get_filterExpressions();

            sortExpressionsAsSQL = sortExpressions.toString();
            filterExpressionsAsSQL = filterExpressions.toString();

            wsBackStage.GetNotes(CurrentPageIndex, pageSize, context, GrpID, PlnClmInfoID, PtyID, ProViderPtyID, ClmHdrID, BnkAccID, ExeFlag, sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetBindNotesSuccess, GetBindNotesFailure)

            function GetBindNotesSuccess(result) {
                var rgNotes = $find("<%= rwNotes.ClientID %>" + "_C_rgNotes").get_masterTableView();
                var rwNotes = $find("<%= rwNotes.ClientID %>");
                rgNotes.set_dataSource(new Array());
                rgNotes.dataBind();


                if (result[0].ErrMsg == "SUCCESS") {
                    rgNotes.set_virtualItemCount(result[0].RowCount);
                    rgNotes.set_dataSource(result);
                    rgNotes.dataBind();
                    rgNotes_OnGridCreated($find("<%= rgNotes.ClientID %>"), '');
                    rwNotes.set_title("Notes for " + result[0].window_title);
                    ResizeNoteWindow();
                    rgNotes_OnGridCreated($find("<%= rgNotes.ClientID %>"), '');

                }
                else if (result[0].ErrMsg == "NO RECORD") {
                    ResizeNoteWindow();
                    rwNotes.set_title("Notes for " + result[0].window_title);
                    rgNotes_OnGridCreated($find("<%= rgNotes.ClientID %>"), '');


                }
                else {
                    alert(result[0].ErrMsg);
                }
                $find("<%= ralpNotes.ClientID %>").hide("<%= tblUpdateNotes.ClientID %>");
            }


            function GetBindNotesFailure(result) {
                $find("<%= ralpNotes.ClientID %>").hide("<%= tblUpdateNotes.ClientID %>");
                alert(result.get_message());
            }
        }

        function rgNotes_OnRowDataBound(sender, args) {
            var GridItems = sender.get_masterTableView().get_dataItems();

            if (GridItems.length >= 1) {
                GridItems[0].set_selected(true);
            }

            if (args.get_item().findElement("lnkCSComment") != null) {
                if (args.get_dataItem()["comments"].length > 1) {
                    args.get_item().findElement("lnkCSComment").innerHTML = args.get_dataItem()["comments"];
                }
            }
            if (args.get_item().findElement("lnkContext") != null) {
                if (args.get_dataItem()["letter_cnt"] == "SHOW")
                    args.get_item().findElement("lnkContext").innerHTML = args.get_dataItem()["context"];
                else
                    args.get_item().findElement("lnkContext").innerHTML = "";

                if (args.get_dataItem()["letter_cnt"] == "DONT_SHOW")
                    args.get_item().findElement("lblContext").innerHTML = args.get_dataItem()["context"];
                else
                    args.get_item().findElement("lblContext").innerHTML = "";
            }



            //Mangage_update -BEGIN //

            var Execute_flag = document.getElementById("<%= hfExecFlag.ClientID %>").value;
            var User_can_mod = args.get_dataItem()["user_can_mode"]
            var Created_by = args.get_dataItem()["created_by"]
            var Term_date = args.get_dataItem()["termination_date"]

            if (Execute_flag == "N") {
                if (Term_date == null) {
                    if ((User_can_mod == "Y") || (Created_by == document.getElementById("<%= hfCurrentUser.ClientID %>").value)) {

                        args.get_item().findElement("EditButton").style.visibility = ""
                    }
                    else {
                        args.get_item().findElement("EditButton").style.visibility = "hidden"
                    }
                }
                else {
                    args.get_item().findElement("EditButton").style.visibility = "hidden"
                }
            }

            //Mangage_update -BEGIN //
        }

        function lnkNotesFltr_OnClientClick(sender) {
            if (sender.innerHTML == "Show Filter") {
                $find("<%= rgNotes.ClientID %>").get_masterTableView().showFilterItem();
                sender.innerHTML = "Hide Filter";
                $telerik.findElement($find("<%= rgNotes.ClientID %>").get_element(), "lnkNotesClearFilter").style.display = "";
                rgNotes_OnGridCreated($find("<%= rgNotes.ClientID %>"), "");
            }
            else {
                $find("<%= rgNotes.ClientID %>").get_masterTableView().hideFilterItem();
                sender.innerHTML = "Show Filter";
                $telerik.findElement($find("<%= rgNotes.ClientID %>").get_element(), "lnkNotesClearFilter").style.display = "none";
                ClearNotesFilter();
            }
            return false;
        }

        function lnkNotesClearFilter_OnClientClick(sender) {
            ClearNotesFilter()
            return false;
        }

        function ClearNotesFilter() {
            var grid = $find("<%= rgNotes.ClientID %>");
            var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
            var context = $telerik.findElement(filterRow[0], "context");
            var not_type_code = $telerik.findElement(filterRow[0], "not_type_code");
            var not_action_type = $telerik.findElement(filterRow[0], "not_action_type");
            var effective_date = $telerik.findElement(filterRow[0], "effective_date");
            var termination_date = $telerik.findElement(filterRow[0], "termination_date");
            var comments = $telerik.findElement(filterRow[0], "comments");
            var context_description = $telerik.findElement(filterRow[0], "context_description");
            var description = $telerik.findElement(filterRow[0], "Notedescription");
            var review_date = $telerik.findElement(filterRow[0], "review_date");
            var creation_date = $telerik.findElement(filterRow[0], "creation_date");
            var created_by = $telerik.findElement(filterRow[0], "created_by");
            var termed_by = $telerik.findElement(filterRow[0], "termed_by");

            grid.get_masterTableView().get_filterExpressions().clear();

            if (context.value != "" || not_type_code.value != "" || not_action_type.value != "" || effective_date.value != "" || termination_date.value != "" || comments.value != "" || context_description.value != "" || description.value != "" || review_date.value != "" || creation_date.value != "" || created_by.value != "" || termed_by.value != "") {
                GetBindNotes();
            }

            context.value = "";
            not_type_code.value = "";
            not_action_type.value = "";
            effective_date.value = "";
            termination_date.value = "";
            comments.value = "";
            context_description.value = "";
            description.value = "";
            review_date.value = "";
            creation_date.value = "";
            created_by.value = "";
            termed_by.value = "";
        }

        function AddNewNotes_OnClientClick(sender) {

            var rdpEffDate = $find("<%= rwNotes.ClientID %>" + "_C_rdpEffDate");
            var rdpReviewDate = $find("<%= rwNotes.ClientID %>" + "_C_rdpReviewDate")
            var rcbNotType = $find("<%= rwNotes.ClientID %>" + "_C_rcbNotType")
            var lblActions = document.getElementById("<%= rwNotes.ClientID %>" + "_C_lblActions");
            var lblDescriptions = document.getElementById("<%= rwNotes.ClientID %>" + "_C_lblDescriptions")
            var rtbNotesComment = $find("<%= rwNotes.ClientID %>" + "_C_rtbNotesComment")
            var rdpTermDate = $find("<%= rwNotes.ClientID %>" + "_C_rdpTermDate")
            var lblNoteTypeCode = document.getElementById("<%= rwNotes.ClientID %>" + "_C_lblNoteTypeCode")


            lblNoteTypeCode.style.display = "none"
            rdpEffDate.get_dateInput().enable();
            rdpReviewDate.get_dateInput().enable();
            rtbNotesComment._textBoxElement.readOnly = false;

            rcbNotType.set_visible(true);

            wsBackStage.GetServerCurrentDate(GetServerCurrentDateSuccess, GetServerCurrentDateFailure); //Added by Karthik on 10-19-2016

            rcbNotType.set_text("");
            rcbNotType.set_value("");
            rtbNotesComment.set_value("");
            rdpTermDate.set_selectedDate(null);

            lblActions.innerHTML = "";
            lblDescriptions.innerHTML = "";
            $telerik.findElement(document, "tblUpdateNotes").style.display = "none"
            document.getElementById("<%= tblAddNotes.ClientID %>").style.display = "";
            $find("<%= rwNotes.ClientID %>").set_height("320px");
            NotesMode = "INSERT";

            rdpEffDate.get_dateInput().focus();
            return false;
        }

        function GetServerCurrentDateSuccess(retDate) {
            var rdpEffDate = $find("<%= rwNotes.ClientID %>" + "_C_rdpEffDate");
            var rdpReviewDate = $find("<%= rwNotes.ClientID %>" + "_C_rdpReviewDate");
            rdpEffDate.set_selectedDate(retDate);
            rdpReviewDate.set_selectedDate(retDate);
        }

        function GetServerCurrentDateFailure(retVal) {
            alert(retVal.get_message());
        }

        function rbNotesCancel_OnClientClicked(sender, args) {
            $telerik.findElement(document, "tblUpdateNotes").style.display = ""
            document.getElementById("<%= tblAddNotes.ClientID %>").style.display = "none";
            rgNotes_OnGridCreated($find("<%= rgNotes.ClientID %>"), '');
        }


        function rcbNotType_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
        }

        function rcbNotType_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    var item = sender.findItemByValue(sender.get_items().getItem(0).get_value());
                    if (item != null) {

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
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                            sender.get_items().clear();
                            sender.hideDropDown();
                            return false;
                        }
                    }
                }
            }
        }

        function rbNotesSave_OnClientClicked(sender, args) {
            var rdpEffDate = $find(sender.get_id().replace("rbNotesSave", "rdpEffDate"));
            var rdpReviewDate = $find(sender.get_id().replace("rbNotesSave", "rdpReviewDate"));
            var rcbNotType = $find(sender.get_id().replace("rbNotesSave", "rcbNotType"));
            var comments = $find(sender.get_id().replace("rbNotesSave", "rtbNotesComment"));
            var term_date = $find(sender.get_id().replace("rbNotesSave", "rdpTermDate"));
            var Effective_date, Termination_Date;
            var l_grp_id = "";
            var l_clm_hdr_id = "";
            var l_pty_id = "";
            var l_bnk_acc_id = "";
            var l_pln_clm_info_id = "";

            if (document.getElementById("<%= hfContextId.ClientID %>").value == "GRP_ID") {
                l_grp_id = document.getElementById("<%= hfGrpID.ClientID %>").value;
            }
            else if (document.getElementById("<%= hfContextId.ClientID %>").value == "CLM_HDR_ID") {
                l_clm_hdr_id = document.getElementById("<%= hfClmHdrID.ClientID %>").value;
            }
            else if (document.getElementById("<%= hfContextId.ClientID %>").value == "BNK_ACC_ID") {
                l_bnk_acc_id = document.getElementById("<%= hfBnkAccID.ClientID %>").value;
            }
            else if (document.getElementById("<%= hfContextId.ClientID %>").value == "PLN_CLM_INFO") {
                l_pln_clm_info_id = document.getElementById("<%= hfPlnClmInfoId.ClientID %>").value;
            }
            else if (document.getElementById("<%= hfContextId.ClientID %>").value == "PTY_ID") {
                l_pty_id = document.getElementById("<%= hfPtyID.ClientID %>").value;
            }

            if ($find("<%= rgNotes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {

                var Not_id = $find("<%= rgNotes.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("not_id")
            }

            if (rdpEffDate.get_selectedDate() == null) {
                Effective_date = "";
            }
            else {
                Effective_date = rdpEffDate.get_selectedDate().format("MM-dd-yyyy");
            }

            if (term_date.get_selectedDate() == null) {
                Termination_Date = "";
            }
            else {
                Termination_Date = term_date.get_selectedDate().format("MM-dd-yyyy");
            }

            if (NotesMode == "INSERT") {
                if (rcbNotType.get_value() != "" && comments.get_value() != "" && rdpReviewDate.get_selectedDate() != null) {
                    $find("<%= ralpNotes.ClientID %>").show("<%=tblAddNotes.ClientID %>");
                    wsBackStage.NotesEntry(Effective_date, rdpReviewDate.get_selectedDate().format("MM-dd-yyyy"), comments.get_value(), l_grp_id, rcbNotType.get_value(), l_clm_hdr_id, l_bnk_acc_id, l_pln_clm_info_id, l_pty_id, Termination_Date, GetNotesSaveSuccess, GetNotesSaveFailure)
                }

                function GetNotesSaveSuccess(result) {

                    if (result == "SUCCESS") {
                        $telerik.findElement(document, "tblUpdateNotes").style.display = ""
                        document.getElementById("<%= tblAddNotes.ClientID %>").style.display = "none";
                        rgNotes_OnGridCreated($find("<%= rgNotes.ClientID %>"), '');
                        GetBindNotes();
                        NotesMode = "";
                    }
                    else {
                        alert(result);
                    }
                    $find("<%= ralpNotes.ClientID %>").hide("<%=tblAddNotes.ClientID %>");
                }


                function GetNotesSaveFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpNotes.ClientID %>").hide("<%=tblAddNotes.ClientID %>");
                }
            }


            if (NotesMode == "UPDATE") {
                $find("<%= ralpNotes.ClientID %>").show("<%=tblAddNotes.ClientID %>");
                wsBackStage.UpdateNotes(Not_id, Termination_Date, GetUpdateSuccess, GetUpdateFailure)


                function GetUpdateSuccess(result) {
                    if (result == "SUCCESS") {
                        $telerik.findElement(document, "tblUpdateNotes").style.display = ""
                        document.getElementById("<%= tblAddNotes.ClientID %>").style.display = "none";
                        rgNotes_OnGridCreated($find("<%= rgNotes.ClientID %>"), '');
                        GetBindNotes();
                        NotesMode = "";
                    }
                    else {
                        alert(result);
                    }
                    $find("<%= ralpNotes.ClientID %>").hide("<%=tblAddNotes.ClientID %>");
                }

                function GetUpdateFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpNotes.ClientID %>").hide("<%=tblAddNotes.ClientID %>");
                }
            }
        }

        //Added Vijayalakshmi- To Preview the letter in Notes window-Begin
        function lnkLetter_OnClientClick(sender) {
            var index = sender.parentElement.parentElement.rowIndex - 1;
            $find("<%= rgNotes.ClientID %>").clearSelectedItems();
            $find("<%= rgNotes.ClientID %>").get_masterTableView().get_dataItems()[index].set_selected(true);
            if ($find("<%= rgNotes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                var not_id = $find("<%= rgNotes.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("not_id");
                wsBackStage.GetLetterList(not_id, GetLetterListSuccess, GetLetterListFailure);
            }
            return false;
        }
        function GetLetterListSuccess(LetterDataList) {
            if (LetterDataList.length > 0) {
                if (LetterDataList[0].ErrMsg == "SUCCESS") {
                    $find("<%= rgManageLetter.ClientID %>").get_masterTableView().set_dataSource(LetterDataList);
                    $find("<%= rgManageLetter.ClientID %>").get_masterTableView().dataBind();
                }
                else {
                    alert(LetterDataList[0].ErrMsg);
                }
            }
            else {
                $find("<%= rgManageLetter.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgManageLetter.ClientID %>").get_masterTableView().dataBind();
            }
            $find("<%= rwManageLetter.ClientID %>").show();
            rgManageLetter_GridCreated($find("<%= rgManageLetter.ClientID %>"), '');
            $find("<%= rwManageLetter.ClientID %>").set_height(document.getElementById("<%= tblManageLetter.ClientID %>").clientHeight + 60);
        }
        function GetLetterListFailure(LetterDataList) {
            alert(LetterDataList.get_message());
        }

        function rwManageLetter_OnClientShow(sender, args) {
            rgManageLetter_GridCreated($find("<%= rgManageLetter.ClientID %>"), '');
        }

        function rgManageLetter_GridCreated(sender, args) {

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (scrollArea != null) {
                if (150 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = (150 * 0.6) + "px";
                }
            }
        }

        function rgManageLetter_OnRowDataBound(sender, args) {
            var GridItems = sender.get_masterTableView().get_dataItems();

            if (GridItems.length >= 1) {
                GridItems[0].set_selected(true);
            }
        }


        function ibViewLetter_OnClientClick(sender) {
            var index = sender.parentElement.parentElement.rowIndex - 1;
            $find("<%= rgManageLetter.ClientID %>").get_masterTableView().selectItem(index);
            $find("<%= ralpNotes.ClientID %>").show("<%=tblManageLetter.ClientID %>");
            var paramList = "+P_BATCH_ID=" + "+P_OUT_COR_ID=" + $find("<%= rgManageLetter.ClientID %>").get_masterTableView().get_dataItems(0)[index].getDataKeyValue("outCorID");
            wsBackStage.GetReportFileName("let", "PDF", paramList, RunReportSuccess, RunReportFailure);
            return false;
        }

        function RunReportSuccess(retval) {
            if (retval.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                $find("<%= ralpNotes.ClientID %>").hide("<%=tblManageLetter.ClientID %>");
                $find("<%=rbFile.ClientID %>").click();
            }
            else {
                alert(retval.split("|")[0]);
                $find("<%= ralpNotes.ClientID %>").hide("<%=tblManageLetter.ClientID %>");
            }
        }

        function RunReportFailure(retval) {
            $find("<%= ralpNotes.ClientID %>").hide("<%=tblManageLetter.ClientID %>");
            alert(retval.get_message());
        }
        //Added Vijayalakshmi- To Preview the letter in Notes window-End     
          
    </script>
</telerik:RadScriptBlock>
<div id="divNotes" runat="server">
    <table>
        <tr>
            <td>
                <table id="tblNotesIc" runat="server" cellpadding="0" cellspacing="0" width="100%">
                    <tr>
                        <td>
                            <asp:HiddenField ID="hfContextId" runat="server" />
                            <asp:HiddenField ID="hfGrpID" runat="server" />
                            <asp:HiddenField ID="hfPlnClmInfoId" runat="server" />
                            <asp:HiddenField ID="hfPtyID" runat="server" />
                            <asp:HiddenField ID="hfProviderPtyId" runat="server" />
                            <asp:HiddenField ID="hfClmHdrID" runat="server" />
                            <asp:HiddenField ID="hfBnkAccID" runat="server" />
                            <asp:HiddenField ID="hfExecFlag" runat="server" />
                            <asp:HiddenField ID="hfCurrentUser" runat="server" />
                            <telerik:RadWindow ID="rwNotes" runat="server" Modal="true" VisibleStatusbar="false"
                                VisibleOnPageLoad="false" DestroyOnClose="true" Behaviors="Close, Move" OnClientBeforeClose="rwNotes_OnClientBeforeClose"
                                OnClientShow="rwNotes_OnClientShow" OnClientClose="rwNotes_OnClientClose" Width="900px"
                                EnableViewState="false" Title="Notes">
                                <Shortcuts>
                                    <telerik:WindowShortcut CommandName="Close" Shortcut="Esc" />
                                </Shortcuts>
                                <ContentTemplate>
                                    <table id="tblUpdateNotes" runat="server" width="100%" style="table-layout: fixed">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgNotes" runat="server" GroupPanelPosition="Top" AllowPaging="true"
                                                    PageSize="10" AllowFilteringByColumn="true" Width="100%" AllowSorting="true"
                                                    PagerStyle-AlwaysVisible="true">
                                                    <ValidationSettings ValidationGroup="vgNotes" />
                                                    <PagerStyle Mode="NextPrevAndNumeric" />
                                                    <GroupingSettings CaseSensitive="false" />
                                                    <ClientSettings>
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                        <ClientEvents OnGridCreated="rgNotes_OnGridCreated" OnCommand="rgNotes_OnCommand"
                                                            OnRowDataBound="rgNotes_OnRowDataBound" />
                                                        <Selecting AllowRowSelect="true" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" EditMode="EditForms"
                                                        CommandItemDisplay="Top" DataKeyNames="not_id" ClientDataKeyNames="not_id, not_type_code, effective_date, review_date, comments, not_action_type, description, termination_date,letter_cnt">
                                                        <CommandItemSettings AddNewRecordText="Add Notes" />
                                                        <RowIndicatorColumn FilterControlAltText="Filter RowIndicator column" Visible="False">
                                                        </RowIndicatorColumn>
                                                        <ExpandCollapseColumn FilterControlAltText="Filter ExpandColumn column" Visible="True"
                                                            Created="True">
                                                        </ExpandCollapseColumn>
                                                        <CommandItemTemplate>
                                                            <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 1%">
                                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Note" ImageUrl="~/Picture/AddRecord.gif"
                                                                            OnClientClick="return AddNewNotes_OnClientClick(this);" />
                                                                    </td>
                                                                    <td style="white-space: nowrap; width: 5%;">
                                                                        <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Note" ForeColor="White"
                                                                            OnClientClick="return AddNewNotes_OnClientClick(this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="80%">
                                                                        <asp:LinkButton ID="lnkNoteClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                            Visible="false">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 80%;">
                                                                        <asp:LinkButton ID="lnkNotesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                            OnClientClick="return lnkNotesClearFilter_OnClientClick(this);"> 
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="width: 80%; white-space: nowrap;">
                                                                        <asp:LinkButton ID="lnkNotesFltr" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                            OnClientClick="return lnkNotesFltr_OnClientClick(this);"> 
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridTemplateColumn FilterControlAltText="Filter context column" HeaderText="Context"
                                                                FilterControlWidth="50px" UniqueName="context" SortExpression="context" DataField="context"
                                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblContext" SkinID="NoBold" runat="server"></asp:Label>
                                                                    <asp:LinkButton ID="lnkContext" runat="server" Width="20px" ForeColor="Blue" OnClientClick="return lnkLetter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                    Width="100px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridBoundColumn FilterControlAltText="Filter not_type_code column" HeaderText="Type"
                                                                DataType="System.String" FilterControlWidth="50px" UniqueName="not_type_code"
                                                                SortExpression="not_type_code" DataField="not_type_code" CurrentFilterFunction="StartsWith"
                                                                AutoPostBackOnFilter="true">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                    Width="100px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn FilterControlAltText="Filter not_action_type column" HeaderText="Action"
                                                                FilterControlWidth="50px" UniqueName="not_action_type" SortExpression="not_action_type"
                                                                DataType="System.String" DataField="not_action_type" CurrentFilterFunction="StartsWith"
                                                                AutoPostBackOnFilter="true">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                    Width="100px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn FilterControlAltText="Filter effective_date column" HeaderText="Eff Date"
                                                                FilterControlWidth="60px" UniqueName="effective_date" SortExpression="effective_date"
                                                                DataField="effective_date" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                    Width="100px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter NotesEdit column"
                                                                UniqueName="NoteEditColumn" Visible="true">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridBoundColumn FilterControlAltText="Filter termination_date column" HeaderText="Term Date"
                                                                FilterControlWidth="60px" UniqueName="termination_date" SortExpression="termination_date"
                                                                DataField="termination_date" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                    Width="100px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridTemplateColumn DataField="comments" FilterControlAltText="Filter comments column"
                                                                HeaderText="Comments" SortExpression="comments" UniqueName="comments" CurrentFilterFunction="StartsWith"
                                                                AutoPostBackOnFilter="true" FilterControlWidth="250px">
                                                                <ItemTemplate>
                                                                    <asp:LinkButton ID="lnkCSComment" runat="server" Width="20px" OnClientClick="return lnkCSComment_OnClientClick(this);"
                                                                        ForeColor="Blue">
                                                                    </asp:LinkButton>
                                                                    <asp:Label ID="lblCSCmt" runat="server" SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                    Width="300px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Width="300px"
                                                                    Wrap="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridBoundColumn FilterControlAltText="Filter context_description column"
                                                                HeaderText="Context Info" UniqueName="context_description" SortExpression="context_description"
                                                                DataField="context_description" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                FilterControlWidth="200px">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                    Width="300px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="300px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn FilterControlAltText="Filter description column" HeaderText="Note Type Description"
                                                                UniqueName="Notedescription" SortExpression="description" DataField="description"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="200px">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                    Width="280px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="280px" Wrap="false" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn FilterControlAltText="Filter review_date column" HeaderText="Review"
                                                                UniqueName="review_date" SortExpression="review_date" DataField="review_date"
                                                                FilterControlWidth="70px" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                    Width="100px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn FilterControlAltText="Filter creation_date column" HeaderText="Creation"
                                                                UniqueName="creation_date" SortExpression="creation_date" DataField="creation_date"
                                                                FilterControlWidth="70px" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                    Width="100px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn FilterControlAltText="Filter created_by column" HeaderText="Created By"
                                                                UniqueName="created_by" SortExpression="created_by" DataField="created_by" CurrentFilterFunction="StartsWith"
                                                                AutoPostBackOnFilter="true">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                    Width="130px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn FilterControlAltText="Filter termed_by column" HeaderText="Termed by"
                                                                UniqueName="termed_by" SortExpression="termed_by" DataField="termed_by" CurrentFilterFunction="StartsWith"
                                                                AutoPostBackOnFilter="true">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                    Width="130px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                            </telerik:GridBoundColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                        <tr align="center">
                                            <td>
                                                <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red"></asp:Label>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <telerik:RadWindow ID="rwCSComment" runat="server" Title="Comments" Width="900px"
                                                    OnClientBeforeShow="rwCSComment_OnClientBeforeShow" OnClientClose="rwCSComment_OnClientClose"
                                                    Modal="true" VisibleStatusbar="false" Behaviors="Close,Move,Maximize,Resize">
                                                    <ContentTemplate>
                                                        <div id="divCSComment">
                                                        </div>
                                                    </ContentTemplate>
                                                </telerik:RadWindow>
                                            </td>
                                        </tr>
                                        <tr align="right">
                                            <td>
                                                <telerik:RadButton ID="rbConfirm" runat="server" Text="Confirmations" AutoPostBack="false"
                                                    OnClientClicked="rbConfirm_OnClientClicked">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                    <table id="tblAddNotes" runat="server" cellpadding="3" cellspacing="0" style="table-layout: fixed">
                                        <tr style="padding-top: 5px">
                                            <td valign="top">
                                                <asp:Label ID="lblEffDate" runat="server" Text="Effective Date"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpEffDate" BorderColor="Black" runat="server" Culture="en-US"
                                                    MaxDate="01-01-3000" MinDate="01-01-1800" Width="100px">
                                                    <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="81">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                            <td valign="top" style="white-space: nowrap">
                                                <asp:Label ID="lblReviewDate" runat="server" Text="Review Date"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpReviewDate" BorderColor="Black" runat="server" Culture="en-US"
                                                    MaxDate="01-01-3000" MinDate="01-01-1800" TabIndex="2" Width="100px">
                                                    <DateInput ID="diReviewDate" runat="server" Style="text-align: center" DateFormat="MM-dd-yyyy"
                                                        DisplayDateFormat="MM-dd-yyyy" TabIndex="82" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblReviewDateMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvReviewDate" Display="Dynamic" runat="server" ControlToValidate="rdpReviewDate"
                                                    ErrorMessage="Please select Review Date" ForeColor="Red" ValidationGroup="vgNotes"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                        <tr style="padding-top: 5px">
                                            <td valign="top">
                                                <asp:Label ID="lblnotType" runat="server" Text="Type"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblNoteTypeCode" runat="server" SkinID="NoBold"></asp:Label>
                                                <telerik:RadComboBox ID="rcbNotType" runat="server" DropDownWidth="760px" EmptyMessage="Select"
                                                    TabIndex="83" OnClientKeyPressing="OnClientKeyPressing" DataTextField="not_type_code"
                                                    AutoPostBack="false" EnableLoadOnDemand="true" Filter="StartsWith" MarkFirstMatch="true"
                                                    OnClientItemsRequested="rcbNotType_OnClientItemsRequested" OnClientItemsRequesting="rcbNotType_OnClientItemsRequesting"
                                                    DataValueField="not_type_id" Width="94px" OnClientSelectedIndexChanged="rcbNotType_OnClientSelectedIndexChanged"
                                                    OnClientTextChange="rcbNotType_OnClientTextChange">
                                                    <HeaderTemplate>
                                                        <table width="51%" style="table-layout: fixed; white-space: nowrap">
                                                            <tr>
                                                                <td style="width: 18%; white-space: nowrap" align="left">
                                                                    <asp:Label ID="lblhdrCode" runat="server" Width="100%" Text="Code"></asp:Label>
                                                                </td>
                                                                <td style="width: 18%; white-space: nowrap" align="left">
                                                                    <asp:Label ID="lblHdrAction" runat="server" Width="100%" Text="Action"></asp:Label>
                                                                </td>
                                                                <td style="width: 15%; white-space: nowrap" align="left">
                                                                    <asp:Label ID="lblHdrDescription" runat="server" Width="100%" Text="Description"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                            <table width="51%" style="table-layout: fixed; white-space: nowrap">
                                                                    <tr>
                                                                        <td style="width: 18%" align="left">
                                                                            #= Text #
                                                                        </td>
                                                                        <td style="width: 18%" align="left">
                                                                            #= Attributes.not_action_type #
                                                                        </td>
                                                                        <td style="width: 15%" align="left">
                                                                            #= Attributes.description #
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Method="GetNotTypes" Path="~/wsBackStage.asmx">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblRfvType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvActionTypes" Display="Dynamic" runat="server"
                                                    ControlToValidate="rcbNotType" ErrorMessage="Please select Type" ForeColor="Red"
                                                    ValidationGroup="vgNotes"></asp:RequiredFieldValidator>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="LblAction" runat="server" Text="Action"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblActions" runat="server" Width="94px" SkinID="NoBold">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblDescriptions" runat="server" SkinID="NoBold" Width="309px">
                                                </asp:Label>
                                            </td>
                                        </tr>
                                        <tr style="padding-top: 5px">
                                            <td colspan="6">
                                                <asp:Label ID="lblComments" runat="server" Text="Comments"></asp:Label>
                                            </td>
                                        </tr>
                                        <tr style="padding-top: 5px">
                                            <td colspan="6">
                                                <telerik:RadTextBox ID="rtbNotesComment" runat="server" TextMode="MultiLine" MaxLength="4000"
                                                    ClientEvents-OnBlur="rtbComment_OnBlur" TabIndex="84" ValidationGroup="vgNotes"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" Height="80px" Width="850px">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblCmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvcmt" Display="Dynamic" runat="server" ControlToValidate="rtbNotesComment"
                                                    ErrorMessage="Please enter Comments" ForeColor="Red" ValidationGroup="vgNotes"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                        <tr style="padding-top: 5px">
                                            <td style="white-space: nowrap">
                                                <asp:Label ID="lblTermDate" runat="server" Text="Termination Date"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadDatePicker ID="rdpTermDate" BorderColor="Black" runat="server" Culture="en-US"
                                                    AutoPostBack="false" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" MaxDate="01-01-3000"
                                                    MinDate="01-01-1800" Width="100px">
                                                    <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                        TabIndex="85">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td colspan="6" align="center">
                                                <telerik:RadButton ID="rbNotesSave" runat="server" AutoPostBack="false" Text="Save"
                                                    ValidationGroup="vgNotes" Width="80px" TabIndex="86" OnClientClicked="rbNotesSave_OnClientClicked">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbNotesCancel" runat="server" TabIndex="87" AutoPostBack="false"
                                                    Width="80px" Text="Cancel" CommandName="Cancel" OnClientClicked="rbNotesCancel_OnClientClicked">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                </ContentTemplate>
                            </telerik:RadWindow>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
</div>
<table>
    <tr>
        <td>
            <asp:Button ID="btnViewNotes" runat="server" Style="display: none" />
        </td>
    </tr>
</table>
<table>
    <tr>
        <td>
            <telerik:RadWindow ID="rwNoteConfirm" runat="server" Title="Notes Confirmations"
                Width="425px" DestroyOnClose="true" Modal="true" Behaviors="Move, Close" Height="175px"
                VisibleStatusbar="false">
                <ContentTemplate>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgNoteConfirmation" runat="server" Width="400px" AutoGenerateColumns="false">
                                    <ClientSettings>
                                        <ClientEvents OnCommand="function(){}" OnGridCreated="rgNoteConfirmation_OnGridCreated" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" DataKeyNames="not_conf_id,not_id"
                                        ClientDataKeyNames="not_id,not_conf_id" AutoGenerateColumns="false" NoMasterRecordsText="no records to display">
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="Created_by" FilterControlAltText="Filter Created_by column"
                                                HeaderText="Confirmed by" ReadOnly="True" SortExpression="Created_by" UniqueName="Created_by">
                                                <HeaderStyle Width="140px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="140px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Creation_date" FilterControlAltText="Filter Creation_date column"
                                                HeaderText="Date" ReadOnly="True" SortExpression="Creation_date" UniqueName="Creation_date">
                                                <HeaderStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
        <td>
            <telerik:RadWindow ID="rwManageLetter" runat="server" EnableShadow="true" Behaviors="Move,Close,Resize"
                Width="650px" Height="300px" Top="20" Title="Outbound Letters" Modal="true" Opacity="100"
                VisibleStatusbar="false" KeepInScreenBounds="true" OnClientShow="rwManageLetter_OnClientShow">
                <ContentTemplate>
                    <table id="tblManageLetter" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgManageLetter" runat="server" Width="100%" GroupPanelPosition="Top">
                                    <ClientSettings ClientEvents-OnCommand="function(){}" ClientEvents-OnGridCreated="rgManageLetter_GridCreated"
                                        ClientEvents-OnRowDataBound="rgManageLetter_OnRowDataBound">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="True" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" ClientDataKeyNames="outCorID">
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="methodType" HeaderText="Method Type" UniqueName="methodType"
                                                HeaderStyle-Width="100px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Left">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="letterType" HeaderText="Letter Type" UniqueName="letterType"
                                                HeaderStyle-Width="100px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Left">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="schDate" HeaderText="Schedule Date" UniqueName="schDate"
                                                DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-Width="100px" HeaderStyle-HorizontalAlign="Center"
                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Center">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="status" HeaderText="Status" UniqueName="status"
                                                HeaderStyle-Width="100px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Left">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="ibViewLetter" runat="server" ToolTip="View" ImageUrl="~/Picture/ViewIcon.png"
                                                        Width="18px" Height="18px" OnClientClick="return ibViewLetter_OnClientClick(this);" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="30px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfParam" runat="server" Value="" />
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
</table>
