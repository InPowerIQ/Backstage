<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimsEntry.aspx.vb" Inherits="Claims_ClaimsEntry" %>

<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClaimsEntry.ascx" TagPrefix="UC" TagName="ucClaimsEntry" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
      <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        #rgClaimLineRefund .rgBatchCurrent
        {
            vertical-align: top !important;
        }
        #rgClaimLines .rgBatchCurrent
        {
            vertical-align: top !important;
        }
    </style>
</head>
<body onload="ClaimsEntry_onload()">
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmClaimEntry" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpClaimsEntry" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramClaimsEntry" runat="server">
        <ClientEvents OnRequestStart="onRequestStart" />
         <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpClaimsEntry" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblClaimsEntry">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblClaimsEntry" LoadingPanelID="ralpClaimsEntry" />
                    <telerik:AjaxUpdatedControl ControlID="tblComments" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblProcessPreEx">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblProcessPreEx" LoadingPanelID="ralpClaimsEntry" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblCommentsWind">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblCommentsWind" LoadingPanelID="ralpClaimsEntry" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblClaimDTL">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblClaimDTL" LoadingPanelID="ralpClaimsEntry" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="btnNotes">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblClaimsEntry" LoadingPanelID="ralpClaimsEntry" />
                    <telerik:AjaxUpdatedControl ControlID="divNotes" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblUpdateNotes">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblUpdateNotes" LoadingPanelID="ralpClaimsEntry" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
                <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="imgStuInsurance">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblEligibility"/>
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>  
         <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="imgNotes">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblClaimsEntry" LoadingPanelID="ralpClaimsEntry"/>
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>         
         </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbClaimsMain" runat="server">
        <script type="text/javascript">
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                if (document.getElementById("<%= ucClaimsEntry.ClientID %>" + "_hfInsertMode").value == "INSERT") {
                    var rgAuditInfoGrid = $find("<%= ucClaimsEntry.ClientID %>" + "_rgAuditInfo");
                    document.getElementById("<%= ucClaimsEntry.ClientID %>" + "_hfInsertMode").value = "";
                    rgAuditInfoGrid.get_batchEditingManager().addNewRecord(rgAuditInfoGrid.get_masterTableView());
                    document.getElementById("<%= ucClaimsEntry.ClientID %>" + "_hfClmAdtHdrID").value = "";
                }
                var rtbAddress = $find("<%= ucClaimsEntry.ClientID %>" + "_rtbAddress");
                rtbAddress._textBoxElement.title = rtbAddress.get_value();

            }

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

            // For Attchment click view window
            function imgbtnAttach_OnClientClick() {
                var planPrtID = $find("<%= ucClaimsEntry.ClientID %>" + "_rgClaimLines").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_prt_id");
                var patientPtyID = document.getElementById("<%= ucClaimsEntry.ClientID %>" + "_hfPatientPtyID").value;
                var clmHdrID = document.getElementById("<%= ucClaimsEntry.ClientID %>" + "_hfClmHdrId").value;
                document.getElementById("<%= ucClientAttachment.ClientID %>" + "_hfCurrentContextAttchmtId").value = "CLM_HDR_ID";
                document.getElementById("<%= ucClientAttachment.ClientID %>" + "_hfPtyId").value = patientPtyID;
                document.getElementById("<%= ucClientAttachment.ClientID %>" + "_hfClmHdrId").value = clmHdrID;
                document.getElementById("<%= ucClientAttachment.ClientID %>" + "_hfShowHierarchy").value = "Y";
                PageMethods.GetAttachmentId(planPrtID, GetAttachmentIdSuccess, GetAttachmentIdFailure)
                function GetAttachmentIdSuccess(result) {
                    if (result.length > 0) {
                        var ClaimLineAttach = result.split("|");
                        document.getElementById("<%= ucClientAttachment.ClientID %>" + "_hfGrpId").value = ClaimLineAttach[0];
                        document.getElementById("<%= ucClientAttachment.ClientID %>" + "_hfPlnId").value = ClaimLineAttach[1];
                        $find("<%= ucClientAttachment.ClientID %>_rwAttachment").show();
                        GetBindAttachments();
                    }
                }
                function GetAttachmentIdFailure(result) {
                    alert(result.get_message());
                }
                return false;
            }

            function imgAuditAttach_OnClientClick(sender) {

                    var clmHdrID = document.getElementById("<%= ucClaimsEntry.ClientID %>" + "_hfClmHdrId").value;
                    if (clmHdrID != "") {
                        $find("<%= ralpClaimsEntry.ClientID %>").show("<%= ucClaimsEntry.ClientID %>" + "_tblClaimsEntry");
                        PageMethods.GetPlanID(clmHdrID, GetPlanIDSuccess, GetPlanIDFailure)
                        function GetPlanIDSuccess(result) {
                        var result = result.split(",");
                        if (result[0] != "ERROR") {
                            document.getElementById("<%= ucClientAttachment.ClientID %>" + "_hfCurrentContextAttchmtId").value = "CLM_HDR_ID";
                            document.getElementById("<%= ucClientAttachment.ClientID %>" + "_hfPtyId").value = document.getElementById("<%= ucClaimsEntry.ClientID %>" + "_hfPatientPtyID").value;
                            document.getElementById("<%= ucClientAttachment.ClientID %>" + "_hfClmHdrId").value = clmHdrID;
                            document.getElementById("<%= ucClientAttachment.ClientID %>" + "_hfGrpId").value = document.getElementById("<%= ucClaimsEntry.ClientID %>" + "_hfGrpId").value;
                            document.getElementById("<%= ucClientAttachment.ClientID %>" + "_hfPlnId").value = result;
                            $find("<%= ucClientAttachment.ClientID %>_rwAttachment").show();
                            GetBindAttachments();
                        }
                        else {
                            alert(result[1]);
                        }
                        $find("<%= ralpClaimsEntry.ClientID %>").hide("<%= ucClaimsEntry.ClientID %>" + "_tblClaimsEntry");    
                     }
                     function GetPlanIDFailure(result) {
                         alert(result.get_message());
                     }
                }
                return false;
            }

            function ClaimsEntry_onload() {
                if (document.getElementById("<%= ucClaimsEntry.ClientID %>" + "_hfClmHdrId").value == "") {
                    $find("<%= ucClaimsEntry.ClientID %>" + "_rtbOtherCoverage").set_visible(false);
                }
                else {
                    var patientPtyID = document.getElementById("<%= ucClaimsEntry.ClientID %>" + "_hfPatientPtyID").value;
                    if (patientPtyID != "") {
                        wsClaims.GetOtherCoverage(patientPtyID, GetOtherCoverageSuccess, GetOtherCoverageFailure);
                    }
                }
            }

            function GetOtherCoverageSuccess(result) {
                if (result == "true") {
                    document.getElementById("<%= ucClaimsEntry.ClientID %>" + "_hfOtherCoverageVisiblity").value = "true";
                    $find("<%= ucClaimsEntry.ClientID %>" + "_rtbOtherCoverage").set_visible(true);
                }
                else if (result == "false") {
                    document.getElementById("<%= ucClaimsEntry.ClientID %>" + "_hfOtherCoverageVisiblity").value = "false";
                    $find("<%= ucClaimsEntry.ClientID %>" + "_rtbOtherCoverage").set_visible(false);
                }
            }

            function GetOtherCoverageFailure(result) {
                alert(result.get_message());
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblClaimEntry" runat="server">
            <tr>
                <td>
                    <UC:ucClaimsEntry ID="ucClaimsEntry" runat="server" />
                    <asp:HiddenField ID="hfDUPClmHdrID" runat="server" />
                     <asp:HiddenField ID="hfAttachRoleCnt" runat="server" />
                 </td>
            </tr>
        </table>
    </div>
    <div id="divAttachment" runat="server">
         <UC:ucClientAttachments ID="ucClientAttachment" runat ="server" />
    </div>
    </form>
</body>
</html>
