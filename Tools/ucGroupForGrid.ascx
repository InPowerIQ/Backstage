<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucGroupForGrid.ascx.vb"
    Inherits="ucGroupForGrid" %>
<asp:HiddenField ID="hfGrpUniversity" Value="N" runat="server" />
<asp:HiddenField ID="hfCorporate" Value="N" runat="server" />
<asp:HiddenField ID="hfAddWhere" Value="" runat="server" />
<telerik:RadScriptBlock ID="rsbSelectStudent" runat="server">
    <script type="text/javascript">
        var alertFlag = "YES";

        function rcbGroup_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["grpUniversity"] = document.getElementById("<%= hfGrpUniversity.ClientID %>").value;
            args.get_context()["Corporate"] = document.getElementById("<%= hfCorporate.ClientID %>").value;
            args.get_context()["additionalWhere"] = document.getElementById("<%= hfAddWhere.ClientID %>").value;
        }

        function rcbGroup_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
        }
                
        function rcbGroup_OnClientSelectedIndexChanging(sender, args) {
            args.get_item().set_text(args.get_item().get_attributes().getAttribute("grpnum"));
        }



        function rcbGroup_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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

        function rcbGroup_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function rcbGroup_OnClientDropDownClosed(sender, args) {
            if (sender.get_selectedItem() != null)
                sender.set_text(sender.get_selectedItem().get_attributes().getAttribute("grpnum"));
        }

    </script>
</telerik:RadScriptBlock>
<div>
    <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
        Width="150px" DropDownWidth="400px" EnableLoadOnDemand="true" MarkFirstMatch="true" Filter="Contains"
        DataTextField="grp_num" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
        OnClientKeyPressing="rcbGroup_OnClientKeyPressing" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
        <HeaderTemplate>
            <table>
                <tr>
                    <td align="left" style="width: 80px;">
                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                        </asp:Label>
                    </td>
                    <td align="left">
                        <asp:Label ID="lblName" runat="server" Text="Name">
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
</div>
