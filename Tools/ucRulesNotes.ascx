<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucRulesNotes.ascx.vb"
    Inherits="Tools_ucRulesNotes" %>
<table id="tblRuleNote" runat="server" width="100%">
    <tr>
        <td>
            <telerik:RadWindow ID="rwRuleNote" runat="server" Modal="true" VisibleStatusbar="false"
                Title="Plan Rule Notes" Behaviors="Resize,close,move" Width="750pc" Height="400px">
                <ContentTemplate>
                    <table id="tblNote" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgRuleNote" runat="server" AutoGenerateColumns="False" Width="100%"
                                    DataSourceID="sdsRuleNotes" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                    Height="150px">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnCommand="function(){}" OnRowClick="rgRuleNote_OnRowClick" />
                                    </ClientSettings>
                                    <MasterTableView DataKeyNames="not_id,comments" ClientDataKeyNames="comments" DataSourceID="sdsRuleNotes"
                                        AutoGenerateColumns="false">
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="typ_code" FilterControlAltText="Filter not_type_code column"
                                                HeaderText="Note Type" SortExpression="not_type_code" UniqueName="not_type_code">
                                                <HeaderStyle Font-Bold="true" Width="90px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle Width="90px" HorizontalAlign="left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="action_type" FilterControlAltText="Filter action_type column"
                                                HeaderText="Action" SortExpression="action_type" UniqueName="action_type">
                                                <HeaderStyle Font-Bold="true" Width="70px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle Width="70px" HorizontalAlign="left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="eff_date" FilterControlAltText="Filter eff_date column"
                                                HeaderText="Eff Date" SortExpression="eff_date" UniqueName="eff_date" DataFormatString="{0:MM-dd-yyyy}">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="80px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="term_date" FilterControlAltText="Filter term_date column"
                                                HeaderText="Term Date" SortExpression="term_date" UniqueName="term_date" DataFormatString="{0:MM-dd-yyyy}">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="80px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="creation_date" FilterControlAltText="Filter creation_date column"
                                                HeaderText="Creation Date" SortExpression="creation_date" UniqueName="creation_date"
                                                DataFormatString="{0:MM-dd-yyyy}">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="80px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="created_by" FilterControlAltText="Filter created_by column"
                                                HeaderText="Created By" SortExpression="created_by" UniqueName="created_by">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblComments" runat="server" Text="Comments" Font-Bold="true"></asp:Label>
                                <telerik:RadTextBox ID="rtbComments" runat="server" TextMode="MultiLine" Height="150px"
                                    ReadOnly="true" Width="100%" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <asp:SqlDataSource ID="sdsRuleNotes" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
           n.not_id
         , n.grp_id
         , nt.not_type_id
         , nt.not_type_code                                              typ_code
         , nt.not_action_type                                            action_type
         , n.effective_date                                             eff_date
         , n.Termination_date                                           term_date
         , n.comments                                                    comments
         , n.creation_date                                              creation_date
         , n.created_by                                                   created_by
    FROM 
          notes n 
          JOIN notes_types nt   ON (nt.not_type_id=n.not_type_id)
    WHERE
         n.grp_id = :P_GRP_ID 
         AND n.not_type_id 
           IN ( SELECT 
                         not_type_id 
                FROM 
                         notes_types 
               WHERE 
                        not_type_code = 'TRAIN ELIG' )
     ORDER BY 
              n.effective_date DESC, n.termination_date DESC">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfRulesGrpId" Name="P_GRP_ID" DbType="Int32" PropertyName="Value" />
                </SelectParameters>
            </asp:SqlDataSource>
        </td>
    </tr>
</table>
<asp:HiddenField ID="hfRulesGrpId" runat="server" />
<telerik:RadScriptBlock ID="rsbRules" runat="server">
    <script language="javascript" type="text/javascript">
        var Comments
        var TxtComments
        function ucRuleNotes() {

            $find("<%= rwRuleNote.ClientID %>").show()

        }

        function rgRuleNote_OnRowClick(sender, args) {
            TxtComments = $find("<%= rtbComments.ClientID %>")
            Comments = args.get_tableView().get_owner()._clientKeyValues[args.get_itemIndexHierarchical()].comments
            TxtComments.set_value(Comments)
        }
        function rgRuleNote_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var compareHt = window.innerHeight;
            if (50 > dataHeight) {
                scrollArea.style.height = dataHeight + 50 + "px";
            }
            else {
                scrollArea.style.height = (50 * 3) + "px";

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
    </script>
</telerik:RadScriptBlock>
