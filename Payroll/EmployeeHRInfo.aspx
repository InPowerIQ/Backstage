<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EmployeeHRInfo.aspx.vb"
    Inherits="Payroll_EmployeeHRInfo" %>

<%@ Register Src="~/Tools/Payroll/ucPayEmpHRInfo.ascx" TagName="ucPayEmpHRInfo" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmEmpHR" runat="server">
    <telerik:RadScriptManager ID="rsmEMPHRInfo" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpEMPHRInfo" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramEMPHRInfo" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEMPMain">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEMPMain" LoadingPanelID="ralpEMPHRInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEducation">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEducation" LoadingPanelID="ralpEMPHRInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblSkills">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblSkills" LoadingPanelID="ralpEMPHRInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblTrainings">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblTrainings" LoadingPanelID="ralpEMPHRInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEmpReviews">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEmpReviews" LoadingPanelID="ralpEMPHRInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblProperties">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblProperties" LoadingPanelID="ralpEMPHRInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEmpEvents">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEmpEvents" LoadingPanelID="ralpEMPHRInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblTests">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblTests" LoadingPanelID="ralpEMPHRInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblucEMPMain">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblucEMPMain" LoadingPanelID="ralpEMPHRInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpEMPHRInfo" />
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbEMPHR" runat="server">
            <script type="text/javascript" language="javascript">
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";

                }

                function imgEmpAttachment_OnClientClick(EmpPayInfoID) {

                    document.getElementById("<%=ucClientAttachments.ClientID %>_hfCurrentContextAttchmtId").value = "EMP_PAY_INFO_ID";
                    document.getElementById("<%=ucClientAttachments.ClientID %>_hfEmpPayInfoId").value = EmpPayInfoID;
                    document.getElementById("<%=ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                }                 
            </script>
        </telerik:RadScriptBlock>
        <table id="tblEMPMain" runat="server" width="100%">
            <tr>
                <td>
                    <UC:ucPayEmpHRInfo ID="PayEmpHRInfo" runat="server" />
                </td>
            </tr>
        </table>
        <div id="divAttach" runat="server">
            <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
        </div>
    </div>
    </form>
</body>
</html>
