<%@ Page Language="VB" AutoEventWireup="false" CodeFile="DatalysExport.aspx.vb" Inherits="DatalysExport"%>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmDatalys" runat="server" EnablePageMethods="true">
    </telerik:RadScriptManager>
    <telerik:RadAjaxManager ID="ramDatalys" runat="server">
    </telerik:RadAjaxManager>
     <telerik:RadScriptBlock ID="rsbDatalys" runat="server">
     <script type="text/javascript">

         function rbSubmit_OnClientClicking(sender, args) {
             if (Page_ClientValidate()) {
                 var ruAttachAllFiles = $telerik.findControl(document, "ruAttachFiles");
                 if (ruAttachAllFiles.getUploadedFiles().length != 0) {
                     args.set_cancel(false);
                 }
                 else {
                     alert("Please Select file");
                     args.set_cancel(true);
                 }
             }

         }

         function rbVerify_OnClientClicking(sender, args) {
             var rtbVerify = $find('<%=rtbPassword.ClientID %>');
             if (rtbVerify.get_value() != "") {
                 args.set_cancel(false);
             }
             else {
                 alert("Please enter Token");
                 args.set_cancel(true);
             }
         }

     </script>
     </telerik:RadScriptBlock>
    <div>
        <table width="700px">
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadComboBox ID="rcbDatalysGroups" runat="server" DataSourceID="sdsDatalysGroups"
                        DataValueField="grp_id" DataTextField="grp_name" Width="300px" AutoPostBack="false"
                        AppendDataBoundItems="true">
                        <Items>
                            <telerik:RadComboBoxItem Text="Select Group" Value="0" />
                        </Items>
                    </telerik:RadComboBox>
                    <asp:Label ID="lblManDatalysGroups" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <asp:SqlDataSource ID="sdsDatalysGroups" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
	g.grp_id
	, g.grp_num
	, g.name	grp_name
FROM
	groups g
	JOIN	group_admin_services	gas	ON	(gas.grp_id = g.grp_id)
	JOIN	admin_services		aserv	ON	(aserv.adm_serv_id = gas.adm_serv_id)	
WHERE
	g.school_flag = 'Y'
	AND	aserv.adm_serv_code = 'DATALYS'
	AND	TRUNC(SYSDATE) BETWEEN gas.effective_date AND NVL(gas.termination_date, TRUNC(SYSDATE)) ">
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
            <td colspan="4" align="center">
            <asp:RequiredFieldValidator
                                    ID="rfvDatalysGroups" runat="server" ControlToValidate="rcbDatalysGroups" Display="Dynamic" InitialValue="Select Group"
                                    ErrorMessage="Please Select Group" ValidationGroup="ValidateDatalys" ForeColor="Red"></asp:RequiredFieldValidator>
            </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblUserName" runat="server" Text="User Id"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbUserName" runat="server" Width="140px">
                    </telerik:RadTextBox>
                    <asp:Label ID="lblManUserName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                </td>
                <td>
                    <asp:Label ID="lblPassword" runat="server" Text="Password"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPassword" runat="server" Width="140px">
                    </telerik:RadTextBox>
                    <asp:Label ID="lblManPassword" runat="server" ForeColor="Red" Text="*"></asp:Label>
                </td>
            </tr>
            <tr>
            <td>
           
            </td>
            <td>
             <asp:RequiredFieldValidator
                                    ID="rfvUserName" runat="server" ControlToValidate="rtbUserName" Display="Dynamic"
                                    ErrorMessage="Please enter User Id" ValidationGroup="ValidateDatalys"  ForeColor="Red"></asp:RequiredFieldValidator>
            </td>
            <td>
            </td>
            <td>
              <asp:RequiredFieldValidator
                                    ID="rfvPassword" runat="server" ControlToValidate="rtbPassword" Display="Dynamic"
                                    ErrorMessage="Please enter Password" ValidationGroup="ValidateDatalys"  ForeColor="Red"></asp:RequiredFieldValidator>
            </td>
            </tr>
            <tr>
                <td style="width">
                    <asp:Label ID="lblFile" runat="server" Text="File"></asp:Label>
                </td>
                <td>
                    <telerik:RadAsyncUpload ID="ruAttachFiles" runat="server" Width="290px" MaxFileInputsCount="1">
                        <Localization Select="Upload" />
                    </telerik:RadAsyncUpload>
                </td>
                <td>
                    <asp:Label ID="lblTkoen" runat="server" Text="Token"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbVerify" runat="server" Width="260px">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <table>
                        <tr>
                            <td>
                                <telerik:RadButton ID="rbSubmit" runat="server" Text="Submit" CausesValidation="true" ValidationGroup="ValidateDatalys" OnClientClicking="rbSubmit_OnClientClicking" Width="100px">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbVerify" runat="server" Text="Verify" ValidationGroup="ValidateDatalys" OnClientClicking="rbVerify_OnClientClicking" Width="100px">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <asp:Label ID="lblConfirmation" runat="server"></asp:Label>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
