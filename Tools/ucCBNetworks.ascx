<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucCBNetworks.ascx.vb"
    Inherits="Tools_ucCBNetworks" %>
<telerik:RadScriptBlock ID="rsbCBNetworks" runat="server">
    <script type="text/javascript">


        function rcbNetworks_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
        }


        function rcbNetworks_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("pty_num"));
                }
            }
        }

    </script>
</telerik:RadScriptBlock>
<div>
    <telerik:RadComboBox ID="rcbNetworks" runat="server" EmptyMessage="" Width="150px"
        HighlightTemplatedItems="true" DropDownWidth="400px" EnableLoadOnDemand="true"
        MarkFirstMatch="true" OnClientItemsRequesting="rcbNetworks_OnClientItemsRequesting"
        OnClientKeyPressing="rcbNetworks_OnClientKeyPressing" Filter="StartsWith" AutoPostBack="false">
        <HeaderTemplate>
            <table>
                <tr>
                    <td align="left" style="width: 80px;">
                        <asp:Label ID="lblPtyNum" runat="server" Text="Pty Num">
                        </asp:Label>
                    </td>
                    <td align="left">
                        <asp:Label ID="lblNetName" runat="server" Text="Name">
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
        <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetCBNetworks">
        </WebServiceSettings>
    </telerik:RadComboBox>
</div>
