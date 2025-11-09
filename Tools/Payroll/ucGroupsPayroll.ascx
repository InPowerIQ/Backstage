<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucGroupsPayroll.ascx.vb"
    Inherits="Tools_Payroll_ucGroupsPayroll" %>
<telerik:RadScriptBlock ID="rsbSelectGroup" runat="server">
    <script type="text/javascript">

        var alertFlag = "YES";
        function rcbPayrollGroups_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
        }

        function rcbPayrollGroups_OnClientItemsRequested(sender, args) {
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
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                            sender.get_items().clear();
                            return false;
                        }
                    }
                }
            }
        }

        function rcbPayrollGroups_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("grpnum"));
                }
            }
        }
        
    </script>
</telerik:RadScriptBlock>
<telerik:RadComboBox ID="rcbPayrollGroups" AppendDataBoundItems="true" EmptyMessage=""
    MarkFirstMatch="true" Width="150px" DropDownWidth="400px" EnableLoadOnDemand="true"
    Filter="StartsWith" DataTextField="grp_num" OnClientItemsRequesting="rcbPayrollGroups_OnClientItemsRequesting"
    OnClientKeyPressing="rcbPayrollGroups_OnClientKeyPressing" OnClientItemsRequested="rcbPayrollGroups_OnClientItemsRequested"
    ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" runat="server">
    <WebServiceSettings Path="~/wsPayroll.asmx" Method="GetGroups">
    </WebServiceSettings>
    <HeaderTemplate>
        <table>
            <tr>
                <td align="left" style="width: 150px;">
                    <asp:Label ID="lblHdrGrpNum" runat="server" Text="Group Num"></asp:Label>
                </td>
                <td align="left">
                    <asp:Label ID="lblHdrGrpName" runat="server" Text="Name"></asp:Label>
                </td>
            </tr>
        </table>
    </HeaderTemplate>
    <ClientItemTemplate>
        <table>
            <tr>
               <td align="left" style="width: 150px;">
                   #= Text #
               </td>
               <td align="left">
                   #= Attributes.name # 
              </td>                
            </tr>
        </table>
    </ClientItemTemplate>
</telerik:RadComboBox>
