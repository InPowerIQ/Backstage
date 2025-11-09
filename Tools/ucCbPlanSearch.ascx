<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucCbPlanSearch.ascx.vb"
    Inherits="Tools_ucCbPlanSearch" %>
<asp:HiddenField ID="hfGrpID" runat="server" />
<telerik:RadScriptBlock ID="rsbPlan" runat="server">
    <script language="javascript" type="text/javascript">


        var alertFlag = "YES";

        function rcbPlans_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["GrpID"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
            args.get_context()["matchStr"] = sender.get_text();
        }

        function rcbPlans_OnClientItemsRequested(sender, args) {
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

        function OnClientDropDownOpened(sender, args) {
            sender.requestItems(sender.get_text());
        }

        function rcbPlans_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_attributes().getAttribute("plnID"));
                }
            }
        }

   
    </script>
</telerik:RadScriptBlock>
<telerik:RadComboBox ID="rcbPlans" runat="server" Width="150px" DropDownWidth="800px"
    OnClientItemsRequesting="rcbPlans_OnClientItemsRequesting" MarkFirstMatch="true"
    Filter="StartsWith" OnClientDropDownOpened="OnClientDropDownOpened" ChangeTextOnKeyBoardNavigation="true"
    OnClientKeyPressing="rcbPlans_OnClientKeyPressing" OnClientItemsRequested="rcbPlans_OnClientItemsRequested"
    HighlightTemplatedItems="true" EnableLoadOnDemand="true" AppendDataBoundItems="true">
    <WebServiceSettings Path="../wsFlex.asmx" Method="GetFlexPlan">
    </WebServiceSettings>
    <HeaderTemplate>
        <table width="100%" style="table-layout: fixed">
            <tr>
                <td style="width: 100px; min-width: 100px; max-width: 100px;">
                    <asp:Label ID="lblHdrPlnNum" runat="server" Text="Pln Num"></asp:Label>
                </td>
                <td style="width: 200px; min-width: 200px; max-width: 200px;">
                    <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                </td>
                <td style="width: 100px; min-width: 100px; max-width: 100px;">
                    <asp:Label ID="lblHdrEffDate" runat="server" Text="Eff Date"></asp:Label>
                </td>
                <td style="width: 100px; min-width: 100px; max-width: 100px;">
                    <asp:Label ID="lblHdrTermDate" runat="server" Text="Term Date"></asp:Label>
                </td>
                <td style="width: 100px; min-width: 100px; max-width: 100px;">
                    <asp:Label ID="lblHdrStatus" runat="server" Text="Status"></asp:Label>
                </td>
                <td style="width: 100px; min-width: 100px; max-width: 100px;">
                    <asp:Label ID="lblPlnID" runat="server" Text="Pln ID"></asp:Label>
                </td>
            </tr>
        </table>
    </HeaderTemplate>
    <ClientItemTemplate>
        <table width="100%" style="table-layout: fixed">
            <tr>
                <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                    #= Text #
                </td>
               <td align="left" style="width: 200px; min-width: 200px; max-width: 200px;">
                    #= Attributes.Descrip #     
                </td>
                <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                    #= Attributes.EffDate #     
                </td>
                <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                    #= Attributes.TermDate #     
                </td>
                 <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                    #= Attributes.Status #
                </td>
                <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                    #= Attributes.plnID #     
                </td>
            </tr>
        </table>
    </ClientItemTemplate>
</telerik:RadComboBox>
