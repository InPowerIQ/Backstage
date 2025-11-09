<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucExecuteNote.ascx.vb"
    Inherits="Tools_ucExecuteNote" %>
<telerik:RadScriptBlock ID="rsbExeCuteNote" runat="server">
    <script language="javascript" type="text/javascript">
        var NotesList;
        var NoteIndex = 0;
        function ucExecuteNote() {
            wsBackStage.GetExecuteNotesQuery(document.getElementById("<%= hfContextId.ClientID %>").value, document.getElementById("<%= hfGrpID.ClientID %>").value, document.getElementById("<%= hfPlnClmInfoId.ClientID %>").value, document.getElementById("<%= hfPtyID.ClientID %>").value,  document.getElementById("<%= hfProviderPtyId.ClientID %>").value,  document.getElementById("<%= hfClmHdrID.ClientID %>").value, document.getElementById("<%= hfBnkAccID.ClientID %>").value, document.getElementById("<%= hfExecFlag.ClientID %>").value, document.getElementById("<%= hfAllowSeq.ClientID %>").value, getExecuteNoteSuccess, getExecuteNoteFailure);
        }

        function getExecuteNoteSuccess(dataValues) {
            NotesList = dataValues;
            if (NoteIndex <= NotesList.length - 1) {
                if (NotesList[NoteIndex].ErrMsg == "SUCCESS") {
                    document.getElementById("<%= hfAllowSeq.ClientID %>").value = NotesList[0].Allow_seq
                    document.getElementById("<%= hfNotID.ClientID %>").value = NotesList[NoteIndex].not_id
                    $find("<%= rtbContext.ClientID %>").set_value(NotesList[NoteIndex].context);
                    $find("<%= rtbDescription.ClientID %>").set_value(NotesList[NoteIndex].context_description);
                    $find("<%= rtbType.ClientID %>").set_value(NotesList[NoteIndex].not_type_code);
                    $find("<%= rtbAction.ClientID %>").set_value(NotesList[NoteIndex].not_action_type);
                    $find("<%= rtbCreated.ClientID %>").set_value(NotesList[NoteIndex].created_by);
                    $find("<%= rtbEffDate.ClientID %>").set_value(NotesList[NoteIndex].effective_date);
                    $find("<%= rtbReviewDate.ClientID %>").set_value(NotesList[NoteIndex].review_date);
                    $find("<%= rtbTermDate.ClientID %>").set_value(NotesList[NoteIndex].termination_date);
                    $find("<%= rtbComment.ClientID %>").set_value(NotesList[NoteIndex].comments);
                    $find("<%= rwExecuteNote.ClientID %>").set_title(NotesList[NoteIndex].not_action_type + " Note");
                    $find("<%= rwExecuteNote.ClientID %>").show()
                    $find("<%= rtbContext.ClientID %>").focus();
                }
                else {
                    ucExecuteNoteReturn();
                }

            }

        }

        function getExecuteNoteFailure(dataValues) {
            alert(dataValues);
        }

        function rtbNoteConfirm_OnClientClicked(sender, args) {
            wsBackStage.CreateConfirmations(document.getElementById("<%= hfNotID.ClientID %>").value, document.getElementById("<%= hfAllowSeq.ClientID %>").value, getConfirmSuccess, getConfirmFailure);
        }

        function getConfirmSuccess() {
            NoteIndex = NoteIndex + 1;
            if (NoteIndex <= NotesList.length - 1) {
                if (NotesList[NoteIndex].ErrMsg == "SUCCESS") {
                    document.getElementById("<%= hfAllowSeq.ClientID %>").value = NotesList[0].Allow_seq
                    document.getElementById("<%= hfNotID.ClientID %>").value = NotesList[NoteIndex].not_id
                    $find("<%= rtbContext.ClientID %>").set_value(NotesList[NoteIndex].context);
                    $find("<%= rtbDescription.ClientID %>").set_value(NotesList[NoteIndex].context_description);
                    $find("<%= rtbType.ClientID %>").set_value(NotesList[NoteIndex].not_type_code);
                    $find("<%= rtbAction.ClientID %>").set_value(NotesList[NoteIndex].not_action_type);
                    $find("<%= rtbCreated.ClientID %>").set_value(NotesList[NoteIndex].created_by);
                    $find("<%= rtbEffDate.ClientID %>").set_value(NotesList[NoteIndex].effective_date);
                    $find("<%= rtbReviewDate.ClientID %>").set_value(NotesList[NoteIndex].review_date);
                    $find("<%= rtbTermDate.ClientID %>").set_value(NotesList[NoteIndex].termination_date);
                    $find("<%= rtbComment.ClientID %>").set_value(NotesList[NoteIndex].comments);
                    $find("<%= rwExecuteNote.ClientID %>").set_title(NotesList[NoteIndex].not_action_type + " Note");
                    $find("<%= rtbContext.ClientID %>").focus();
                }
            }
            else if (NoteIndex > NotesList.length - 1) {
                $find("<%= rwExecuteNote.ClientID %>").close()
                ucExecuteNoteReturn();
            }
        }

        function getConfirmFailure() {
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

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 13) || (args.get_keyCode == 10)) {
                args.set_cancel(true);
            }
        }

    </script>
</telerik:RadScriptBlock>
<table>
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
            <asp:HiddenField ID="hfNotID" runat="server" />
            <asp:HiddenField ID="hfAllowSeq" runat="server" />
        </td>
    </tr>
</table>
<telerik:RadWindow ID="rwExecuteNote" runat="server" Modal="true" VisibleStatusbar="false"
    Behaviors="None" Visible="true" Width="720px" Height="280px">
    <ContentTemplate>
        <table>
            <tr>
                <td>
                    <asp:Label ID="lblContext" runat="server" Text="Context"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadTextBox ID="rtbContext" runat="server" Width="100px" ReadOnly="true"
                        TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                    <telerik:RadTextBox ID="rtbDescription" runat="server" Width="583px" ReadOnly="true"
                        TabIndex="2" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblHead" runat="server">
                        <tr>
                            <td style="width: 97px">
                                <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                            </td>
                            <td style="width: 50px">
                                <asp:Label ID="lblAction" runat="server" Text="Action"></asp:Label>
                            </td>
                            <td style="width: 247px">
                                <asp:Label ID="lblCreated" runat="server" Text="Created By"></asp:Label>
                            </td>
                            <td align="left" style="width: 88px">
                                <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                            </td>
                            <td align="left" style="width: 90px">
                                <asp:Label ID="lblRevDate" runat="server" Text="Rev Date"></asp:Label>
                            </td>
                            <td style="width: 90px; text-align: left">
                                <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td colspan="">
                    <telerik:RadTextBox ID="rtbType" runat="server" Width="100px" ReadOnly="true" TabIndex="3"
                        onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                    <telerik:RadTextBox ID="rtbAction" runat="server" Width="50px" ReadOnly="true" TabIndex="4"
                        onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                    <telerik:RadTextBox ID="rtbCreated" runat="server" Width="250px" ReadOnly="true"
                        TabIndex="5" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                    <telerik:RadTextBox ID="rtbEffDate" runat="server" Width="90px" ReadOnly="true" TabIndex="6"
                        Style="text-align: center" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                    <telerik:RadTextBox ID="rtbReviewDate" runat="server" Width="90px" ReadOnly="true"
                        Style="text-align: center" TabIndex="7" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                    <telerik:RadTextBox ID="rtbTermDate" runat="server" Width="90px" ReadOnly="true"
                        Style="text-align: center" TabIndex="8" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblComments" runat="server" Text="Comments"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadTextBox ID="rtbComment" runat="server" TextMode="MultiLine" MaxLength="4000"
                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="9" Height="80px" Width="688px"
                        ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td align="right">
                    <telerik:RadButton ID="rtbNoteConfirm" runat="server" Text="Confirm" AutoPostBack="false"
                        Style="text-align: center" TabIndex="10" OnClientClicked="rtbNoteConfirm_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr align="center">
                <td>
                    <asp:Label ID="lblErrMsg" runat="server" SkinID="NoBold" ForeColor="Red"></asp:Label>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
