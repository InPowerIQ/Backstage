<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucReconciliationGroup.ascx.vb"
    Inherits="Tools_ucReconciliationGroup" %>
<asp:HiddenField ID="hfBillReconcile" runat="server" Value="N" />
<asp:HiddenField ID="hfReconcileAction" runat="server" Value="N" />
<telerik:RadScriptBlock ID="rsbSelectGroup" runat="server">
    <script type="text/javascript">
        var alertFlag = "YES";

        function rcbGroup_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["billReconcile"] = document.getElementById("<%= hfBillReconcile.ClientID %>").value;
            args.get_context()["Reconcile_action"] = document.getElementById("<%= hfReconcileAction.ClientID %>").value;
        }

        function rcbGroup_OnClientItemsRequested(sender, args) {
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

        function rcbGroup_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("grpnum"));
                }
            }
        }      

    </script>
</telerik:RadScriptBlock>
<div>
    <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
        Width="150px" DropDownWidth="400px" EnableLoadOnDemand="true" MarkFirstMatch="true"
        DataTextField="grp_num" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
        OnClientKeyPressing="rcbGroup_OnClientKeyPressing" Filter="StartsWith" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
        <HeaderTemplate>
            <table>
                <tr>
                    <td align="left" style="width: 100px; vertical-align: top">
                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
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
        <WebServiceSettings Path="~/wsReconciliation.asmx" Method="GetReconsGroups">
        </WebServiceSettings>
    </telerik:RadComboBox>
</div>
