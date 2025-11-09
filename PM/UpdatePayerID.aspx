<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UpdatePayerID.aspx.vb" Inherits="PM_UpdatePayerID" %>

<%@ Register Src="~/Tools/ucSelectStudent.ascx" TagName="SelectStudent" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucInsuranceInfo.ascx" TagName="InsuranceInfo" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchInsuranceCarrier.ascx" TagName="SearchCarrier"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmUpdatePayerID" runat="server">
    <telerik:RadScriptManager ID="rsmUpdatepayerid" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpUpdatePayerID" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramUpdatePayerID" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divUpdatePayerID">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divUpdatePayerID" LoadingPanelID="ralpUpdatePayerID" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgInsSearchResults">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgInsSearchResults" LoadingPanelID="ralpUpdatePayerID" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
          <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblBillOption">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblBillOption" LoadingPanelID="ralpUpdatePayerID" />
                        <telerik:AjaxUpdatedControl ControlID="lblError" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbUpdatePayerId" runat="server">
        <script type="text/javascript">

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                    args.set_cancel(true);
                }
            }



            function PreventBackSpaceTemp(sender, e) {

                if (sender.readOnly) {
                    var evt = e || window.event;
                    if (evt) {
                        var keyCode = evt.charCode || evt.keyCode;
                        if (keyCode === 8) {
                            if (evt.preventDefault) {
                                evt.preventDefault();
                            } else {
                                evt.returnValue = false;
                            }
                        }
                    }
                }
            }

                 window.onresize = function () {
                     rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance"), '');
            }



            function pageLoad() {

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }


            function ibSearchStudent_OnClientClick(sender) {

                ucSelectStudents("");
                return false;

            }
            function ucSelStudentWindowClose() {
            }

            function ucSelectedStudentDetails(SelStuID) {
                document.getElementById("<%= hfSelStuID.ClientID %>").value = SelStuID;
                document.getElementById("<%= btnSelStudent.ClientID %>").click();


            }


            function rpbStudents_OnClientItemCollapse(sender, args) {
                if (document.getElementById("<%= hfSelStuID.ClientID %>").value != "")
                    args.get_item().set_text("Student - " + $find("<%= rtbStudentID.ClientID %>").get_value() + " / " + $find("<%= rtbLastName.ClientID %>").get_value() + "," + $find("<%= rtbFirstName.ClientID %>").get_value());
            }


            function OnRequestStart(sender, args) {
                if ((args.get_eventTarget().indexOf("lnkBackImg") >= 0)
                        || (args.get_eventTarget().indexOf("lnkFrontImg") >= 0)
                        )
                    args.set_enableAjax(false);
                IsAjax = true;
            }

        </script>
    </telerik:RadScriptBlock>
    <asp:HiddenField ID="hfGRPID" runat="server" />
    <div id="divUpdatePayerID" runat="server">
        <table id="tblUpdatePayerID" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadPanelBar ID="rpbStudents" runat="server" Width="100%" OnClientItemCollapse="rpbStudents_OnClientItemCollapse">
                        <Items>
                            <telerik:RadPanelItem Text="Student" Value="0" Font-Bold="true" Expanded="true">
                                <ContentTemplate>
                                    <table id="tblStudInfn" runat="server" width="100%">
                                        <tr>
                                            <td valign="top" style="width: 30px">
                                                <asp:ImageButton ID="ibSearchStudent" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                    OnClientClick="return ibSearchStudent_OnClientClick(this)" Width="18px" Height="18px" />
                                                &nbsp;
                                            </td>
                                            <td valign="top" style="width:75px">
                                                <asp:Label ID="lblStudent" runat="server" Text="Student Id"></asp:Label>
                                            </td>
                                            <td valign="top"  style="width: 180px">
                                                <telerik:RadTextBox ID="rtbStudentID" runat="server"  ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td valign="top" style="width: 70px">
                                                <asp:Label ID="lblLastName" runat="server" Text="Last Name"></asp:Label>
                                            </td>
                                            <td style="width: 190px">
                                                <telerik:RadTextBox ID="rtbLastName" runat="server" MaxLength="40" ReadOnly="true"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td valign="top" style="width: 70px">
                                                <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                                            </td>
                                            <td style="width: 190px">
                                                <telerik:RadTextBox ID="rtbFirstName" runat="server" MaxLength="40" ReadOnly="true"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="width: 40px">
                                                <asp:Label ID="lblDOB" runat="server" Text="DOB"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbDOB" runat="server" Width="100px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbGroupNum" runat="server" MaxLength="10" ReadOnly="true"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td>
                                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                            </td>
                                            <td colspan="5">
                                                <telerik:RadTextBox ID="rtbName" runat="server" MaxLength="40" Width="500px" ReadOnly="true"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                </ContentTemplate>
                            </telerik:RadPanelItem>
                        </Items>
                    </telerik:RadPanelBar>
                </td>
            </tr>
        </table>
        <asp:Label ID="lblErrStuInfo" runat="server"></asp:Label>
        <UC:InsuranceInfo ID="ucInsuranceInfo" runat="server" />
        <asp:HiddenField ID="hfSelStuID" runat="server" />
        <asp:Button ID="btnSelStudent" runat="server" Style="display: none;" />
        <UC:SelectStudent ID="ucSelectStudent" runat="server" />
    </div>
    </form>
</body>
</html>
