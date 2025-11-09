<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucReportingLocation.ascx.vb"
    Inherits="Tools_ucReportingLocation" %>
<telerik:RadScriptBlock ID="rsbReportingLocation" runat="server">
    <script type="text/javascript">

        function rcbReportingLocation_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("rep_loc_code"));                    
                }
            }
        }

        function rcbReportingLocation_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["grp_id"] = document.getElementById("<%= hfGroupID.ClientID %>").value;
        }

        function rcbReportingLocation_OnClientItemsRequested(sender, args) {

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
                            alert("Problem in getting Location. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }

        function rcbReportingLocation_OnClientSelectedIndexChanging(sender, args) {
            args.get_item().get_attributes().getAttribute("grp_num");
        }

    </script>
</telerik:RadScriptBlock>
<div>
    <telerik:RadComboBox ID="rcbReportingLocation" runat="server" MarkFirstMatch="true"
        DataTextField="rep_loc_code" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
        HighlightTemplatedItems="true" AppendDataBoundItems="true" Width="150px" DropDownWidth="700px"
        EnableLoadOnDemand="true" AutoPostBack="false" OnClientKeyPressing="rcbReportingLocation_OnClientKeyPressing"
        EmptyMessage="" OnClientItemsRequesting="rcbReportingLocation_OnClientItemsRequesting"
        OnClientItemsRequested="rcbReportingLocation_OnClientItemsRequested">
        <HeaderTemplate>
            <table>
                <tr>
                    <td align="left" style="width: 80px">
                        <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                    </td>
                    <td align="left" style="width: 200px">
                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                    </td>
                    <td align="left" style="width: 120px">
                        <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                    </td>
                    <td align="left" style="width: 250px">
                        <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                    </td>
                </tr>
            </table>
        </HeaderTemplate>
        <ClientItemTemplate>
            <table>
                <tr>
                    <td align="left" style="width:80px">
                        #= Attributes.grp_num #
                    </td>
                    <td align="left" style="width:200px">
                        #= Attributes.name #
                    </td>
                    <td align="left" style="width:120px">
                        #= Text #
                    </td>
                    <td align="left" style="width:250px">
                        #= Attributes.description #
                    </td>
                </tr>
            </table>
        </ClientItemTemplate>
        <WebServiceSettings Path="~/wsCobra.asmx" Method="GetReportingLocation">
        </WebServiceSettings>
    </telerik:RadComboBox>
    <asp:HiddenField ID="hfGroupID" runat="server" />
</div>
