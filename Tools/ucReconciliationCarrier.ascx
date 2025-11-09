<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucReconciliationCarrier.ascx.vb"
    Inherits="Tools_ucReconciliationCarrier" %>
<telerik:RadScriptBlock ID="rsbSelectCarrier" runat="server">
    <script type="text/javascript">
        var alertFlag = "YES";

        function rcbCarrier_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["grp_id"] = document.getElementById("<%= hfGroupID.ClientID %>").value;
        }

        function rcbCarrier_OnClientItemsRequested(sender, args) {

            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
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
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("err_msg"));
                            sender.get_items().clear();
                            return false;
                        }
                    }
                }
            }
        }

        function rcbCarrier_OnClientKeyPressing(sender, args) {

            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("ptynum"));
                }
            }
        }
 
    </script>
</telerik:RadScriptBlock>
<div>
    <telerik:RadComboBox ID="rcbCarrier" runat="server" AppendDataBoundItems="true" EmptyMessage=""
        Width="150px" DropDownWidth="400px" EnableLoadOnDemand="true" MarkFirstMatch="true"
        DataTextField="pty_num" OnClientItemsRequesting="rcbCarrier_OnClientItemsRequesting"
        OnClientKeyPressing="rcbCarrier_OnClientKeyPressing" Filter="StartsWith" OnClientItemsRequested="rcbCarrier_OnClientItemsRequested"
        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
        <HeaderTemplate>
            <table>
                <tr>
                    <td align="left" style="width: 100px; vertical-align: top">
                        <asp:Label ID="lblPtyNum" runat="server" Text="Party Num">
                        </asp:Label>
                    </td>
                    <td align="left" style="vertical-align: top">
                        <asp:Label ID="lblName" runat="server" Text="Name">
                        </asp:Label>
                    </td>
                </tr>
            </table>
        </HeaderTemplate>
        <ClientItemTemplate>
            <table>
                <tr>
                    <td align="left" style="width: 100px; vertical-align: top">
                        #= Text #
                    </td>
                    <td align="left" style="vertical-align: top" >
                        #= Attributes.name #     
                    </td>                                               
                </tr>
            </table>
        </ClientItemTemplate>
        <WebServiceSettings Path="~/wsReconciliation.asmx" Method="GetReconsCarrier">
        </WebServiceSettings>
    </telerik:RadComboBox>
    <asp:HiddenField ID="hfGroupID" runat="server" />
</div>
