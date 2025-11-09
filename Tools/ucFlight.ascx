<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucFlight.ascx.vb" Inherits="Tools_ucFlight" %>
<style type="text/css">
    .FlightPart {
        font-size: 20px !important;
    }
</style>
<div id="divFlightInfo" runat="server">
    <table>
        <tr align="center">
            <td style="width: 75px" runat="server"></td>
            <td>
                <table runat="server" cellpadding="0" cellspacing="0">
                    <tr align="center">
                        <td colspan="3" style="padding-bottom: 10px">
                            <asp:Label ID="lblFront" runat="server" Text="Front" CssClass="FlightPart"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td id="tdOutTblLeft" runat="server" style="vertical-align:top;"></td>
                        <td id="tdInsTbls" runat="server" style="border-left: solid; border-right: solid;vertical-align:top;"></td>
                        <td id="tdOutTblRight" runat="server" style="vertical-align:top;"></td>
                    </tr>
                    <tr align="center">
                        <td colspan="3" style="padding-top: 10px">
                            <asp:Label ID="lblTail" runat="server" Text="Back" CssClass="FlightPart" Height="50px"></asp:Label>
                        </td>
                    </tr>
                </table>
            </td>
            <td style="width: 75px" runat="server"></td>
        </tr>        
    </table>
    <asp:HiddenField ID="hfTranSetHdrId" runat="server" />
</div>
