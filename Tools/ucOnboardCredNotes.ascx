<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucOnboardCredNotes.ascx.vb"
    Inherits="Tools_ucOnboardCredNotes" %>
<table>
    <tr>
        <td>
            <telerik:RadWindow ID="rwucNotes" runat="server" Modal="true" CenterIfModal="true"
                VisibleStatusbar="false" DestroyOnClose="true" Width="1200px"
                EnableShadow="true" Opacity="100" Behaviors="Move,Close" KeepInScreenBounds="true" >
                <ContentTemplate>
                    <table id="tblrgNotes" runat="server">
                        <tr>
                            <td>
                                <table id="tblNotesEntity" runat="server">
                                    <tr>
                                        <td>
                                            <fieldset runat="server" class="fieldsetborder">
                                                <table>
                                                    <tr>
                                                        <td style="width: 50px">
                                                            <asp:Label ID="lblucCredSchool" Text="School:" runat="server"></asp:Label>
                                                        </td>
                                                        <td style="width: 1055px">
                                                            <telerik:RadTextBox ID="rtbucCredSchool" runat="server" ReadOnly="true" Width="1050px">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                    </tr>
                                                    <tr id="trucCredFacility" runat="server">
                                                        <td style="width: 50px">
                                                            <asp:Label ID="lblucFacility" Text="Facility:" runat="server"></asp:Label>
                                                        </td>
                                                        <td style="width: 1055px">
                                                            <telerik:RadTextBox ID="rtbucFacility" runat="server" ReadOnly="true" Width="1050px">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                    </tr>
                                                    <tr id="trucCredProvider" runat="server">
                                                        <td style="width: 50px">
                                                            <asp:Label ID="lblucCredProvider" Text="Provider:" runat="server"></asp:Label>
                                                        </td>
                                                        <td style="width: 1055px">
                                                            <telerik:RadTextBox ID="rtbCredProvider" ReadOnly="true" runat="server" Width="1050px">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                    </tr>
                                                    <tr id="trucCredTrainer" runat="server">
                                                        <td style="width: 50px">
                                                            <asp:Label ID="lblTrainer" Text="Trainer:" runat="server"></asp:Label>
                                                        </td>
                                                        <td style="width: 1055px">
                                                            <telerik:RadTextBox ID="rtbTrainer" ReadOnly="true" runat="server" Width="1050px">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                    </tr>
                                                    <tr id="trucCredNetwork" runat="server">
                                                        <td style="width: 50px">
                                                            <asp:Label ID="lblucCredNetwork" Text="Network:" runat="server"></asp:Label>
                                                        </td>
                                                        <td style="width: 1055px">
                                                            <telerik:RadTextBox ID="rtbNetwork" ReadOnly="true" runat="server" Width="1050px">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </fieldset>
                                        </td>
                                    </tr>
                                </table>
                                <table id="tblNotes" runat="server">
                                    <tr>
                                        <td>
                                            <fieldset class="fieldsetborder">
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 55px">
                                                            <asp:Label ID="lblNotesBox" runat="server" Text="Notes: "></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:Label ID="lblNotesDate" Style="vertical-align: top" runat="server" Text="Date: "></asp:Label>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td valign="top" style="height: 55px; width: 925px">
                                                            <telerik:RadTextBox ID="rtbNotes" runat="server" Height="54px" Width="900px" TabIndex="1"
                                                                TextMode="MultiLine">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblCredNotes" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </br>
                                                            <asp:RequiredFieldValidator ID="rfvCredNotes" runat="server" Display="Dynamic" ValidationGroup="vgCredNotes"
                                                                ControlToValidate="rtbNotes" ErrorMessage="Please enter Notes" ForeColor="Red">
                                                            </asp:RequiredFieldValidator>
                                                        </td>
                                                        <td valign="top" style="width: 183px">
                                                            <telerik:RadDatePicker ID="rdpNotesDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput ID="diNotesDateDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    TabIndex="1">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                            <asp:Label ID="lblDateMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </br>
                                                            <asp:RequiredFieldValidator ID="rfvCredDate" runat="server" Display="Dynamic" ValidationGroup="vgCredNotes"
                                                                ControlToValidate="rdpNotesDate" ErrorMessage="Please select Date" ForeColor="Red">
                                                            </asp:RequiredFieldValidator>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td align="center" colspan="4">
                                                            <telerik:RadButton ID="rbSaveNotes" runat="server" AutoPostBack="false" Text="Save"
                                                                OnClientClicked="rbSaveNotes_OnClientClicked">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rbClear" runat="server" AutoPostBack="false" Text="Clear"
                                                                OnClientClicked="rbClear_OnClientClicked">
                                                            </telerik:RadButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </fieldset>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td colspan="4" align="center">
                                            <table width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgucNotes" PageSize="50" runat="server" AllowPaging="true" AllowSorting="true" AllowFilteringByColumn="true"
                                                            GridLines="None" Width="100%" PagerStyle-AlwaysVisible ="true">
                                                                <ClientSettings>
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                                <Selecting AllowRowSelect="true" />
                                                                <ClientEvents OnGridCreated="rgucNotes_OnGridCreated" OnCommand="rgucNotes_OnCommand"
                                                                    OnRowDataBound="rgucNotes_OnRowDataBound" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="false" EditMode="InPlace" AllowMultiColumnSorting="true"
                                                                ClientDataKeyNames="wf_cred_note_id, wf_cred_note, note_date" CommandItemDisplay="Top">
                                                                <NoRecordsTemplate>
                                                                    No records to display
                                                                </NoRecordsTemplate>
                                                         <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:Label ID="lblcmdNotes" runat="server" Text="Notes"></asp:Label>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkNotesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    OnClientClick="return lnkNotesClearFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkNotesShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                    OnClientClick="return lnkNotesShowHideFilter_OnClientClick(this);">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                               <asp:ImageButton ID="imgExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif" 
                                                                                    ToolTip="Export To Excel" OnClientClick="return imgExcel_OnClientClick(this);" />
                                                                                        </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="Edit">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="25px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="25px" />
                                                                    </telerik:GridEditCommandColumn>
                                                                    <telerik:GridBoundColumn DataField="facility" FilterControlAltText="Filter facility column"
                                                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Facility"
                                                                        SortExpression="facility" UniqueName="facility" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center"  VerticalAlign="top" Wrap="False" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top"  Wrap="True" />
                                                                    </telerik:GridBoundColumn>
                                                                     <telerik:GridBoundColumn DataField="provider" FilterControlAltText="Filter provider column"
                                                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Provider"
                                                                        SortExpression="provider" UniqueName="provider" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"  Wrap="False" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top"  Wrap="True" />
                                                                    </telerik:GridBoundColumn>
                                                                     <telerik:GridBoundColumn DataField="trainer" FilterControlAltText="Filter trainer column"
                                                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Trainer"
                                                                        SortExpression="trainer" UniqueName="trainer" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top"  Wrap="True" />
                                                                    </telerik:GridBoundColumn>
                                                                     <telerik:GridBoundColumn DataField="wf_carr_name" FilterControlAltText="Filter wf_carr_name column"
                                                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Network"
                                                                        SortExpression="wf_carr_name" UniqueName="wf_carr_name" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="True" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="note_date" HeaderText="Date" FilterControlAltText="Filter note_date column"
                                                                        DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" PickerType="none"
                                                                        SortExpression="note_date" FilterDateFormat="MM-dd-yyyy" UniqueName="note_date"
                                                                        AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="top" Wrap="True" Width="100px" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn DataField="wf_cred_note" FilterControlAltText="Filter wf_cred_note column"
                                                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Notes"
                                                                        SortExpression="wf_cred_note" UniqueName="wf_cred_note" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False" Width="500px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="True" Width="500px"/>
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="note_entered_by" FilterControlAltText="Filter note_entered_by column"
                                                                        FilterControlWidth="75%" CurrentFilterFunction="StartsWith" HeaderText="Entered By"
                                                                        SortExpression="note_entered_by" UniqueName="" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="75px" VerticalAlign="top"
                                                                            Wrap="False" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Width="75px" Wrap="True" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="creation_date" HeaderText="Entered On" FilterControlAltText="Filter creation_date column"
                                                                        DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" PickerType="none"
                                                                        SortExpression="creation_date" FilterDateFormat="MM-dd-yyyy" UniqueName="creation_date"
                                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                            Width="100px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="top" Wrap="True" Width="100px" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                        UniqueName="Delete">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" />
                                                                    </telerik:GridButtonColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
    <tr>
        <asp:HiddenField ID="hfContext" runat="server" />
        <asp:HiddenField ID="hfwfcrednoteid" runat="server" />
        <asp:HiddenField ID="hfContextID" runat="server" />
        <asp:HiddenField ID="hfViewContext" runat="server" />
        <asp:HiddenField ID="hfReportName" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
    </tr>
</table>
<telerik:RadAjaxLoadingPanel ID="ralpNotes" runat="server">
</telerik:RadAjaxLoadingPanel>
<style type="text/css">
    .fieldsetborder
    {
        border-right: black 1px solid;
        border-top: black 1px solid;
        border-left: black 1px solid;
        border-bottom: black 1px solid;
    }
    
    .rowselectClm
    {
        background: #FFFFE0 !important;
    }
</style>
<telerik:RadScriptBlock ID="rsbEntityinfo" runat="server">
    <script type="text/javascript" language="javascript">

        var cred_date, cred_notes, Notesmode, wfCredNoteId,showActiveFlag;


        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function BindUCCredNotes(Context, ContextID, ActiveFlag) {            
            showActiveFlag = ActiveFlag;
         Notesmode = 'INSERT';
            if (document.getElementById("<%= hfViewContext.ClientID %>").value != "View") {
                if (Context == "TRAINER" || Context == "NETWORK") {
                    $find("<%= rtbNotes.ClientID %>").set_value("");
                    document.getElementById("<%= tblNotesEntity.ClientID %>").style.display = "";
                    document.getElementById("<%= tblNotes.ClientID %>").style.display = "";
                    document.getElementById("<%= hfwfcrednoteid.ClientID %>").value = "";
                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        $find("<%= rdpNotesDate.ClientID%>").set_selectedDate(retDate);
                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });
                }
                else {
                    document.getElementById("<%= tblNotesEntity.ClientID %>").style.display = "none";
                    document.getElementById("<%= tblNotes.ClientID %>").style.display = "none";
                }
                if (ActiveFlag == "Y") {
                    document.getElementById("<%= tblNotes.ClientID %>").style.display = "";
                }
                else {
                    document.getElementById("<%= tblNotes.ClientID %>").style.display = "none";
                }
            }
            else {
                if (Context == "TRAINER" || Context == "NETWORK") {
                    document.getElementById("<%= tblNotesEntity.ClientID %>").style.display = "";
                }
                else {
                    document.getElementById("<%= tblNotesEntity.ClientID %>").style.display = "none";
                 }
            }
            if (Context == "TRAINER") {
                document.getElementById("<%= trucCredProvider.ClientID %>").style.display = "none";
                document.getElementById("<%= trucCredNetwork.ClientID %>").style.display = "";
                document.getElementById("<%= trucCredTrainer.ClientID %>").style.display = "";
                document.getElementById("<%= trucCredFacility.ClientID %>").style.display = "";
                $telerik.findElement($find("<%= rgucNotes.ClientID %>").get_element(), "imgExcel").style.display = "none";
            }
            else if (Context == "NETWORK") {
                document.getElementById("<%= trucCredProvider.ClientID %>").style.display = "";
                document.getElementById("<%= trucCredNetwork.ClientID %>").style.display = "";
                document.getElementById("<%= trucCredTrainer.ClientID %>").style.display = "none";
                document.getElementById("<%= trucCredFacility.ClientID %>").style.display = "";
                $telerik.findElement($find("<%= rgucNotes.ClientID %>").get_element(), "imgExcel").style.display = "none";
            }
            else {
                document.getElementById("<%= tblNotesEntity.ClientID %>").style.display = "none";
                $telerik.findElement($find("<%= rgucNotes.ClientID %>").get_element(), "lnkNotesClearFilter").style.display = "none";
                $find("<%= rgucNotes.ClientID %>").get_masterTableView().hideFilterItem();
               $telerik.findElement($find("<%= rgucNotes.ClientID %>").get_element(), "imgExcel").style.display = "";
                
             }
            document.getElementById("<%= hfContext.ClientID%>").value = Context;
            document.getElementById("<%= hfContextID.ClientID%>").value = ContextID;
            $telerik.findElement($find("<%= rgucNotes.ClientID %>").get_element(), "lnkNotesShowHideFilter").innerHTML = "Show Filter";
            $find("<%= rgucNotes.ClientID %>").get_masterTableView().hideFilterItem();
            $telerik.findElement($find("<%= rgucNotes.ClientID %>").get_element(), "lnkNotesClearFilter").style.display = "none";
            $find("<%= rgucNotes.ClientID %>").get_masterTableView().set_currentPageIndex(0);
            clearNotes();
            return false;
        }

        function rgucNotes_OnGridCreated(sender, args) {
            var browserWinHeight = document.body.clientHeight;
            var provdecidedHt;
            if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                //Non-IE                  
                browserWinHeight = window.innerHeight;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant Notesmode'                   
                browserWinHeight = document.documentElement.clientHeight;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                browserWinHeight = document.body.clientHeight;
            }
            var scrollArea = sender.GridDataDiv;

            if ($telerik.findElement(sender.get_element(), "lnkNotesShowHideFilter").innerHTML == "Show Filter") {
                provdecidedHt = browserWinHeight * 0.37;
            }
            else {
                provdecidedHt = browserWinHeight * 0.25;
            }
            if (provdecidedHt < 50)
                provdecidedHt = 50;
            if (scrollArea != null) {
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    sender.GridHeaderDiv.style.marginRight = "0px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    sender.GridHeaderDiv.style.marginRight = "17px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }
        }


        function rgucNotes_OnCommand(sender, args) {
            args.set_cancel(true);
            if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                BindCredNotes();
                return false;
            }
            if (args.get_commandName() == "Edit") {
                Notesmode = "UPDATE";
                sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(0);
                $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(1);
                $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(2);
                $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(3);
                $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(4);
                $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(5);
                $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(6);
                $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(7);
                $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(8);
                $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(9);
                rgucNotes_OnGridCreated($find("<%= rgucNotes.ClientID %>"), '');
                document.getElementById("<%= hfwfcrednoteid.ClientID %>").value = $find("<%= rgucNotes.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["wf_cred_note_id"];
                wfCredNoteId = document.getElementById("<%= hfwfcrednoteid.ClientID %>").value;
                $find("<%= rtbNotes.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_cred_note"));
                var wf_cred_note = new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("note_date"));
                $find("<%= rdpNotesDate.ClientID %>").set_selectedDate(wf_cred_note);
                var currItem = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()];
                $(currItem.get_cell("wf_cred_note")).addClass("rowselectClm");
                $(currItem.get_cell("note_date")).addClass("rowselectClm");
                $(currItem.get_cell("note_entered_by")).addClass("rowselectClm");
                $(currItem.get_cell("creation_date")).addClass("rowselectClm");
                return false;
            }
            if (args.get_commandName() == "Delete") {
                Notesmode = "DELETE";
                wfCredNoteId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_cred_note_id");
                if (confirm("Are you sure you want to delete the notes? ")) {
                    $find("<%= ralpNotes.ClientID %>").show("<% =tblrgNotes.ClientID %>");
                    wsOnboarding.SaveCredNotes(Notesmode, wfCredNoteId, "", "", "", SaveCredNotesSuccess, SaveCredNotesFailure);
                }
            }
        }



        function BindEmptyucCredNotes(sender, args) {            
            var rgucNotes = $find("<%= rgucNotes.ClientID %>").get_masterTableView();
            rgucNotes.set_dataSource(new Array());
            rgucNotes.set_virtualItemCount(0);
            rgucNotes.dataBind();
            rgucNotes_OnGridCreated($find("<%= rgucNotes.ClientID%>"), '');
            if (document.getElementById("<%= hfViewContext.ClientID %>").value != "View") {
                if (document.getElementById("<%= hfContext.ClientID%>").value != "GROUP") {
                    rgucNotes.hideColumn(1);
                    rgucNotes.hideColumn(2);
                    rgucNotes.hideColumn(3);
                    rgucNotes.hideColumn(4);
                }
                else {
                    rgucNotes.showColumn(1);
                    rgucNotes.showColumn(2);
                    rgucNotes.showColumn(3);
                    rgucNotes.showColumn(4);
                }
            }
            else {
                if (document.getElementById("<%= hfContext.ClientID%>").value != "GROUP") {
                    rgucNotes.hideColumn(0);
                    rgucNotes.hideColumn(1);
                    rgucNotes.hideColumn(2);
                    rgucNotes.hideColumn(3);
                }
                else {
                    rgucNotes.showColumn(0);
                    rgucNotes.showColumn(1);
                    rgucNotes.showColumn(2);
                    rgucNotes.showColumn(3);
                }
            }
            $find("<%= ralpNotes.ClientID %>").hide("<% =tblrgNotes.ClientID %>"); 
        }


        function lnkNotesClearFilter_OnClientClick(sender) {
            clearNotes();
            return false;
        }

        function lnkNotesShowHideFilter_OnClientClick(sender) {
            if (sender.innerHTML == "Show Filter") {
                $find("<%= rgucNotes.ClientID%>").get_masterTableView().showFilterItem();
                sender.innerHTML = "Hide Filter";
                rgucNotes_OnGridCreated($find("<%= rgucNotes.ClientID%>"), ''); 
                $find("<%= rwucNotes.ClientID %>").set_height(document.getElementById("<%= tblrgNotes.ClientID %>").clientHeight + 70 + "px");
                $telerik.findElement($find("<%= rgucNotes.ClientID%>").get_element(), "lnkNotesClearFilter").style.display = "";

            }
            else {
                $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideFilterItem();
                sender.innerHTML = "Show Filter";
                $telerik.findElement($find("<%= rgucNotes.ClientID%>").get_element(), "lnkNotesClearFilter").style.display = "none";
                clearNotes();
            }
            return false;
        }

        function clearNotes() {
            var rgucNotes = $find("<%= rgucNotes.ClientID %>");
            var filterRow = $telerik.$(rgucNotes.get_element()).find(".rgFilterRow");
            $telerik.findElement(filterRow[0], "note_date").value = "";
            $telerik.findElement(filterRow[0], "wf_cred_note").value = "";
            $telerik.findElement(filterRow[0], "note_entered_by").value = "";
            $telerik.findElement(filterRow[0], "creation_date").value = "";
            $telerik.findElement(filterRow[0], "facility").value = "";
            $telerik.findElement(filterRow[0], "provider").value = "";
            $telerik.findElement(filterRow[0], "trainer").value = "";
            $telerik.findElement(filterRow[0], "wf_carr_name").value = "";
            rgucNotes.get_masterTableView().get_filterExpressions().clear();
            rgucNotes.get_masterTableView().clearSelectedItems();
            BindCredNotes();       
            return false;
        }

        function imgRefresh_OnClientClick(sender) {
            BindCredNotes();
            return false;
        }

        function rbSaveNotes_OnClientClicked(sender, args) {
            var rfvCredDate = document.getElementById($find("<%= rdpNotesDate.ClientID%>").get_id().replace("rdpNotesDate", "rfvCredDate"));
            var rfvCredNotes = document.getElementById($find("<%= rtbNotes.ClientID%>").get_id().replace("rtbNotes", "rfvCredNotes"));
            if ($find("<%= rdpNotesDate.ClientID %>").get_selectedDate() == null || $find("<%= rtbNotes.ClientID %>").get_value() == "") {
                ValidatorEnable(rfvCredDate, true);
                ValidatorEnable(rfvCredNotes, true);
            }
            else {
                $find("<%= ralpNotes.ClientID %>").show("<% =tblrgNotes.ClientID %>");
                ValidatorEnable(rfvCredDate, false);
                ValidatorEnable(rfvCredNotes, false);
                if (wfCredNoteId == "") {
                    Notesmode = "INSERT";
                    wfCredNoteId = "";
                }
                else {
                    wfCredNoteId = document.getElementById("<%= hfwfcrednoteid.ClientID %>").value;
                }
                wsOnboarding.SaveCredNotes(Notesmode, wfCredNoteId, document.getElementById("<%= hfContextID.ClientID%>").value,
                                            $find("<%= rdpNotesDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"), $find("<%= rtbNotes.ClientID %>").get_value(), SaveCredNotesSuccess, SaveCredNotesFailure);
                return false;
            }
            return false;
        }

        function SaveCredNotesSuccess(result) {
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(0);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(1);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(2);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(3);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(4);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(5);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(6);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(7);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(8);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(9);
            $find("<%= rtbNotes.ClientID %>").set_value("");
            if (result.split("|")[0] == "SUCCESS") {
                alert("Saved Successfully");
                wfCredNoteId = "";
                if (Notesmode != "DELETE")
                    document.getElementById("<%= hfwfcrednoteid.ClientID %>").value = result.split("|")[1];
                else
                    document.getElementById("<%= hfwfcrednoteid.ClientID %>").value = "";
                Notesmode = "";
                wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                    $find("<%= rdpNotesDate.ClientID%>").set_selectedDate(retDate);
                }, function GetServerCurrentDateFailure(retVal) {
                    alert(retVal.get_message());
                });
                BindCredNotes();
            }
            else {
                $find("<%= ralpNotes.ClientID %>").hide("<% =tblrgNotes.ClientID %>");
                alert(result.split("|")[1]);
            }
            $find("<%= ralpNotes.ClientID %>").hide("<% =tblrgNotes.ClientID %>");
            return false;
        }

        function SaveCredNotesFailure(result) {
            $find("<%= ralpNotes.ClientID %>").hide("<% =tblrgNotes.ClientID %>");
            alert(result.get_message());
        }

        function GetCredNotesSuccess(result) {
            var rgucNotes = $find("<%= rgucNotes.ClientID %>").get_masterTableView();
            if (result.length > 0) {
                if (result[0].ErrMsg == "SUCCESS") {
                    rgucNotes.set_virtualItemCount(result[0].rows_count);
                    rgucNotes.set_dataSource(result);
                    rgucNotes.dataBind();
                    rgucNotes.clearSelectedItems();
                    rgucNotes_OnGridCreated($find("<%= rgucNotes.ClientID %>"), '');                    
                    if (rgucNotes.get_selectedItems().length == 0)
                        rgucNotes.selectItem(rgucNotes.get_dataItems()[0].get_element());
                    $find("<%= ralpNotes.ClientID %>").hide("<% =tblrgNotes.ClientID %>");
                }
                else {
                    $find("<%= ralpNotes.ClientID %>").hide("<% =tblrgNotes.ClientID %>");
                    alert(result[0].ErrMsg);
                }
            }
            else {
                BindEmptyucCredNotes();
            }
            $find("<%= rwucNotes.ClientID %>").set_height(document.getElementById("<%= tblrgNotes.ClientID %>").clientHeight + 70 + "px");
            return false;
        }

        function GetCredNotesFailure(result) {
            $find("<%= ralpNotes.ClientID %>").hide("<% =tblrgNotes.ClientID %>");
            alert(result.get_message());
        }

        function rbClear_OnClientClicked(sender, args) {
            var rfvCredNotes = document.getElementById($find("<%= rtbNotes.ClientID%>").get_id().replace("rtbNotes", "rfvCredNotes"));
            ValidatorEnable(rfvCredNotes, false);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(0);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(1);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(2);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(3);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(4);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(5);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(6);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(7);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(8);
            $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(9);
            $find("<%= rtbNotes.ClientID %>").set_value("");
            document.getElementById("<%= hfwfcrednoteid.ClientID %>").value = "";
            wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                $find("<%= rdpNotesDate.ClientID%>").set_selectedDate(retDate);
            }, function GetServerCurrentDateFailure(retVal) {
                alert(retVal.get_message());
            });
            var currItem = $find("<%= rgucNotes.ClientID%>").get_masterTableView().get_dataItems()[args.get_commandArgument()];
            BindCredNotes();
            return false;
        }

        function rgucNotes_OnRowDataBound(sender, args) {
            if (document.getElementById("<%= hfwfcrednoteid.ClientID %>").value == args.get_item().get_dataItem().wf_cred_note_id)
                sender.get_masterTableView().selectItem(args.get_item().get_element());
            $(args.get_item().get_cell("wf_cred_note")).removeClass("rowselectClm");
            $(args.get_item().get_cell("note_date")).removeClass("rowselectClm");
            $(args.get_item().get_cell("note_entered_by")).removeClass("rowselectClm");
            $(args.get_item().get_cell("creation_date")).removeClass("rowselectClm");
            var EditButton = args.get_item().findElement("EditButton");
            var DeleteButton = args.get_item().findElement("Delete");
            if (document.getElementById("<%= hfViewContext.ClientID %>").value != "View") {
                if (document.getElementById("<%= hfContext.ClientID%>").value != "GROUP") {
                    if (args.get_item().get_dataItem().wf_task_txn_dtl_id == null && showActiveFlag == "Y") {
                        EditButton.style.visibility = "";
                        DeleteButton.style.visibility = "";
                    }
                    else if (args.get_item().get_dataItem().wf_task_txn_dtl_id == null && showActiveFlag == "N") {
                        EditButton.style.visibility = "hidden";
                        DeleteButton.style.visibility = "hidden";
                    }
                    else if (args.get_item().get_dataItem().wf_task_txn_dtl_id != null) {
                        EditButton.style.visibility = "hidden";
                        DeleteButton.style.visibility = "hidden";
                    }
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(1);
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(2);
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(3);
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(4);
                }
                else {
                    args.get_item().findElement("EditButton").style.visibility = "hidden";
                    args.get_item().findElement("Delete").style.visibility = "hidden";
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(1);
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(2);
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(3);
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(4);
                }
            }
            else {
                if (document.getElementById("<%= hfContext.ClientID%>").value != "GROUP") {
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(0);
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(1);
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(2);
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().hideColumn(3);
                }
                else {
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(0);
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(1);
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(2);
                    $find("<%= rgucNotes.ClientID%>").get_masterTableView().showColumn(3);
                }
            }
        }
        
        //Added by M.Ushanandhini for Group Level notes report
        function imgExcel_OnClientClick(sender) {
            $find("<% =ralpNotes.ClientID %>").show("<%= tblrgNotes.ClientID %>");
            var paramlist = "+P_GRP_ID=" + document.getElementById("<%= hfContextID.ClientID%>").value;
            wsOnboarding.RunOnboardCredNotesReport(paramlist, RunOnboardCredNotesReportSuccess, RunOnboardCredNotesReportFailure)
            return false;
        }

        function RunOnboardCredNotesReportSuccess (retval)
        {
         if (retval.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                $find("<% =ralpNotes.ClientID %>").hide("<%= tblrgNotes.ClientID %>");
                $find("<%= rbFile.ClientID %>").click();
            }
            else {
                $find("<% =ralpNotes.ClientID %>").hide("<%= tblrgNotes.ClientID %>");
                alert(retval.split("|")[1]);
            }
        }

        function RunOnboardCredNotesReportFailure(retval) {
            $find("<% =ralpNotes.ClientID %>").hide("<%= tblrgNotes.ClientID %>");
            alert(retval.get_message());
        }

        function BindCredNotes() {            
            $find("<%= ralpNotes.ClientID %>").show("<% =tblrgNotes.ClientID %>");
            wsOnboarding.GetCredNotes(document.getElementById("<%= hfContext.ClientID%>").value, document.getElementById("<%= hfContextID.ClientID%>").value, $find("<%= rgucNotes.ClientID%>").get_masterTableView().get_currentPageIndex().toString(), $find("<%= rgucNotes.ClientID%>").get_masterTableView().get_pageSize().toString(), $find("<%= rgucNotes.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                                                $find("<%= rgucNotes.ClientID%>").get_masterTableView().get_filterExpressions().toList(), GetCredNotesSuccess, GetCredNotesFailure);
            return false;
        }
    </script>
</telerik:RadScriptBlock>
