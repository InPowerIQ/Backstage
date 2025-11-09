<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucNotes.ascx.vb" Inherits="Tools_ucNotes" %>
<telerik:RadScriptBlock ID="rsbNotes" runat="server">
    <script language="javascript" type="text/javascript">


        var browserWinNotesHeight;
        var browserWinNotesWidth;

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
            ResizeNoteWindow();
            rgNotes_OnGridCreated($find("<%= rgNotes.ClientID %>"), '');
            document.getElementById("<%=divNotes.ClientID %>").style.Width = browserWinNotesWidth - 500 + "px";
            document.getElementById("<%=divNotes.ClientID %>").style.Height = browserWinNotesHeight - 100 + "px";
        }

        function lnkCSComment_OnClientClick(sender) {
            var Browser = navigator.userAgent;

            if (Browser.indexOf("Firefox") != -1) {
                var comments = document.getElementById(sender.id).innerHTML;
                $find("<%= rtbCSComment.ClientID %>").set_value(sender.getAttribute('Comment'));
                $find("<%= rwCSComment.ClientID %>").show();
            } else {
                var comment = document.getElementById(sender.id).innerText;
                $find("<%= rtbCSComment.ClientID %>").set_value(sender.getAttribute('Comment'));
                $find("<%= rwCSComment.ClientID %>").show();

            }
            var ItemIndex = sender.parentElement.parentElement.rowIndex - 1;
            $find("<%= rgNotes.ClientID %>").get_masterTableView().clearSelectedItems();
            $find("<%= rgNotes.ClientID %>").get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
            return false;
        }


        function rcbNotType_OnClientSelectedIndexChanged(sender, eventArgs) {
            var lblAction = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
            document.getElementById(sender.get_id().replace("rcbNotType", "lblActions")).innerHTML = lblAction;

            var lblDesc = eventArgs.get_item().get_element().getElementsByTagName("span")[2].innerHTML;
            document.getElementById(sender.get_id().replace("rcbNotType", "lblDescriptions")).innerHTML = lblDesc;

        }

        function rtbConfirm_OnClientClicked(sender, args) {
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
            if (args.get_commandName() == "Filter") {
                document.getElementById("<%= hfShowNotFilter.ClientID %>").value = "YES";
            }

            else if (args.get_commandName() == "Sort") {
                if ($telerik.findElement($find("<%= rwNotes.ClientID %>" + "_C_rgNotes").get_element(), "lnkNotesFilter") != null) {
                    document.getElementById("<%= hfShowNotFilter.ClientID %>").value = "";
                }
                else if ($telerik.findElement($find("<%= rwNotes.ClientID %>" + "_C_rgNotes").get_element(), "lnkHideFltr") != null) {
                    document.getElementById("<%= hfShowNotFilter.ClientID %>").value = "YES";
                }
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

        function rwCSComment_OnClientClose(sender, args) {
            $find("<%= rtbCSComment.ClientID %>").set_value("");
        }

        function rwNotes_OnClientBeforeClose(sender, args) {
            if (($find("<%= rgNotes.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgNotes.ClientID %>").get_masterTableView().get_editItems().length > 0)) {
                alert("Please save or cancel the changes");
                args.set_cancel(true);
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
                            <asp:HiddenField ID="hfShowNotFilter" runat="server" />
                            <telerik:RadWindow ID="rwNotes" runat="server" Modal="true" VisibleStatusbar="false"
                                VisibleOnPageLoad="false" DestroyOnClose="true" Behaviors="Close, Move" OnClientBeforeClose="rwNotes_OnClientBeforeClose"
                                OnClientShow="rwNotes_OnClientShow" OnClientClose="rwNotes_OnClientClose" Width="900px"
                                EnableViewState="false" Title="Notes">
                                <Shortcuts>
                                    <telerik:WindowShortcut CommandName="Close" Shortcut="Esc" />
                                </Shortcuts>
                                <ContentTemplate>
                                    <asp:UpdatePanel ID="upNotes" runat="server" UpdateMode="Conditional">
                                        <ContentTemplate>
                                            <table id="tblUpdateNotes" runat="server" width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgNotes" runat="server" GroupPanelPosition="Top" AllowPaging="true"
                                                            PageSize="10" AllowMultiRowSelection="false" AllowFilteringByColumn="true" Width="100%"
                                                            AllowSorting="true">
                                                            <ValidationSettings ValidationGroup="vgNotes" />
                                                            <GroupingSettings CaseSensitive="false" />
                                                            <ClientSettings>
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                                <ClientEvents OnGridCreated="rgNotes_OnGridCreated" OnCommand="rgNotes_OnCommand" />
                                                                <Selecting AllowRowSelect="true" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" EditMode="EditForms"
                                                                CurrentResetPageIndexAction="SetPageIndexToFirst" CommandItemDisplay="Top" DataKeyNames="not_id"
                                                                ClientDataKeyNames="not_id,LetterCnt" InsertItemPageIndexAction="ShowItemOnCurrentPage">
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
                                                                                    CommandName="InitInsert" />
                                                                            </td>
                                                                            <td style="white-space: nowrap; width: 5%;">
                                                                                <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Note" ForeColor="White"
                                                                                    CommandName="InitInsert"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="80%">
                                                                                <asp:LinkButton ID="lnkNoteClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    Visible="false">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 80%;">
                                                                                <asp:LinkButton ID="lnkNotesFilter" runat="server" Text="Show Filter" OnClick="lnkNoteFilter_Click"
                                                                                    CommandName="ShowFilter" Visible="true"> 
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="width: 80%; white-space: nowrap;">
                                                                                <asp:LinkButton ID="lnkHideFltr" runat="server" Text="Hide Filter" OnClick="lnkHideFltr_Click"
                                                                                    CommandName="RemoveFilter" Visible="false"> 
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
                                                                            <asp:Label ID="lblContext" SkinID="NoBold" runat="server" Text='<%# Eval("context") %>'
                                                                                Visible='<%# IF(Eval("LetterCnt") Is DBNull.Value, "False", IF(Eval("LetterCnt") = "SHOW", "False","True")) %>'></asp:Label>
                                                                            <asp:LinkButton ID="lnkContext" runat="server" Width="20px" ForeColor="Blue" Text='<%# Eval("context") %>'
                                                                                OnClientClick="return lnkLetter_OnClientClick(this);" Visible='<%# IF(Eval("LetterCnt") Is DBNull.Value, "False", IF(Eval("LetterCnt") = "SHOW", "True", "False")) %>'>
                                                                            </asp:LinkButton>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn FilterControlAltText="Filter typ_code column" HeaderText="Type"
                                                                        DataType="System.String" FilterControlWidth="50px" UniqueName="typ_code" SortExpression="typ_code"
                                                                        DataField="typ_code" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbFilterType" runat="server" AppendDataBoundItems="true"
                                                                                EmptyMessage="" Width="90px" HighlightTemplatedItems="true" AutoPostBack="true"
                                                                                Filter="StartsWith" DataSourceID="sdsType" MarkFirstMatch="true" DropDownWidth="150px"
                                                                                OnClientKeyPressing="OnClientKeyPressing" DataTextField="not_type_code" DataValueField="not_type_code"
                                                                                OnSelectedIndexChanged="rcbFilterType_OnSelectedIndexChanged" SelectedValue='<%# CType(Container, GridItem).OwnerTableView.GetColumn("typ_code").CurrentFilterValue %>'>
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem runat="server" Text="All" BackColor="LightGreen" Value="" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn FilterControlAltText="Filter action_type column" HeaderText="Action"
                                                                        FilterControlWidth="50px" UniqueName="action_type" SortExpression="action_type"
                                                                        DataType="System.String" DataField="action_type" CurrentFilterFunction="StartsWith"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn FilterControlAltText="Filter eff_date column" HeaderText="Eff Date"
                                                                        FilterControlWidth="60px" UniqueName="eff_date" SortExpression="eff_date" DataField="eff_date"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter NotesEdit column"
                                                                        UniqueName="NoteEditColumn" Visible="false">
                                                                        <HeaderStyle Width="50px" Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                    </telerik:GridEditCommandColumn>
                                                                    <telerik:GridBoundColumn FilterControlAltText="Filter term_date column" HeaderText="Term Date"
                                                                        FilterControlWidth="60px" UniqueName="term_date" SortExpression="term_date" DataField="term_date"
                                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridTemplateColumn DataField="comments" FilterControlAltText="Filter comments column"
                                                                        HeaderText="Comments" SortExpression="comments" UniqueName="comments" CurrentFilterFunction="StartsWith"
                                                                        AutoPostBackOnFilter="true" FilterControlWidth="170px">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadTextBox ID="rtbcomments" runat="server" MaxLength="4000" Width="85%"
                                                                                Text='<%# Bind("COMMENTS") %>' TextMode="MultiLine">
                                                                            </telerik:RadTextBox>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblCSCmt" runat="server" SkinID="NoBold" Text='<%# Eval("COMMENTS") %>'></asp:Label>
                                                                            <asp:LinkButton ID="lnkCSComment" runat="server" Text='<%# Eval("COMMENTS") %>' Width="20px"
                                                                                OnClientClick="return lnkCSComment_OnClientClick(this);" ForeColor="Blue">
                                                                            </asp:LinkButton>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                            Width="220px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="False" Width="220px"
                                                                            Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn FilterControlAltText="Filter context_desc column" HeaderText="Context Info"
                                                                        UniqueName="context_desc" SortExpression="context_desc" DataField="context_desc"
                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="170px">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                            Width="260px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="260px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn FilterControlAltText="Filter Description column" HeaderText="Note Type Description"
                                                                        UniqueName="Description" SortExpression="Description" DataField="Description"
                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="200px">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                            Width="280px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="280px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn FilterControlAltText="Filter Review_date column" HeaderText="Review"
                                                                        UniqueName="Review_date" SortExpression="Review_date" DataField="Review_date"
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
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn FilterControlAltText="Filter created_by column" HeaderText="Created By"
                                                                        UniqueName="created_by" SortExpression="created_by" DataField="created_by" CurrentFilterFunction="StartsWith"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                            Width="130px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn FilterControlAltText="Filter Termed_by column" HeaderText="Termed by"
                                                                        UniqueName="Termed_by" SortExpression="Termed_by" DataField="Termed_by" CurrentFilterFunction="StartsWith"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                            Width="130px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                                <EditFormSettings EditFormType="Template">
                                                                    <FormTableItemStyle Wrap="false" />
                                                                    <FormMainTableStyle GridLines="None" CellSpacing="0" Width="100%" />
                                                                    <FormTableStyle CellSpacing="0" Width="100%" />
                                                                    <FormTableAlternatingItemStyle Wrap="False"></FormTableAlternatingItemStyle>
                                                                    <FormStyle Width="100%"></FormStyle>
                                                                    <EditColumn UpdateText="Update record" UniqueName="SaveCancel" CancelText="Cancel edit"
                                                                        ButtonType="ImageButton">
                                                                    </EditColumn>
                                                                    <FormTableButtonRowStyle HorizontalAlign="Center"></FormTableButtonRowStyle>
                                                                    <FormTemplate>
                                                                        <table id="tblcolor" cellpadding="3" cellspacing="0" style="table-layout: fixed">
                                                                            <tr style="padding-top: 5px">
                                                                                <td>
                                                                                    <asp:Label ID="lblEffDate" runat="server" Text="Effective Date"></asp:Label>
                                                                                </td>
                                                                                <td>
                                                                                    <telerik:RadDatePicker ID="rdpEffDate" BorderColor="Black" runat="server" Culture="en-US"
                                                                                        MaxDate="01-01-3000" MinDate="01-01-1800" Width="100px" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'>
                                                                                        <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="81">
                                                                                        </DateInput>
                                                                                    </telerik:RadDatePicker>
                                                                                    <telerik:RadDatePicker ID="rdpEffecDate" BorderColor="Black" runat="server" Culture="en-US"
                                                                                        DbSelectedDate='<%# Bind("eff_date") %>' Enabled="false" MaxDate="01-01-3000"
                                                                                        MinDate="01-01-1800" Width="100px" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "False", "True")%>'>
                                                                                        <DateInput ID="diEffectiveDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" TabIndex="81">
                                                                                        </DateInput>
                                                                                    </telerik:RadDatePicker>
                                                                                </td>
                                                                                <td>
                                                                                    <asp:Label ID="lblReviewDate" runat="server" Text="Review Date"></asp:Label>
                                                                                </td>
                                                                                <td>
                                                                                    <telerik:RadDatePicker ID="rdpReviewDate" BorderColor="Black" runat="server" Culture="en-US"
                                                                                        MaxDate="01-01-3000" MinDate="01-01-1800" TabIndex="2" Width="100px" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'>
                                                                                        <DateInput ID="diReviewDate" runat="server" Style="text-align: center" DateFormat="MM-dd-yyyy"
                                                                                            DisplayDateFormat="MM-dd-yyyy" TabIndex="82" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                        </DateInput>
                                                                                    </telerik:RadDatePicker>
                                                                                    <telerik:RadDatePicker ID="edpRevDate" BorderColor="Black" runat="server" Culture="en-US"
                                                                                        DbSelectedDate='<%# Bind("Review_date") %>' Enabled="false" MaxDate="01-01-3000"
                                                                                        MinDate="01-01-1800" Width="100px" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "False", "True")%>'>
                                                                                        <DateInput ID="diRevDate" runat="server" Style="text-align: center" DateFormat="MM-dd-yyyy"
                                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" DisplayDateFormat="MM-dd-yyyy" TabIndex="82">
                                                                                        </DateInput>
                                                                                    </telerik:RadDatePicker>
                                                                                </td>
                                                                            </tr>
                                                                            <tr style="padding-top: 5px">
                                                                                <td valign="top">
                                                                                    <asp:Label ID="lblnotType" runat="server" Text="Type"></asp:Label>
                                                                                </td>
                                                                                <td>
                                                                                    <telerik:RadComboBox ID="rcbNotType" runat="server" DropDownWidth="760px" EmptyMessage="Select"
                                                                                        Filter="StartsWith" TabIndex="83" ValidationGroup="vgNotes" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'
                                                                                        OnClientKeyPressing="OnClientKeyPressing" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                                                                        DataTextField="not_type_code" DataValueField="not_type_id" Width="94px" DataSourceID="sdsNotTypes"
                                                                                        OnClientSelectedIndexChanged="rcbNotType_OnClientSelectedIndexChanged" EnableLoadOnDemand="true">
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
                                                                                        <ItemTemplate>
                                                                                            <table width="51%" style="table-layout: fixed; white-space: nowrap">
                                                                                                <tr>
                                                                                                    <td style="width: 18%" align="left">
                                                                                                        <asp:Label ID="lblType" runat="server" SkinID="NoBold" Width="100%" Text='<%# Eval("not_type_code") %>'></asp:Label>
                                                                                                    </td>
                                                                                                    <td style="width: 18%" align="left">
                                                                                                        <asp:Label ID="lblAction" runat="server" SkinID="NoBold" Width="100%" Text='<%# Eval("not_action_type") %>'></asp:Label>
                                                                                                    </td>
                                                                                                    <td style="width: 15%" align="left">
                                                                                                        <asp:Label ID="lblDesc" runat="server" Width="100%" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                                                                    </td>
                                                                                                </tr>
                                                                                            </table>
                                                                                        </ItemTemplate>
                                                                                    </telerik:RadComboBox>
                                                                                    <telerik:RadTextBox ID="rcbNote" ReadOnly="true" Width="94px" runat="server" Text='<%# Bind("typ_code") %>'
                                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                        Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "False", "True")%>'>
                                                                                    </telerik:RadTextBox>
                                                                                    <asp:Label ID="lblRfvType" runat="server" ForeColor="Red" Text="*" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'></asp:Label>
                                                                                    <asp:Label ID="lblrfvTypes" runat="server" ForeColor="Transparent" Text="*" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "False", "True")%>'></asp:Label>
                                                                                    <br />
                                                                                    <asp:RequiredFieldValidator ID="rfvActionTypes" Display="Dynamic" runat="server"
                                                                                        Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'
                                                                                        ControlToValidate="rcbNotType" ErrorMessage="Please select Type" ForeColor="Red"
                                                                                        ValidationGroup="vgNotes"></asp:RequiredFieldValidator>
                                                                                </td>
                                                                                <td valign="top">
                                                                                    <asp:Label ID="LblAction" runat="server" Text="Action"></asp:Label>
                                                                                </td>
                                                                                <td valign="top">
                                                                                    <asp:Label ID="lblActions" runat="server" Width="94px" SkinID="NoBold" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'>
                                                                                    </asp:Label>
                                                                                    <telerik:RadTextBox ID="rtbAct" runat="server" Width="94px" ReadOnly="true" Text='<%# Bind("action_type") %>'
                                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                        Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "False", "True")%>'>
                                                                                    </telerik:RadTextBox>
                                                                                </td>
                                                                                <td valign="top">
                                                                                    <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                                <td valign="top">
                                                                                    <asp:Label ID="lblDescriptions" runat="server" SkinID="NoBold" Width="309px" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'>
                                                                                    </asp:Label>
                                                                                    <telerik:RadTextBox ID="rtbDesc" runat="server" Width="309px" ReadOnly="true" Text='<%# Bind("Description") %>'
                                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                        Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "False", "True")%>'>
                                                                                    </telerik:RadTextBox>
                                                                                </td>
                                                                            </tr>
                                                                            <tr style="padding-top: 5px">
                                                                                <td colspan="6">
                                                                                    <asp:Label ID="lblComments" runat="server" Text="Comments"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                            <tr style="padding-top: 5px">
                                                                                <td colspan="6">
                                                                                    <telerik:RadTextBox ID="rtbComment" runat="server" TextMode="MultiLine" MaxLength="4000"
                                                                                        ClientEvents-OnBlur="rtbComment_OnBlur" TabIndex="86" ValidationGroup="vgNotes"
                                                                                        Height="80px" Width="850px" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'>
                                                                                    </telerik:RadTextBox>
                                                                                    <telerik:RadTextBox ID="rtbComments" runat="server" TextMode="MultiLine" MaxLength="4000"
                                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                        Text='<%# Bind("comments") %>' ReadOnly="true" Height="80px" Width="850px" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "False", "True")%>'>
                                                                                    </telerik:RadTextBox>
                                                                                    <asp:Label ID="lblCmt" runat="server" Text="*" ForeColor="Red" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'></asp:Label>
                                                                                    <asp:Label ID="lblCmnts" runat="server" Text="*" ForeColor="Red" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "False", "False")%>'></asp:Label>
                                                                                    <br />
                                                                                    <asp:RequiredFieldValidator ID="rfvcmt" Display="Dynamic" runat="server" ControlToValidate="rtbComment"
                                                                                        Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'
                                                                                        ErrorMessage="Please enter Comments" ForeColor="Red" ValidationGroup="vgNotes"></asp:RequiredFieldValidator>
                                                                                </td>
                                                                            </tr>
                                                                            <tr style="padding-top: 5px">
                                                                                <td>
                                                                                    <asp:Label ID="lblTermDate" runat="server" Text="Termination Date"></asp:Label>
                                                                                </td>
                                                                                <td>
                                                                                    <telerik:RadDatePicker ID="rdpTermDate" BorderColor="Black" runat="server" Culture="en-US"
                                                                                        AutoPostBack="false" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" MaxDate="01-01-3000"
                                                                                        MinDate="01-01-1800" Width="100px">
                                                                                        <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                            TabIndex="87">
                                                                                        </DateInput>
                                                                                    </telerik:RadDatePicker>
                                                                                    <asp:CompareValidator ID="cvTermDate" runat="server" ControlToCompare="rdpEffDate"
                                                                                        Type="Date" ControlToValidate="rdpTermDate" ForeColor="Red" ValidationGroup="vgNotes"
                                                                                        Display="Dynamic" ErrorMessage="Term date should be greater than eff date"></asp:CompareValidator>
                                                                                </td>
                                                                            </tr>
                                                                            <tr>
                                                                                <td colspan="6" align="center">
                                                                                    <asp:ImageButton ID="PerformInsert" runat="server" CausesValidation="true" ValidationGroup="vgNotes"
                                                                                        ImageUrl="~/Picture/update.GIF" CommandName='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "PerformInsert", "Update")%>'
                                                                                        ToolTip='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "Save", "Update")%>'>
                                                                                    </asp:ImageButton>
                                                                                    <asp:ImageButton ID="imgCancel" ImageUrl="~/Picture/cancel.GIF" CommandName='Cancel'
                                                                                        ToolTip="Cancel" runat="server" />
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </FormTemplate>
                                                                </EditFormSettings>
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
                                                        <telerik:RadWindow ID="rwCSComment" runat="server" Title="Comments" Width="600px"
                                                            OnClientClose="rwCSComment_OnClientClose" Modal="true" Height="200px" VisibleStatusbar="false"
                                                            Behaviors="Close,Move">
                                                            <ContentTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td>
                                                                            <telerik:RadTextBox ID="rtbCSComment" runat="server" TextMode="MultiLine" Width="575px"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" Height="150px" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ContentTemplate>
                                                        </telerik:RadWindow>
                                                    </td>
                                                </tr>
                                                <tr align="right">
                                                    <td>
                                                        <telerik:RadButton ID="rtbConfirm" runat="server" Text="Confirmations" AutoPostBack="false"
                                                            OnClientClicked="rtbConfirm_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ContentTemplate>
                                    </asp:UpdatePanel>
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
        <td>
            <asp:SqlDataSource ID="sdsNotes" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                       not_id
                                     , clm_hdr_id
                                     , context                                                                  context
                                     , not_type_code                                                            typ_code
                                     , not_action_type                                                          action_type
                                     , TO_CHAR(effective_date, 'MM-DD-RRRR')                                    eff_date
                                     , TO_CHAR(Termination_date, 'MM-DD-RRRR')                                  term_date
                                     , comments                                                                 comments
                                     , context_description                                                      context_desc
                                     , description                                                              Description
                                     , TO_CHAR(review_date, 'MM-DD-RRRR')                                       Review_date
                                     , TO_CHAR(creation_date, 'MM-DD-RRRR')                                     creation_date
                                     , created_by                                                               created_by
                                     , NVL2(termination_date, termed_by, '')                                    Termed_by
                                     , DECODE((SELECT COUNT(*) FROM outbound_correspondences oc WHERE oc.not_id = v.not_id), 0, 'DONT_SHOW', 'SHOW')    LetterCnt
                               FROM 
                                      vw_backstage_notes     v
 "></asp:SqlDataSource>
            <asp:SqlDataSource ID="sdsNotTypes" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                      not_type_id
                                    , not_type_code
                                    , description
                                    , not_action_type
                                FROM 
                                      notes_types  nt
                                ORDER BY
                                        description"></asp:SqlDataSource>
            <asp:SqlDataSource ID="sdsType" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                           DISTINCT
                                                   nt.not_type_id
                                                 , nt.not_type_code 
                                         FROM
                                              notes v
                                              JOIN notes_types nt ON (nt.not_type_id=v.not_type_id) ">
            </asp:SqlDataSource>
        </td>
    </tr>
</table>
<table>
    <tr>
        <td>
            <telerik:RadWindow ID="rwNoteConfirm" runat="server" Title="Notes Confirmation" Width="425px"
                DestroyOnClose="true" Modal="true" Behaviors="Move, Close" Height="175px" VisibleStatusbar="false">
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
                    <asp:UpdatePanel ID="upLetter" runat="server" UpdateMode="Conditional">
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
                        </ContentTemplate>
                    </asp:UpdatePanel>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfParam" runat="server" Value="" />
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
        <td>
        </td>
    </tr>
</table>
<telerik:RadAjaxLoadingPanel ID="ralpNotes" runat="server">
</telerik:RadAjaxLoadingPanel>
