<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BillGenerationReport.aspx.vb"
    Inherits="ADS_BillGenerationReports" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmBillGenrationReport" runat="server">
    <div>
        <telerik:RadScriptBlock ID="rsbConInTypes" runat="server">
            <script language="javascript" type="text/javascript">
            
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadScriptManager ID="rsmBillGenrationReport" runat="server">
        </telerik:RadScriptManager>
        <table>
            <tr>
                <td height="30px" valign="middle">
                    <asp:Label ID="Label1" runat="server" Text="Group Num"></asp:Label>
                </td>
                <td width="20px"></td>
                <td>
                    <telerik:RadComboBox ID="rcbGroup" runat="server" DataSourceID="sdsGroups" EmptyMessage="Select"
                        MarkFirstMatch="true" HighlightTemplatedItems="true" AutoPostBack="true" DataTextField="GRP_NUM"
                        DataValueField="GRP_ID">
                    </telerik:RadComboBox>
                    <asp:SqlDataSource ID="sdsGroups" runat="server" ConnectionString="<%$ ConnectionStrings:MyConnStr %>"
                        ProviderName="<%$ ConnectionStrings:MyConnStr.ProviderName %>" SelectCommand="SELECT g.grp_id
                                                , g.name
                                                , g.grp_num
                                            FROM
                                                groups g
                                            WHERE
                                                portal_pkg.group_is_university(g.grp_id) = 'TRUE' ">
                    </asp:SqlDataSource>
                </td>

                <td></td>
                <td>
                    <asp:Label ID="lblGroupName" runat="server" Text="" SkinID="NoBold"></asp:Label>
                </td>
            </tr>
            </table>
            <table>
            <tr>
                <td height="30px" valign="middle">
                    <asp:Label ID="lblFromDate" runat="server" Text="Entry From Date"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpFromdate" runat="server">
                    </telerik:RadDatePicker>
                </td>
                <td>
                    <asp:Label ID="lblToDate" runat="server" Text="To"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdptodate" runat="server">
                    </telerik:RadDatePicker>
                </td>
            </tr>
        </table>

        <table>
        <tr>
        <td align="right" height="30px" valign="middle" width="500px">
        <telerik:RadButton ID="rtbReport" runat="server" Text="Generate Report"></telerik:RadButton>
        </td>
        </tr>
        </table>
    </div>
    </form>
</body>
</html>
