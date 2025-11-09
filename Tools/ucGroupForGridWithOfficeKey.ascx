<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucGroupForGridWithOfficeKey.ascx.vb" Inherits="ucGroupForGridWithOfficeKey" %>
<asp:HiddenField ID="hfGrpUniversity" Value="N" runat="server" />
<asp:HiddenField ID="hfCorporate" Value="N" runat="server" />
<telerik:RadScriptBlock ID="rsbSelectStudent" runat="server">
    <script type="text/javascript">
        var alertFlag = "YES";

        function rcbGroup_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["grpUniversity"] = document.getElementById("<%= hfGrpUniversity.ClientID %>").value;
            args.get_context()["Corporate"] = document.getElementById("<%= hfCorporate.ClientID %>").value;

        }

        function rcbGroup_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
        }



        function rcbGroup_OnClientSelectedIndexChanging(sender, args) {
            args.get_item().set_text(args.get_item().get_attributes().getAttribute("grpnum"));
        }



        function rcbGroup_OnClientItemsRequested(sender, args) {

            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    var item = sender.findItemByValue(sender.get_value());
                    if (item != null) {
                        // item.select();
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
        Width="150px" DropDownWidth="500px" EnableLoadOnDemand="true" MarkFirstMatch="true"
        DataTextField="grp_num" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
        OnClientKeyPressing="rcbGroup_OnClientKeyPressing" Filter="Contains" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
        <HeaderTemplate>
            <table>
                <tr>
                    <td align="left" style="width: 80px;">
                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                        </asp:Label>
                    </td>
                    <td align="left" style="width: 340px;">
                        <asp:Label ID="lblName" runat="server" Text="Name">
                        </asp:Label>
                    </td>
                     <td align="left" style="width: 80px;">
                        <asp:Label ID="lblOfficeKey" runat="server" Text="Office Key">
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
                                              <td align="left" style="width: 340px;" >
                                                    #= Attributes.name #     
                                               </td>
                                               <td align="left" style="width: 80px;">
                                             <%--  #= Attributes.amdofficekey #--%>
                                               </td>
                                       </tr>
                                 </table>
        </ClientItemTemplate>
        <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
        </WebServiceSettings>
    </telerik:RadComboBox>
</div>
