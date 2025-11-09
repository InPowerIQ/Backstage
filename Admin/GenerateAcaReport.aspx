<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GenerateAcaReport.aspx.vb"
    Inherits="Admin_GenerateAcaReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="fmGenerateAcaReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmGenerateAcaReport" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpGenerateAcaReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rjmGenerateAcaReport" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblGenerateAcaReport">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblGenerateAcaReport" LoadingPanelID="ralpGenerateAcaReport" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rbGenerate">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblGenerateAcaReport" LoadingPanelID="ralpGenerateAcaReport" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbGenerateReport" runat="server">
            <script type="text/javascript">
                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grpUniversity"] = "N";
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
                
            </script>
        </telerik:RadScriptBlock>
        <fieldset>
            <table id="tblGenerateAcaReport" runat="server" cellspacing="0" cellpadding="0" width="1000px">
                <tr>
                    <td>
                        <table width="300px" style="margin-left: 350px">
                            <tr>
                                <td width="200px" align="left" height="30px" valign="top">
                                    <asp:Label ID="lblSelectGroup" runat="server" Text="Select Group"></asp:Label>
                                </td>
                                <td id="tdgroup" runat="server">
                                    <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage="Select"
                                        Width="180px" DropDownWidth="350px" HighlightTemplatedItems="true" EnableTextSelection="true"
                                        TabIndex="1" AutoPostBack="true" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                        OnClientItemsRequested="rcbGroup_OnClientItemsRequested" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                        ChangeTextOnKeyBoardNavigation="true">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 80px;">
                                                        <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 270px;">
                                                        <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                                            <table >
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
                                </td>
                            </tr>
                            <tr>
                                <td id="tdlocation" width="200px" align="left" height="30px" valign="top" runat="server"
                                    style="display: none">
                                    <asp:Label ID="lblGrplocation" runat="server" Text="Select Location"></asp:Label>
                                </td>
                                <td id="tblChk" runat="server">
                                    <telerik:RadComboBox ID="rcbLocation" runat="server" AppendDataBoundItems="false"
                                        DataSourceID="sdsLocation" DataTextField="description" DataValueField="rep_loc_id"
                                        Width="180px" AutoPostBack="true" Visible="False" EmptyMessage="Select">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="Select" Selected="true" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <asp:RequiredFieldValidator ID="rfvLocation" runat="server" ControlToValidate="rcbLocation"
                                        ForeColor="Red" ErrorMessage="Please select Location" ValidationGroup="vgACAReport"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </td>
                                <td id="tdDisplayGrp" runat="server">
                                    <asp:CheckBox ID="ChkDisplaygroup" runat="server" Checked="true" Visible="False" />
                                </td>
                            </tr>
                            <tr>
                                <td width="100px" align="left" height="30px" valign="top">
                                    <asp:Label ID="lblYear" runat="server" Text="Select Year"></asp:Label>
                                </td>
                                <td id="tdyear" runat="server">
                                    <telerik:RadComboBox ID="rcbyear" runat="server" Width="180px" AutoPostBack="true"
                                        DataSourceID="sdsyear" AppendDataBoundItems="true" DataTextField="REPORT_YEAR"
                                        DataValueField="ACA_REP_YEAR_ID">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="Select" Selected="true" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <asp:RequiredFieldValidator ID="rfvYear" runat="server" ControlToValidate="rcbyear"
                                        InitialValue="Select" ForeColor="Red" ErrorMessage="Please select Year" ValidationGroup="vgACAReport"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </td>
                                <td>
                                    <asp:Label ID="lblManYear" runat="server" ForeColor="Red" Style="vertical-align: middle"
                                        Text="*" Width="9px"></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td width="100px" align="left" height="30px" valign="top">
                                    <asp:Label ID="lblselectform" runat="server" Text="Select ACA Form "></asp:Label>
                                </td>
                                <td id="tdAcaForm" runat="server">
                                    <telerik:RadComboBox ID="rcbAcaForm" runat="server" Width="180px" AutoPostBack="true"
                                        DataSourceID="sdsformtype" DataTextField="report" DataValueField="aca_ann_rep_id"
                                        EmptyMessage="Select">
                                    </telerik:RadComboBox>
                                    <asp:RequiredFieldValidator ID="rfvACAForm" runat="server" ControlToValidate="rcbAcaForm"
                                        ForeColor="Red" ErrorMessage="Please select ACAForm" ValidationGroup="vgACAReport"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </td>
                                <td>
                                    <asp:Label ID="lblManForm" runat="server" ForeColor="Red" Style="vertical-align: middle"
                                        Text="*" Width="9px"></asp:Label>
                                </td>
                            </tr>
                            <tr id="Form1095C">
                                <td>
                                </td>
                                <td id="td1095C" runat="server">
                                    <telerik:RadComboBox ID="rcb1095C" runat="server" Width="180px" AutoPostBack="true">
                                        <Items>
                                            <telerik:RadComboBoxItem Selected="true" Text="ALL" Value="ALL" />
                                            <telerik:RadComboBoxItem Text="1095C_PART1" Value="1095C_PART1" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                            <tr id="Form1095B">
                                <td>
                                </td>
                                <td id="td1095B" runat="server">
                                    <telerik:RadComboBox ID="rcb1095B" runat="server" Width="180px" AutoPostBack="true">
                                        <Items>
                                            <telerik:RadComboBoxItem Selected="true" Text="All" Value="ALL" />
                                            <telerik:RadComboBoxItem Text="1095B_PART1_2_3" Value="1095B_PART1_2_3" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                            <tr id="Form1094C">
                                <td>
                                </td>
                                <td id="td1094C" runat="server">
                                    <telerik:RadComboBox ID="rcb1094C" runat="server" Width="180px" AutoPostBack="true">
                                        <Items>
                                            <telerik:RadComboBoxItem Selected="true" Text="All" Value="ALL" />
                                            <telerik:RadComboBoxItem Text="1094C_PART1_2" Value="1094C_PART1_2" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                            <tr id="Form1094B">
                                <td>
                                </td>
                                <td id="td1094B" runat="server">
                                    <telerik:RadComboBox ID="rcb1094B" runat="server" Width="180px" AutoPostBack="true">
                                        <Items>
                                            <telerik:RadComboBoxItem Selected="true" Text="All" Value="ALL" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                        </table>
                        <table id="tbGenerate" runat="server" width="300px" style="margin-left: 300px">
                            <tr>
                                <td align="center">
                                    <telerik:RadButton ID="rbGenerate" runat="server" Text="Generate" ValidationGroup="vgACAReport"
                                        AutoPostBack="true">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </fieldset>
        <asp:SqlDataSource ID="sdsLocation" runat="server" ConnectionString="<%$ ConnectionStrings:MyConnStr %>"
            ProviderName="<%$ ConnectionStrings:MyConnStr.ProviderName %>" SelectCommand="SELECT
        rl.description
        ,rl.rep_loc_id 
        
FROM
       reporting_locations rl
WHERE
     rl.grp_id =  :P_GRP_ID
    ">
            <SelectParameters>
                <asp:ControlParameter ControlID="rcbGroup" Name="P_GRP_ID" />
            </SelectParameters>
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsformtype" runat="server" ConnectionString="<%$ ConnectionStrings:MyConnStr %>"
            ProviderName="<%$ ConnectionStrings:MyConnStr.ProviderName %>"></asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsyear" runat="server" ConnectionString="<%$ ConnectionStrings:MyConnStr %>"
            ProviderName="<%$ ConnectionStrings:MyConnStr.ProviderName %>" SelectCommand="SELECT
       aca_rep_year_id
	, report_year
FROM
	aca_reporting_year
WHERE
	report_year IN (TO_CHAR(SYSDATE, 'RRRR'), (SELECT TO_CHAR(SYSDATE - 365 , 'RRRR') FROM dual WHERE TO_CHAR(SYSDATE, 'MON') IN ('JAN', 'FEB', 'MAR')) )
    "></asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
