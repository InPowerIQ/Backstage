<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucGroupInfo.ascx.vb"
    Inherits="Tools_ucGroupInfo" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="uc1" %>
<%@ Register Src="~/Tools/ucExecuteNote.ascx" TagName="ucExecuteNote" TagPrefix="uc" %>
<telerik:RadAjaxManagerProxy ID="ramSearchGrp" runat="server">
</telerik:RadAjaxManagerProxy>
<asp:HiddenField ID="ShowExecuteNotes" runat="server" />
<asp:HiddenField ID="hfGroupID" runat="server" />
<telerik:RadScriptBlock ID="rsbGroupInfo" runat="server">
    <script type="text/javascript">
        //While find image button call function in ucSearchGroup.ascx user control
        var active = 0;
        var keyPress = '';
        var ShowNotes = '';
        var alertFlag = "YES";

        function imgbtnFind_OnClientClick(sender) {
            var rgGroups = $find("<%= rgGroups.ClientID %>").get_masterTableView();
            if ((rgGroups.get_editItems().length > 0) || (rgGroups.get_insertItem() != null)) {
                alert("Please save or cancel the Group changes");
                return false;
            }
            else if (rgGroups.get_dataItems().length >= 0) {
                ucSearchGroup("", "Y");
                return false;
            }
            else {
                return false;
            }
        }

        function rcbGroup_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["grpUniversity"] = "N";
            args.get_context()["Corporate"] = "N";
        }

        function rcbCobraCombo_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                    sender.commitChanges();
                }
            }
        }


        function rcbGroup_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("grpnum"));
                    sender.commitChanges();
                }
            }
        }

        function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
            if (ShowNotes != sender.get_text()) {
                if (document.getElementById("<%= ShowExecuteNotes.ClientID %>").value == "SHOW") {
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfExecFlag").value = "Y";
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfContextId").value = "GRP_ID";
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfGrpID").value = sender.get_selectedItem().get_value();
                    ucExecuteNote()
                }
                else {
                    $find("<%= rgGroups.ClientID %>").get_masterTableView().rebind();
                }
            }

        }

        function rcbGroup_OnClientDropDownClosing(sender, args) {
            if (sender.get_text() == "") {
                $find("<%= rgGroups.ClientID %>").get_masterTableView().rebind();
            }

        }

        function rcbGroup_OnClientSelectedIndexChanging(sender, args) {
            args.get_item().set_text(args.get_item().get_attributes().getAttribute("grpnum"));
        }


        function rcbGroup_OnClientDropDownOpened(sender, args) {
            ShowNotes = sender.get_text();
        }

        function rcbGroup_OnClientItemsRequested(sender, args) {

            if (sender.get_items().get_count() != 0) {

                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    if (keyPress == "GRID") {
                        sender.hideDropDown();
                    }
                    var item = sender.findItemByValue(sender.get_value());
                    if (item != null) {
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
                            alert("Problem in getting Groups. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }


        function ucSearchGroupResult(grpNum, grpID, ACAReport, GroupName, context) {
            var rgGroups = $find("<%= rgGroups.ClientID %>").get_masterTableView();
            var rcbGroup = $find($("[id*='rcbGroup']")[0].id);
            if (rcbGroup == null) {
                if ($find($("[id*='rcbGroup']")[1].id) != null) {
                    rcbGroup = $find($("[id*='rcbGroup']")[1].id);
                }
                else {
                    rcbGroup = rgGroups.get_dataItems(0)[0].findControl("rcbGroup");
                }
            }

            rcbGroup.get_items().clear();
            rcbGroup.clearSelection();
            rcbGroup.set_value(grpID);
            if (context == "GRIDSEL") {
                if (document.getElementById("<%= ShowExecuteNotes.ClientID %>").value == "SHOW") {
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfExecFlag").value = "Y";
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfContextId").value = "GRP_ID";
                    document.getElementById("<%= ucExecuteNote.ClientID %>" + "_hfGrpID").value = grpID;
                    ucExecuteNote()
                }
                else {
                    $find("<%= rgGroups.ClientID %>").get_masterTableView().rebind();
                }
            }

        }

        function ucExecuteNoteReturn() {
            $find("<%= rgGroups.ClientID %>").get_masterTableView().rebind();
        }


        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function onkeypress(e) {
            var charInp = window.event.keyCode;
            if (charInp == 13) {
                return false;
            }
        }

        function rgGroups_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            scrollArea.style.height = dataHeight + "px"
        }

    </script>
</telerik:RadScriptBlock>
<table id="tblGroupDtl" runat="server" cellpadding="0" cellspacing="0" style="table-layout: fixed;
    width: 100%">
    <tr>
        <td valign="top" style="width: 5%">
            <table>
                <tr>
                    <td valign="middle">
                        <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Find" TabIndex="0" Style="cursor: pointer" Width="18px" Height="18px"
                            OnClientClick="return imgbtnFind_OnClientClick(this)" />
                    </td>
                    <td>
                        <asp:ImageButton ID="imgbtnAdd" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                            ToolTip="Add Group" Width="18px" Height="18px" Visible="false" />
                    </td>
                </tr>
                <tr style="padding-top: 5px;">
                    <td valign="middle">
                        <asp:ImageButton ID="imgNotes" runat="server" ImageUrl="~/Picture/Notes.png" Width="18px"
                            ToolTip="Notes" Height="18px" Visible="false" OnClientClick="return false;" />
                    </td>
                    <td>
                        <asp:ImageButton ID="imgAttach" runat="server" ImageUrl="~/Picture/paper_clip.png"
                            Width="18px" ToolTip="Attachments" Height="18px" Visible="false" />
                    </td>
                </tr>
            </table>
        </td>
        <td style="padding-left: 1%">
            <div>
                <table style="table-layout: fixed; width: 97%">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgGroups" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                AllowAutomaticUpdates="True" AllowSorting="True" AutoGenerateColumns="False"
                                DataSourceID="EDSGroup" GridLines="None" Width="100%">
                                <ValidationSettings CommandsToValidate="PerformInsert,Update" ValidationGroup="vgGroup"
                                    EnableValidation="true" />
                                <ClientSettings>
                                    <Selecting AllowRowSelect="false" />
                                    <Scrolling FrozenColumnsCount="1" UseStaticHeaders="true" AllowScroll="true" ScrollHeight="30px" />
                                    <ClientEvents />
                                </ClientSettings>
                                <MasterTableView EditMode="InPlace" DataKeyNames="GRP_ID,COBRA_ADMIN" DataSourceID="EDSGroup"
                                    ClientDataKeyNames="GRP_ID" CommandItemDisplay="None" Width="100%">
                                    <NoRecordsTemplate>
                                        <div align="left" style="width: 100%">
                                            <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                                Width="150px" DropDownWidth="400px" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                                                OnClientKeyPressing="rcbGroup_OnClientKeyPressing" OnClientSelectedIndexChanging="rcbGroup_OnClientSelectedIndexChanging"
                                                OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                                EnableTextSelection="true" TabIndex="1" AutoPostBack="false" EnableLoadOnDemand="true"
                                                HighlightTemplatedItems="true" MarkFirstMatch="true" Filter="StartsWith">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                                <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                            <table >
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                               #= Text #
                                                            </td>
                                                            <td align="left" >
                                                                #= Attributes.name #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </div>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                            CancelText="Cancel" UniqueName="EditCommandColumn" Display="false">
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                            <HeaderStyle HorizontalAlign="Center" Width="50px" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="grp_num" UniqueName="grp_num" HeaderText="Group Num"
                                            HeaderStyle-Font-Bold="true">
                                            <ItemTemplate>
                                                <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                                    OnClientSelectedIndexChanging="rcbGroup_OnClientSelectedIndexChanging" OnClientDropDownOpened="rcbGroup_OnClientDropDownOpened"
                                                    Width="150px" DropDownWidth="400px" Text='<%# Eval("grp_num") %>' OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                                    OnClientKeyPressing="rcbGroup_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                                                    OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" TabIndex="1" AutoPostBack="false"
                                                    OnClientDropDownClosing="rcbGroup_OnClientDropDownClosing" EnableLoadOnDemand="true"
                                                    Filter="StartsWith" EnableTextSelection="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 80px;">
                                                                    <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                </td>
                                                                <td align="left">
                                                                    <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                                                    </asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                      <table>
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                               #= Text #
                                                            </td>
                                                            <td align="left" >
                                                                #= Attributes.name #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbGroupNum" runat="server" MaxLength="10" Style="text-transform: uppercase"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="90%" TabIndex="1" Text='<%# Bind("GRP_NUM") %>'>
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblImpGrpNum" runat="server" Text="*" ForeColor="Red">
                                                </asp:Label>
                                                </br>
                                                <asp:RequiredFieldValidator ID="rfvGroupNum" runat="server" ControlToValidate="rtbGroupNum"
                                                    ForeColor="Red" Display="Dynamic" ErrorMessage="Please enter Group Num" ValidationGroup="vgGroup"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="200px" Wrap="false" />
                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="200px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="name" UniqueName="name" HeaderText="Name"
                                            HeaderStyle-Font-Bold="true">
                                            <ItemTemplate>
                                                <asp:Label ID="lblGroupName" runat="server" Text='<%# Eval("name") %>' SkinID="No Bold"></asp:Label>
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbGroupName" runat="server" MaxLength="40" Text='<%# Bind("NAME") %>'
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2" Width="90%" Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblImpGrpName" runat="server" Text="*" ForeColor="Red">
                                                </asp:Label>
                                                </br>
                                                <asp:RequiredFieldValidator ID="rfvGroupName" runat="server" ControlToValidate="rtbGroupName"
                                                    ForeColor="Red" Display="Dynamic" ErrorMessage="Please enter Name" ValidationGroup="vgGroup"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="200px" Wrap="false" />
                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="200px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="cobra_admin" UniqueName="cobraAdmin" HeaderText="Cobra Admin"
                                            HeaderStyle-Font-Bold="true" Display="false">
                                            <ItemTemplate>
                                                <asp:Label ID="lblGroupCobraAdmin" runat="server" Text='<%# IIF( Eval("cobra_admin")="T","TPA Adminstered COBRA", IIF( Eval("cobra_admin")="G","Group Adminstered COBRA", IIF( Eval("cobra_admin")="O","Outsourced COBRA", IIF( Eval("cobra_admin")="N","No COBRA election", "")))) %>'
                                                    SkinID="No Bold"></asp:Label>
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbCobraAdmin" runat="server" Width="80%" SelectedValue='<%# Bind("COBRA_ADMIN") %>'
                                                    MarkFirstMatch="true" TabIndex="3" Filter="StartsWith" OnClientKeyPressing="rcbCobraCombo_OnClientKeyPressing">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="No COBRA election" Value="N" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Group Adminstered COBRA" Value="G" />
                                                        <telerik:RadComboBoxItem Text="TPA Adminstered COBRA" Value="T" />
                                                        <telerik:RadComboBoxItem Text="Outsourced COBRA" Value="O" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </EditItemTemplate>
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="200px" Wrap="false" />
                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="200px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="tax_id" HeaderText="Tax ID" UniqueName="taxId"
                                            HeaderStyle-Font-Bold="true" Display="false">
                                            <ItemTemplate>
                                                <asp:Label ID="lblGroupTaxId" runat="server" Text='<%# Eval("tax_id") %>' SkinID="No Bold"></asp:Label>
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbGroupTaxId" runat="server" MaxLength="12" Style="text-transform: uppercase"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="90%" TabIndex="4" Text='<%# Bind("TAX_ID") %>'>
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblImpTaxId" runat="server" Text="*" ForeColor="Red">
                                                </asp:Label>
                                                </br>
                                                <asp:RequiredFieldValidator ID="rfvTaxId" runat="server" ControlToValidate="rtbGroupTaxId"
                                                    ForeColor="Red" Display="Dynamic" ErrorMessage="Please enter Tax Id" ValidationGroup="vgGroup"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" Wrap="false" />
                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="SCHOOL_FLAG" HeaderText="School?" UniqueName="SchFlag"
                                            HeaderStyle-Font-Bold="true" Display="true">
                                            <ItemTemplate>
                                                <asp:CheckBox ID="chSchoolFlag" runat="server" Checked='<%# IIF(Eval("SCHOOL_FLAG")="Y","True","False") %>'
                                                    onclick="return DoNotAllowToEdit('', this )" />
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="chEditSchoolFlag" runat="server" Checked='<%# IIF(Eval("SCHOOL_FLAG")="Y","True","False") %>'
                                                    TabIndex="5" />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="chInsSchoolFlag" runat="server" TabIndex="5" />
                                            </InsertItemTemplate>
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="70px" Wrap="false" />
                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="70px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="K_12_FLAG" HeaderText="K-12?" UniqueName="K12Flag"
                                            HeaderStyle-Font-Bold="true" Display="true">
                                            <ItemTemplate>
                                                <asp:CheckBox ID="chK12Flag" runat="server" Checked='<%# IIF(Eval("K_12_FLAG")="Y","True","False") %>'
                                                    onclick="return DoNotAllowToEdit('', this )" />
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="chEditK12Flag" runat="server" Checked='<%# IIF(Eval("K_12_FLAG")="Y","True","False") %>'
                                                    TabIndex="6" />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="chInsK12Flag" runat="server" TabIndex="6" />
                                            </InsertItemTemplate>
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" Wrap="false" />
                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="CORPORATE_FLAG" HeaderText="Corporate?" UniqueName="CorporateFlag"
                                            HeaderStyle-Font-Bold="true" Display="true">
                                            <ItemTemplate>
                                                <asp:CheckBox ID="chCorpFlag" runat="server" Checked='<%# IIF(Eval("CORPORATE_FLAG")="Y","True","False") %>'
                                                    onclick="return DoNotAllowToEdit('', this )" />
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="chEditCorpFlag" runat="server" Checked='<%# IIF(Eval("CORPORATE_FLAG")="Y","True","False") %>'
                                                    TabIndex="7" />
                                            </EditItemTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="chInsCorpFlag" runat="server" TabIndex="7" />
                                            </InsertItemTemplate>
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="72px" Wrap="false" />
                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="72px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="mpi_c_code" HeaderText="MPI C Code" UniqueName="mpi_c_code"
                                            HeaderStyle-Font-Bold="true" Display="false">
                                            <ItemTemplate>
                                                <asp:Label ID="lblMpiCCode" runat="server" Text='<%# Eval("mpi_c_code") %>' SkinID="No Bold"></asp:Label>
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbMpiCCode" runat="server" MaxLength="30" Style="text-transform: uppercase"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="90%" TabIndex="8" Text='<%# Bind("MPI_C_CODE") %>'>
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" Wrap="false" />
                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="MBI_GRP_NUM" HeaderText="MBI Grp Num" UniqueName="mbi_grp_num"
                                            HeaderStyle-Font-Bold="true" Display="false">
                                            <ItemTemplate>
                                                <asp:Label ID="lblMbiGrpNum" runat="server" Text='<%# Eval("MBI_GRP_NUM") %>' SkinID="No Bold"></asp:Label>
                                            </ItemTemplate>
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbMbiGrpNum" runat="server" MaxLength="12" Style="text-transform: uppercase"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="90%" TabIndex="9" Text='<%# Bind("MBI_GRP_NUM") %>'>
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" Wrap="false" />
                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="grp_num"
                                            Text="Delete" UniqueName="DeleteColumn" ConfirmTextFormatString="Are you sure want to delete this Group - {0}?"
                                            Display="false">
                                            <HeaderStyle Wrap="false" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:EntityDataSource ID="EDSGroup" runat="server" ConnectionString="name=ucGroupInfoEntities"
                                DefaultContainerName="ucGroupInfoEntities" AutoSort="true" EnableFlattening="False"
                                EntitySetName="GROUPS" OrderBy="it.[GRP_NUM]" EnableDelete="True" EnableInsert="True"
                                EnableUpdate="True" Where="it.grp_id=@grp_id">
                                <WhereParameters>
                                    <asp:Parameter Name="grp_id" Type="Int32" DefaultValue="0" />
                                </WhereParameters>
                                <InsertParameters>
                                    <asp:Parameter Name="STATUS" Type="String" DefaultValue="NEW" />
                                    <asp:Parameter Name="SCHOOL_FLAG" Type="String" DefaultValue="N" />
                                    <asp:Parameter Name="K_12_FLAG" Type="String" DefaultValue="N" />
                                    <asp:Parameter Name="CORPORATE_FLAG" Type="String" DefaultValue="N" />
                                    <asp:Parameter Name="EXPORT_BILLS_TO_VIVATURE_FLAG" Type="String" DefaultValue="N" />
                                    <asp:Parameter Name="AUTO_GEN_ACA_REP_FLAG" Type="String" DefaultValue="N" />
                                </InsertParameters>
                                <UpdateParameters>
                                    <asp:Parameter Name="SCHOOL_FLAG" Type="String" DefaultValue="N" />
                                    <asp:Parameter Name="K_12_FLAG" Type="String" DefaultValue="N" />
                                    <asp:Parameter Name="CORPORATE_FLAG" Type="String" DefaultValue="N" />
                                    <asp:Parameter Name="STATUS" Type="String" DefaultValue="NEW" />
                                    <asp:Parameter Name="EXPORT_BILLS_TO_VIVATURE_FLAG" Type="String" DefaultValue="N" />
                                    <asp:Parameter Name="AUTO_GEN_ACA_REP_FLAG" Type="String" DefaultValue="N" />
                                </UpdateParameters>
                            </asp:EntityDataSource>
                        </td>
                    </tr>
                </table>
            </div>
        </td>
    </tr>
    <tr>
        <td>
            <uc1:ucSearchGroup ID="ucSearchGroup" runat="server" />
            <uc:ucExecuteNote ID="ucExecuteNote" runat="server" />
        </td>
    </tr>
</table>
