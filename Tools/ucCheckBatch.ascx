<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucCheckBatch.ascx.vb"
    Inherits="Tools_ucCheckBatch" %>
<telerik:RadScriptBlock ID="rsbBatch" runat="server">
    <script language="javascript" type="text/javascript">
        var alertFlag = "YES";

        function rcbBatch_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
        }


        function rcbBatch_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    var item = sender.findItemByValue(sender.get_value());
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
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Problem in getting Check Batch.");
                            return false;
                        }
                    }
                }
            }
        }

        function rcbBatch_OnClientDropDownOpening(sender, args) {

        }
    </script>
</telerik:RadScriptBlock>
<telerik:RadComboBox ID="rcbBatch" runat="server" AppendDataBoundItems="true" EmptyMessage="Select"
    OnClientDropDownOpening="rcbBatch_OnClientDropDownOpening" MarkFirstMatch="true"
    Filter="StartsWith" Width="150px" EnableLoadOnDemand="true" AutoPostBack="false"
    DropDownWidth="800px" DataTextField="chk_bat_id" OnClientItemsRequesting="rcbBatch_OnClientItemsRequesting"
    OnClientItemsRequested="rcbBatch_OnClientItemsRequested">
    <WebServiceSettings Path="~/wsMailRoom.asmx" Method="GetCheckBatches">
    </WebServiceSettings>
    <HeaderTemplate>
        <table width="100%" style="table-layout: fixed">
            <tr>
                <td align="left" style="white-space: nowrap; width: 12%">
                    <asp:Label ID="lblBatID" runat="server" Text="Batch ID"></asp:Label>
                </td>
                <td align="left" style="white-space: nowrap; width: 18%">
                    <asp:Label ID="lblName" runat="server" Text="Batch Name"></asp:Label>
                </td>
                <td align="center" style="white-space: nowrap; width: 10%">
                    <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date"></asp:Label>
                </td>
                <td align="center" style="white-space: nowrap; width: 10%">
                    <asp:Label ID="lblPrcsDate" runat="server" Text="Process Date"></asp:Label>
                </td>
                <td align="center" style="white-space: nowrap; width: 8%">
                    <asp:Label ID="lblRecipntTyp" runat="server" Text="Recipient Type"></asp:Label>
                </td>
            </tr>
        </table>
    </HeaderTemplate>
    <ClientItemTemplate>
    <table width="100%" style="table-layout: fixed">
    <tr>
    <td align="left" style="white-space: nowrap; width:12%">
          #= Text #
    </td>
    <td align="left" style="white-space: nowrap; width:18%">
          #= Attributes.batch_name #
    </td>
    <td align="center" style="white-space: nowrap; width:10%">
          #= Attributes.batch_date #
    </td>
    <td align="center" style="white-space: nowrap; width:10%">
         #= Attributes.process_through_date #
    </td>
    <td align="center" style="white-space: nowrap; width:8%">
         #= Attributes.recipient_type #
    </td>
    </tr>
    </table>
    </ClientItemTemplate>
</telerik:RadComboBox>
