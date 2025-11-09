<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucCbPayrollLegalGroups.ascx.vb"
    Inherits="Tools_Payroll_ucCbPayrollLegalGroups" %>
<telerik:RadScriptBlock ID="rsbSelectStudent" runat="server">
    <script type="text/javascript">
        var alertFlag = "YES";
        var TaxYear = "";
        var PayCliInfo = "";
        function rcbPayrollGroups_OnClientItemsRequesting(sender, args) {           
            if (document.getElementById("<%= hfTaxYear.ClientID %>").value == "Y") {
                wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) { // Added by Saranya on 11-02-2016 
                    TaxYear = new Date(retDate).getFullYear();

                }, function GetServerCurrentDateFailure(retVal) {
                    alert(retVal.get_message());
                }); 
            }
            if (document.getElementById("<%= hfPayCliInfo.ClientID %>").value == "Y") {
                PayCliInfo = "Y";
            }
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["Addtional_res"] = document.getElementById("<%= hfAddRes.ClientID %>").value;
            args.get_context()["Tax_year"] = TaxYear;
            args.get_context()["PayCliInfo"] = PayCliInfo;
        }

        function rcbPayrollGroups_OnClientSelectedIndexChanging(sender, args) {            
            args.get_item().set_text(args.get_item().get_attributes().getAttribute("grpnum"));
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
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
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

        function rcbPayrollGroups_OnClientDropDownClosed(sender, args) {
            if (sender.get_selectedItem() != null)
                sender.set_text(sender.get_selectedItem().get_attributes().getAttribute("grpnum"));
        }

    </script>
</telerik:RadScriptBlock>
<telerik:RadComboBox ID="rcbPayrollGroups" AppendDataBoundItems="true" EmptyMessage=""
    MarkFirstMatch="true" Width="150px" DropDownWidth="450px" EnableLoadOnDemand="true"
    Filter="StartsWith" DataTextField="grp_num" OnClientItemsRequesting="rcbPayrollGroups_OnClientItemsRequesting"
    OnClientKeyPressing="rcbPayrollGroups_OnClientKeyPressing" OnClientItemsRequested="rcbPayrollGroups_OnClientItemsRequested"
    ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" runat="server">
    <WebServiceSettings Path="~/wsPayroll.asmx" Method="GetPayGroups">
    </WebServiceSettings>
    <HeaderTemplate>
        <table>
            <tr>
                <td style="width: 150px;">
                    <asp:Label ID="lblHdrGrpNum" runat="server" Text="Group Num"></asp:Label>
                </td>
                <td style="width: 270px;">
                    <asp:Label ID="lblHdrGrpName" runat="server" Text="Legal Name"></asp:Label>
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
                <td align="left" style="width: 250px;">
                    #= Attributes.legalName # 
                </td>                
                </tr>
                </table>
    </ClientItemTemplate>
</telerik:RadComboBox>
<asp:HiddenField ID="hfAddRes" runat="server" Value="N" />
<asp:HiddenField ID="hfTaxYear" runat="server" />
<asp:HiddenField ID="hfPayCliInfo" runat="server" Value="N" />
