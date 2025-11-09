<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EDIRealtimeSendRequest.aspx.vb" Inherits="EDIRealtimeSendRequest" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpSendRequest" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptManager ID="rsmSendRequest" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadScriptBlock ID="rsbSendRequest" runat="server">
                <script type="text/javascript">

</script>
            </telerik:RadScriptBlock>
            <table id="tblSendRequst" runat="server">
                <tr>
                    <td colspan="3">
                        <asp:Label ID="lblBatch" runat="server" Text="Batch"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadTextBox ID="rtbSendBatchId" runat="server" Width="50px">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <telerik:RadButton ID="rbSendBatchId" runat="server" Text="Send Realtime BatchID">
                        </telerik:RadButton>
                    </td>
                    <td></td>
                </tr>
                <tr>
                    <td colspan="3">
                        <asp:Label ID="lblFile" runat="server" Text="File"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td style="width: 230px" colspan="2">
                        <telerik:RadAsyncUpload ID="ruSendRequest" runat="server" Width="220px">
                        </telerik:RadAsyncUpload>
                    </td>
                    <td style="vertical-align: bottom; padding-bottom: 8px">
                        <telerik:RadButton ID="rbSendRealTime" runat="server" Text="Send Realtime XML File">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td colspan="3">
                        <asp:Label ID="lblResponse" runat="server"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td colspan="3">
                        <asp:Label ID="lblStatus" runat="server" ForeColor="Red"></asp:Label>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
