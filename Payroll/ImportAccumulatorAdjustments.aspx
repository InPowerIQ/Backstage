<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ImportAccumulatorAdjustments.aspx.vb"
    Inherits="Payroll_ImportAccumulatorAdjustments" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmImportAccumulatorAdjustments" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmImportAccumulatorAdjustments" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpImportAccumulatorAdjustments" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramImportAccumulatorAdjustments" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblImportAccumulatorAdjustments">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblImportAccumulatorAdjustments" LoadingPanelID="ralpImportAccumulatorAdjustments" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbImportAccumulatorAdjustments" runat="server">
            <script type="text/javascript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                // Redirect to WelcomeScreen.aspx
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rbImport_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valImport")) {
                        args.set_cancel(true);
                    }
                    else {
                        var radupload = $find("<%= rsuFileName.ClientID %>");
                        if (radupload.getUploadedFiles().length == 0) {
                            alert("Please select a File");
                            args.set_cancel(true);
                        }
                    }
                }               

            </script>
        </telerik:RadScriptBlock>
        <table id="tblImportAccumulatorAdjustments" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="width: 100px">
                                <asp:Label ID="lblCheckDate" runat="server" Text="Check Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpCheckdate" runat="server" Width="110px" MinDate="01-01-1800"
                                    MaxDate="01-01-3000">
                                    <DateInput ID="didate" runat="server" TabIndex="1" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblMandCheckdate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvCheckdate" runat="server" ControlToValidate="rdpCheckdate"
                                    Display="Dynamic" ErrorMessage="Please enter Check Date" ForeColor="Red" ValidationGroup="valImport">
                                </asp:RequiredFieldValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top" style="width: 100px">
                                <asp:Label ID="lblComments" runat="server" Text="Comments"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbComments" runat="server" TabIndex="2" Width="300px" MaxLength="240"
                                    TextMode="MultiLine" Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblMandComments" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvComments" runat="server" ControlToValidate="rtbComments"
                                    Display="Dynamic" ErrorMessage="Please enter Comments" ForeColor="Red" ValidationGroup="valImport">
                                </asp:RequiredFieldValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top" style="width: 100px">
                                <asp:Label ID="lblFileName" runat="server" Text="Filename"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadAsyncUpload ID="rsuFileName" runat="server" MaxFileInputsCount="1" TabIndex="3"
                                    Width="230px">
                                </telerik:RadAsyncUpload>
                            </td>
                            <td valign="middle" align="left">
                                <asp:Label ID="lblImportfile" ForeColor="Red" runat="server" Text="Import file must be in Text-Tab-Delimited format"></asp:Label>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td style="width: 100px">
                                <telerik:RadButton ID="rbImport" runat="server" Text="Import" ValidationGroup="valImport"
                                    OnClientClicking="rbImport_OnClientClicking" TabIndex="4">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
