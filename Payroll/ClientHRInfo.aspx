<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClientHRInfo.aspx.vb" Inherits="Payroll_ClientHRInfo" %>

<%@ Register Src="~/Tools/Payroll/ucPayrollGroups.ascx" TagName="ucPayrollGroups"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/Payroll/ucCbPayrollGroups.ascx" TagName="ucCbPayrollGroups"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/Payroll/ucCbPayrollLegalGroups.ascx" TagName="ucCbPayrollLegal"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmClientHR" runat="server">
    <telerik:RadScriptManager ID="rsmClientHRInfo" runat="server" EnablePageMethods="true">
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
        <telerik:RadAjaxLoadingPanel ID="lpClientHRinfo" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramClientHRinfo" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblClientHRInfo">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblClientHRInfo" LoadingPanelID="lpClientHRinfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblTraining">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblTraining" LoadingPanelID="lpClientHRinfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblReview">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblReview" LoadingPanelID="lpClientHRinfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblVirtual">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblVirtual" LoadingPanelID="lpClientHRinfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblExitQues">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblExitQues" LoadingPanelID="lpClientHRinfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblRevQues">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblRevQues" LoadingPanelID="lpClientHRinfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEvents">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEvents" LoadingPanelID="lpClientHRinfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbClientHR" runat="server">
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

                var SelectedIndex;
                var ExQuesSelIndex;
                var RevQuesSelIndex;
                var AllowTraSelect = "Y";
                var AllowExQuesSelect = "Y";
                var AllowRevQuesSelect = "Y";
                var rgExQuestiScrollPos;
                var rgExQuestScrollPos;
                var rgRevQuestScrollPos;

                function imgbtnFind_OnClientClick(sender) {
                    ucPaySearchGroup("N");
                    return false;
                }

                function rcbPayrollLegal_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%=hfClientGrpId.ClientID %>").value = sender.get_value();
                        document.getElementById("<%=hfGrpId.ClientID %>").value = args.get_item().get_attributes().getAttribute("grp_id");
                        var cblegalName = sender.get_selectedItem().get_attributes().getAttribute("name");
                        document.getElementById("<%= hfGrpLegal.ClientID %>").value = cblegalName;
                    }
                }

                function ucPayGroupResult(GrpID, Client_pay_info_id, GrpNum, LeaglName, GrpName) {
                    document.getElementById("<%= hfClientGrpId.ClientID %>").value = Client_pay_info_id
                    document.getElementById("<%= hfGrpId.ClientID %>").value = GrpID
                    $find("<%=ucCbPayrollLegal.ClientID %>" + "_rcbPayrollGroups").set_text(GrpNum);
                    if (LeaglName != null) {
                        document.getElementById("<%= hfGrpLegal.ClientID %>").value = LeaglName
                    }
                    else {
                        document.getElementById("<%= hfGrpLegal.ClientID %>").value = GrpName
                    }                    
                    document.getElementById("<%= btnRebind.ClientID %>").click();
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbJobCat_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbJobCat", "lblInsDesc")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblCateDesc").innerHTML;
                    }
                }

                function rcbJobCat_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById(sender.get_id().replace("rcbJobCat", "lblInsDesc")).innerHTML = "";
                    }
                }

                function Training_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (sender.get_id() == "rgTraining") {
                        if (130 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "120px";
                        }
                        if ($find("rgTraining").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgTraining").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    if (sender.get_id() == "rgMandatory") {
                        if (130 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "130px";
                        }
                        if ($find("rgMandatory").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgMandatory").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgReview_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (sender.get_id() == "rgReview") {
                        if (300 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "300px";
                        }
                        if ($find("rgReview").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgReview").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgVirtual_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (sender.get_id() == "rgVirtual") {
                        if (300 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "300px";
                        }
                        if ($find("rgVirtual").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgVirtual").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgTraining_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgTraining_OnRowSelecting(sender, args) {
                    var rgMandatory = $find("<%=rgMandatory.ClientID %>");
                    if (AllowTraSelect == "Y") {
                        if ((rgMandatory.get_editItems().length > 0) || (rgMandatory.get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowTraSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowTraSelect = "Y";
                        }
                    }
                }

                function Training_OnCommand(sender, args) {
                    var rgMandatory = $find("<%=rgMandatory.ClientID %>");
                    var rgTraining = $find("<%=rgTraining.ClientID %>");
                    if (args.get_commandName() == "Edit") {
                        if (sender.get_id() == "rgMandatory") {
                            if ((rgTraining.get_masterTableView().get_insertItem() != null)) {
                                alert("Please save or cancel changes");
                                args.set_cancel(true);
                            }
                        }
                    }
                    if (sender.get_id() == "rgTraining") {
                        if (args.get_commandName() == "PerformInsert") {
                            if (!Page_ClientValidate("vgTraining")) {
                                args.set_cancel(true);
                            }
                        }

                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }
                    }
                    if (sender.get_id() == "rgMandatory") {
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgMandatoryGroups")) {
                                args.set_cancel(true);
                            }
                        }

                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }
                    }
                }

                function TraAddNewRecordButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                        alert("Please select a group.");
                        return false;
                    }
                    if (document.getElementById("<%= hfTraining.ClientID%>").value == "Training") {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    if (document.getElementById("<%= hfTraining.ClientID%>").value == "Mandatory") {
                        alert("Please save or cancel changes");
                        return false;
                    }
                }

                function TraInitInsertButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                        alert("Please select a group.");
                        return false;
                    }
                    if (document.getElementById("<%= hfTraining.ClientID%>").value == "Training") {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    if (document.getElementById("<%= hfTraining.ClientID%>").value == "Mandatory") {
                        alert("Please save or cancel changes");
                        return false;
                    }
                }

                function rgReview_OnCommand(sender, args) {
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgReview")) {
                            args.set_cancel(true);
                        }
                    }
                   
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function RevAddNewRecordButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                        alert("Please select a group.");
                        return false;
                    }
                }

                function RevInitInsertButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                        alert("Please select a group.");
                        return false;
                    }
                }

                function rgVirtual_OnCommand(sender, args) {
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgVirtual")) {
                            args.set_cancel(true);
                        }
                        else if ($telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbAttTypes").get_value() == "") {
                            alert("Please select Doc Type")
                            args.set_cancel(true);
                        }
                    }

                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function VirAddNewRecordButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                        alert("Please select a group.");
                        return false;
                    }
                }

                function VirInitInsertButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                        alert("Please select a group.");
                        return false;
                    }
                }

                function rcbExQuestionnaire_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("questCode"));
                        }
                    }
                }

                function ExitQuestions_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (sender.get_id() == "rgExitQuestionnaires") {

                        if (130 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "130px";
                        }
                        scrollArea.scrollTop = rgExQuestiScrollPos;
                    }
                    if (sender.get_id() == "rgExitQuestions") {

                        if (130 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "130px";
                        }
                        scrollArea.scrollTop = rgExQuestScrollPos;
                    }
                    if (sender.get_id() == "rgExitPotAns") {

                        if (130 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "130px";
                        }
                    }
                }

                function rgExitQuestionnaires_OnScroll(sender, args) {
                    rgExQuestiScrollPos = args.scrollTop;
                }

                function rgExitQuestions_OnScroll(sender, args) {
                    rgExQuestScrollPos = args.scrollTop;
                }

                function ExQuestions_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        ExQuesSelIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function ExQuest_OnRowSelecting(sender, args) {
                    var rgExQuestionnaires = $find("<%= rgExitQuestionnaires.ClientID%>");
                    var rgExQuestions = $find("<%=rgExitQuestions.ClientID %>");
                    var rgExPotAns = $find("<%= rgExitPotAns.ClientID%>");
                    if (AllowExQuesSelect == "Y") {
                        if ((rgExQuestionnaires.get_editItems().length > 0) || (rgExQuestionnaires.get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowExQuesSelect = "N";
                            sender.get_masterTableView().get_dataItems()[ExQuesSelIndex].set_selected(true);
                            AllowExQuesSelect = "Y";
                        }
                        if ((rgExQuestions.get_editItems().length > 0) || (rgExQuestions.get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowExQuesSelect = "N";
                            sender.get_masterTableView().get_dataItems()[ExQuesSelIndex].set_selected(true);
                            AllowExQuesSelect = "Y";
                        }
                        if ((rgExPotAns.get_editItems().length > 0) || (rgExPotAns.get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowExQuesSelect = "N";
                            sender.get_masterTableView().get_dataItems()[ExQuesSelIndex].set_selected(true);
                            AllowExQuesSelect = "Y";
                        }
                    }
                }

                function ExQuestionnairesAddNewRecordButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                        alert("Please select a group.");
                        return false;
                    }
                    if (document.getElementById("<%= hfClientGrpId.ClientID %>").value == "") {
                        alert("Group doesn't have payroll services.");
                        return false;
                    }
                    if (document.getElementById("<%= hfExQuestions.ClientID%>").value == "YES") {
                        alert("Please save or cancel changes");
                        return false;
                    }
                }

                function ExQuestionsAddNewRecordButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfExQuestions.ClientID%>").value == "YES") {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    if ($find("<%= rgExitQuestionnaires.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please add a Questionnaire.");
                        return false;
                    }
                }

                function ExPotAnsAddNewRecordButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfExQuestions.ClientID%>").value == "YES") {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    if ($find("<%=rgExitQuestions.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please add a Question.");
                        return false;
                    }
                }

                function rgExitQuestionnnaires_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfExQuestions.ClientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgExitQuestionnaires")) {
                            args.set_cancel(true);
                        }
                    }

                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function rgExitQuestion_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfExQuestions.ClientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgExitQuestions")) {
                            args.set_cancel(true);
                        }
                    }

                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function rgExitPotAns_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfExQuestions.ClientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgExitPotAns")) {
                            args.set_cancel(true);
                        }
                    }

                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function rcbCopyRevQuest_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("revquestCode"));
                        }
                    }
                }

                function RevQues_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        RevQuesSelIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function RevQues_OnRowSelecting(sender, args) {
                    var rgRevQuestionnaires = $find("<%= rgRevQuestionnaires.ClientID%>");
                    var rgRevQuestions = $find("<%=rgRevQuestions.ClientID %>");
                    var rgRevPosAns = $find("<%= rgRevPosAns.ClientID%>");
                    if (AllowRevQuesSelect == "Y") {
                        if ((rgRevQuestionnaires.get_editItems().length > 0) || (rgRevQuestionnaires.get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRevQuesSelect = "N";
                            sender.get_masterTableView().get_dataItems()[RevQuesSelIndex].set_selected(true);
                            AllowRevQuesSelect = "Y";
                        }
                        if ((rgRevQuestions.get_editItems().length > 0) || (rgRevQuestions.get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRevQuesSelect = "N";
                            sender.get_masterTableView().get_dataItems()[RevQuesSelIndex].set_selected(true);
                            AllowRevQuesSelect = "Y";
                        }
                        if ((rgRevPosAns.get_editItems().length > 0) || (rgRevPosAns.get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRevQuesSelect = "N";
                            sender.get_masterTableView().get_dataItems()[RevQuesSelIndex].set_selected(true);
                            AllowRevQuesSelect = "Y";
                        }
                    }
                }


                function ReviewQuestions_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (sender.get_id() == "rgRevQuestionnaires") {

                        if (130 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "130px";
                        }
                        scrollArea.scrollTop = rgExQuestiScrollPos;
                    }
                    if (sender.get_id() == "rgRevQuestions") {

                        if (130 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "130px";
                        }
                        scrollArea.scrollTop = rgExQuestScrollPos;
                    }
                    if (sender.get_id() == "rgRevPosAns") {

                        if (130 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "130px";
                        }
                    }
                }

                function rgRevQuestionnaires_OnScroll(sender, args) {
                    rgExQuestiScrollPos = args.scrollTop;
                }

                function rgRevQuestions_OnScroll(sender, args) {
                    rgRevQuestScrollPos = args.scrollTop;
                }

                function rgRevQuestionnaires_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfRevQuestions.ClientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgRevQuestionnaires")) {
                            args.set_cancel(true);
                        }
                    }

                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function rgRevQuestions_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfRevQuestions.ClientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgRevQuestions")) {
                            args.set_cancel(true);
                        }
                    }

                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function rgRevPosAns_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfRevQuestions.ClientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgRevPosAns")) {
                            args.set_cancel(true);
                        }
                    }

                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function RevQuestionnairesAddNewRecordButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                        alert("Please select a group.");
                        return false;
                    }
                    if (document.getElementById("<%= hfClientGrpId.ClientID %>").value == "") {
                        alert("Group doesn't have payroll services.");
                        return false;
                    }
                    if (document.getElementById("<%= hfRevQuestions.ClientID%>").value == "YES") {
                        alert("Please save or cancel changes");
                        return false;
                    }
                }

                function RevQuestionsAddNewRecordButton_OnClientClick(sender, args) {
                    var rgRevQuestionnaires = $find("<%= rgRevQuestionnaires.ClientID%>");
                    if (document.getElementById("<%= hfRevQuestions.ClientID%>").value == "YES") {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    if (rgRevQuestionnaires.get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please add a Review Questionnaire.");
                        return false;
                    }
                }

                function RevPosAddNewRecordButton_OnClientClick(sender, args) {
                    var rgRevQuestions = $find("<%=rgRevQuestions.ClientID %>");
                    if (document.getElementById("<%= hfRevQuestions.ClientID%>").value == "YES") {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    if (rgRevQuestions.get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please add a Review Question.");
                        return false;
                    }
                }

                function rcbExQuestPayrollGroups_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var cbgrpName = sender.get_selectedItem().get_attributes().getAttribute("name");
                        $find("<%= rtbcbGrpName.ClientID %>").set_value(cbgrpName);
                        $find("<%= rcbExQuestionnaire.ClientID %>").clearSelection();
                        $find("<%= rcbExQuestionnaire.ClientID %>").get_items().clear();
                        $find("<%= rtbCopyExQuesText.ClientID %>").set_value("");
                    }
                }

                function rcbExQuestPayrollGroups_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbcbGrpName.ClientID %>").set_value("");
                        $find("<%= rcbExQuestionnaire.ClientID %>").clearSelection();
                        $find("<%= rcbExQuestionnaire.ClientID %>").get_items().clear();
                        $find("<%= rtbCopyExQuesText.ClientID %>").set_value("");
                    }
                }

                function rcbRevPayrollGroups_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var cbgrpName = sender.get_selectedItem().get_attributes().getAttribute("name");
                        $find("<%= rtbRevGrpName.ClientID %>").set_value(cbgrpName);
                        $find("<%= rcbCopyRevQuest.ClientID %>").clearSelection();
                        $find("<%= rcbCopyRevQuest.ClientID %>").get_items().clear();
                        $find("<%= rtbRevQuestionnaire.ClientID %>").set_value("");
                    }
                }
                
                function rcbRevPayrollGroups_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbRevGrpName.ClientID %>").set_value("");
                        $find("<%= rcbCopyRevQuest.ClientID %>").clearSelection();
                        $find("<%= rcbCopyRevQuest.ClientID %>").get_items().clear();
                        $find("<%= rtbRevQuestionnaire.ClientID %>").set_value("");
                    }
                }
                               
                function rcbExQuestionnaire_OnClientItemsRequesting(sender, args) {
                    var clientPayInfoID = $find("<%= ucCbPayrollGroups.ClientID %>" + "_rcbPayrollGroups").get_value();
                    args.get_context()["clientPayInfoID"] = clientPayInfoID;
                    args.get_context()["matchStr"] = sender.get_text();

                }

                function rcbExQuestionnaire_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var quesText = sender.get_selectedItem().get_attributes().getAttribute("questName");
                        $find("<%= rtbCopyExQuesText.ClientID %>").set_value(quesText);
                    }
                }

                function rcbExQuestionnaire_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbCopyExQuesText.ClientID %>").set_value("");
                    }
                }

                function rcbCopyRevQuest_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var revQuesText = sender.get_selectedItem().get_attributes().getAttribute("revname").toString().toUpperCase();
                        $find("<%= rtbRevQuestionnaire.ClientID %>").set_value(revQuesText);
                    }
                }

                function rcbCopyRevQuest_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbRevQuestionnaire.ClientID %>").set_value("");
                    }
                }

                function rcbCopyRevQuest_OnClientItemsRequesting(sender, args) {
                    var clientPayInfoID = $find("<%= ucCbPayrollGroups1.ClientID %>" + "_rcbPayrollGroups").get_value();
                    args.get_context()["clientPayInfoID"] = clientPayInfoID;
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rbCopyExQues_OnClientClicking(sender, args) {
                    var payClientInfoId;
                    if (document.getElementById("<%= hfClientGrpId.ClientID %>").value != "") {
                        payClientInfoId = document.getElementById("<%= hfClientGrpId.ClientID %>").value
                    }
                    else {
                        payClientInfoId = "";
                    }
                    var CopyCliPayInfoID = $find("<%= ucCbPayrollGroups.ClientID %>" + "_rcbPayrollGroups").get_value();
                    var ExitQuestionnaireID = $find("<%=rcbExQuestionnaire.ClientID %>").get_value();
                    if (payClientInfoId == "") {
                        alert("Please select a group to copy the questionnaire to");
                        return false;
                    }
                    else if (CopyCliPayInfoID == "") {
                        alert("Please select a group to copy questionnaire from");
                        return false;
                    }
                    else if (ExitQuestionnaireID == "") {
                        alert("Please select a questionnaire to copy from");
                        return false;
                    }
                    else if ((CopyCliPayInfoID != "") && (ExitQuestionnaireID != "")) {
                        PageMethods.ExitQuesCount(CopyCliPayInfoID, ExitQuestionnaireID, ExitQuesCountSuccess, ExitQuesCountFailure)
                        function ExitQuesCountSuccess(ExtResult) {
                            if (ExtResult == 0) {
                                alert("The group and the questionnaire do not match");
                                return false;
                            }
                            else if (ExtResult > 0) {
                                PageMethods.CopyExitQues(ExitQuestionnaireID, payClientInfoId, ExitQuesSuccess, ExitQuesFailure)
                                function ExitQuesSuccess(ErrorMsg) {
                                    if (ErrorMsg == "SUCCESS") {
                                        alert("Questionnaire has been copied.");
                                        $find("<%= ucCbPayrollGroups.ClientID %>" + "_rcbPayrollGroups").set_text("");
                                        $find("<%= ucCbPayrollGroups.ClientID %>" + "_rcbPayrollGroups").set_value("");
                                        $find("<%=rcbExQuestionnaire.ClientID %>").set_text("");
                                        $find("<%=rcbExQuestionnaire.ClientID %>").set_value("");
                                        $find("<%=rtbcbGrpName.ClientID %>").set_value("");
                                        $find("<%=rtbCopyExQuesText.ClientID %>").set_value("");
                                    }
                                    else {
                                        alert(ErrMsg);
                                    }
                                }
                                function ExitQuesFailure(ErrorMsg) {
                                    alert(ErrorMsg);
                                }
                            }
                        }
                        function ExitQuesCountFailure(ExtResult) {
                            alert(Result.get_message());
                        }
                    }
                }

                function rbRevQuestCopy_OnClientClicking(sender, args) {
                    var payClientInfoId;
                    if (document.getElementById("<%= hfClientGrpId.ClientID %>").value != "") {
                        payClientInfoId = document.getElementById("<%= hfClientGrpId.ClientID %>").value
                    }
                    else {
                        payClientInfoId = "";
                    }

                    var CopyCliPayInfoID = $find("<%= ucCbPayrollGroups1.ClientID %>" + "_rcbPayrollGroups").get_value();
                    var RevQuestionnaireID = $find("<%=rcbCopyRevQuest.ClientID %>").get_value();
                    if (payClientInfoId == "") {
                        alert("Please select a group to copy the questionnaire to");
                        return false;
                    }
                    else if (CopyCliPayInfoID == "") {
                        alert("Please select a group to copy questionnaire from");
                        return false;
                    }
                    else if (RevQuestionnaireID == "") {
                        alert("Please select a questionnaire to copy from");
                        return false;
                    }
                    else if ((CopyCliPayInfoID != "") && (RevQuestionnaireID != "")) {
                        PageMethods.RevQuesCount(CopyCliPayInfoID, RevQuestionnaireID, RevQuesCountSuccess, RevQuesCountFailure)

                        function RevQuesCountSuccess(Result) {
                            if (Result == 0) {
                                alert("The group and the questionnaire do not match");
                                return false;
                            }
                            else if (Result > 0) {
                                PageMethods.CopyReviewQuest(RevQuestionnaireID, payClientInfoId, CopyReviewQuestSuccess, CopyReviewQuestFailure)
                                function CopyReviewQuestSuccess(ErrMsg) {
                                    if (ErrMsg == "SUCCESS") {
                                        alert("Questionnaire has been copied.");
                                        $find("<%= ucCbPayrollGroups1.ClientID %>" + "_rcbPayrollGroups").set_value("");
                                        $find("<%= ucCbPayrollGroups1.ClientID %>" + "_rcbPayrollGroups").set_text("");
                                        $find("<%=rcbCopyRevQuest.ClientID %>").set_value("");
                                        $find("<%=rcbCopyRevQuest.ClientID %>").set_text("");
                                        $find("<%=rtbRevGrpName.ClientID %>").set_value("");
                                        $find("<%=rtbRevQuestionnaire.ClientID %>").set_value("");
                                    }
                                    else {
                                        alert(ErrMsg);
                                    }
                                }
                                function CopyReviewQuestFailure(Errmsg) {
                                    alert(Errmsg.get_message());
                                }
                            }
                        }
                        function RevQuesCountFailure(Result) {
                            alert(Result.get_message());
                        }
                    }
                }

                function rgEvents_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (sender.get_id() == "rgEvents") {
                        if (130 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "120px";
                        }
                        if ($find("rgEvents").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgEvents").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgEvents_OnCommand(sender, args) {
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgEventTypes")) {
                            args.set_cancel(true);
                        }
                    }

                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function EventsAddNewRecordButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                        alert("Please select a group.");
                        return false;
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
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
                                 
            </script>
        </telerik:RadScriptBlock>
        <table id="tblClientHRInfo" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table id="tbl" runat="server" width="100%">
                        <tr>
                            <td colspan="2">
                                <UC:ucPayrollGroups ID="PayrollGroups" runat="server" />
                                <asp:HiddenField ID="hfClientGrpId" runat="server" />
                                <asp:HiddenField ID="hfGrpId" runat="server" />                                
                                <asp:Button ID="btnRebind" runat="server" Style="display: none" />
                                <asp:HiddenField ID="hfGrpLegal" runat="server" />
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2">                                
                                    <table width="500px">
                                        <tr>
                                            <td align="center" style="width: 220px">
                                                <asp:Label ID="lblHdrNum" runat="server" Text="Group Num"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 280px">
                                                <asp:Label ID="lblHdrName" runat="server" Text="Legal Name"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="500px">
                                        <tr>
                                            <td style="width: 40px">
                                                <asp:ImageButton ID="imgFindbtn" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                    ToolTip="Find" Width="20px" Height="20px" OnClientClick="return imgbtnFind_OnClientClick(this);" />
                                            </td>
                                            <td align="left" style="width: 160px">
                                                <UC:ucCbPayrollLegal ID="ucCbPayrollLegal" runat="server" />
                                            </td>
                                            <td align="left" style="width: 300px">
                                                <asp:Label ID="lblGroupName" runat="server" SkinID="NoBold"></asp:Label>
                                                <telerik:RadTextBox ID="rtbGrpNum" runat="server" ReadOnly="true" Width="280px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>                                
                            </td>
                        </tr>
                    </table>
                    <table id="tblTabs" runat="server" width="100%">
                        <tr>
                            <td>
                                <telerik:RadTabStrip ID="rtsPayClientInfo" runat="server" SelectedIndex="0" Width="100%"
                                    Align="Left" MultiPageID="rmpPayClientInfo" AutoPostBack="true">
                                    <Tabs>
                                        <telerik:RadTab Text="Training" PageViewID="rpvTraining" ToolTip="Training" runat="server">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Review" PageViewID="rpvReview" ToolTip="Review" runat="server">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Virtual File" PageViewID="rpvVirtualFile" ToolTip="Virtual File"
                                            runat="server">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Exit Questions" PageViewID="rpvExitQuestions" ToolTip="Exit Questions"
                                            runat="server">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Review Questions" PageViewID="rpvReviewQuestions" ToolTip="Review Questions"
                                            runat="server">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Events" PageViewID="rpvEvents" ToolTip="Events" runat="server">
                                        </telerik:RadTab>
                                    </Tabs>
                                </telerik:RadTabStrip>
                                <telerik:RadMultiPage ID="rmpPayClientInfo" runat="server" Width="100%" SelectedIndex="0"
                                    RenderSelectedPageOnly="true">
                                    <telerik:RadPageView ID="rpvTraining" runat="server" Width="100%">
                                        <table id="tblTraining" runat="server" width="100%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgTraining" runat="server" Width="70%" GridLines="None" AllowSorting="true"
                                                        AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                        AllowAutomaticDeletes="true" AllowFilteringByColumn="false">
                                                        <ValidationSettings ValidationGroup="vgTraining" />
                                                        <ClientSettings EnablePostBackOnRowClick="true">
                                                            <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="false" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            <ClientEvents OnGridCreated="Training_OnGridCreated" OnRowSelecting="rgTraining_OnRowSelecting"
                                                                OnRowClick="rgTraining_OnRowClick" OnCommand="Training_OnCommand" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                            DataKeyNames="CLI_TRN_CAT_ID" EditMode="InPlace">
                                                            <CommandItemSettings AddNewRecordText="Add Training" RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblTraCmItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px;">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Training" CommandName="InitInsert" OnClientClick="return TraAddNewRecordButton_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return TraInitInsertButton_OnClientClick(this);"
                                                                                CommandName="InitInsert" Text="Add Training" SkinID="NoBold"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="LnkJobClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="LnkJobShowFilter" runat="server" Text="Show Filter" CommandName="Show Filter"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px"
                                                                        Wrap="False" />
                                                                    <ItemStyle Font-Bold="False" HorizontalAlign="Center" VerticalAlign="Top" Width="60px"
                                                                        Wrap="False" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="JOB_TRAINING_CATEGORIES.JOB_TRN_CAT_CODE"
                                                                    DataType="System.String" FilterControlAltText="Filter JOB_TRAINING_CATEGORIES.JOB_TRN_CAT_CODE column"
                                                                    HeaderText="Job Category" SortExpression="JOB_TRAINING_CATEGORIES.JOB_TRN_CAT_CODE"
                                                                    UniqueName="JOB_TRAINING_CATEGORIES.JOB_TRN_CAT_CODE" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblEditCode" runat="server" SkinID="NoBold" Text='<%# Eval("JOB_TRAINING_CATEGORIES.JOB_TRN_CAT_CODE") %>'></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <InsertItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbJobCat" runat="server" DataSourceID="edsJobCategory"
                                                                            DataTextField="JOB_TRN_CAT_CODE" DataValueField="JOB_TRN_CAT_ID" DropDownWidth="500px"
                                                                            Height="300px" Width="80%" SelectedValue='<%# Bind("JOB_TRN_CAT_ID")%>' MarkFirstMatch="true"
                                                                            AllowCustomText="true" HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbJobCat_OnClientSelectedIndexChanged"
                                                                            OnClientDropDownClosed="rcbJobCat_OnClientDropDownClosed" EmptyMessage="Select"
                                                                            TabIndex="1" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true">
                                                                            <HeaderTemplate>
                                                                                <table id="tblhdrTJobCat" runat="server" width="470px">
                                                                                    <tr>
                                                                                        <td style="width: 170px">
                                                                                            <asp:Label ID="lblCatCode" runat="server" Text="Category"></asp:Label>
                                                                                        </td>
                                                                                        <td style="width: 300px">
                                                                                            <asp:Label ID="lblCatDesc" runat="server" Text="Description"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </HeaderTemplate>
                                                                            <ItemTemplate>
                                                                                <table id="tbliteTJobCat" width="470px">
                                                                                    <tr>
                                                                                        <td style="width: 170px">
                                                                                            <asp:Label ID="lblCateCode" runat="server" Text='<%# Eval("JOB_TRN_CAT_CODE") %>'
                                                                                                SkinID="NoBold"></asp:Label>
                                                                                        </td>
                                                                                        <td style="width: 300px">
                                                                                            <asp:Label ID="lblCateDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </ItemTemplate>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblmanrcbJobCat" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvrcbJobCat" runat="server" ControlToValidate="rcbJobCat"
                                                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgTraining" ErrorMessage="Please select Job Category"></asp:RequiredFieldValidator>
                                                                    </InsertItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblJobCat" runat="server" Text='<%# Eval("JOB_TRAINING_CATEGORIES.JOB_TRN_CAT_CODE") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Font-Bold="false"
                                                                        Width="30%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="JOB_TRAINING_CATEGORIES.DESCRIPTION" DataType="System.String"
                                                                    FilterControlAltText="Filter JOB_TRAINING_CATEGORIES.DESCRIPTION column" HeaderText="Description"
                                                                    SortExpression="JOB_TRAINING_CATEGORIES.DESCRIPTION" UniqueName="JOB_TRAINING_CATEGORIES.DESCRIPTION"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblJobDesc" runat="server" Text='<%# Eval("JOB_TRAINING_CATEGORIES.DESCRIPTION") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <InsertItemTemplate>
                                                                        <asp:Label ID="lblInsDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </InsertItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblJobDescription" runat="server" Text='<%# Eval("JOB_TRAINING_CATEGORIES.DESCRIPTION") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50%" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Font-Bold="false"
                                                                        Width="50%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteColumn column"
                                                                    UniqueName="DeleteColumn" ConfirmTextFields="JOB_TRAINING_CATEGORIES.JOB_TRN_CAT_CODE"
                                                                    ConfirmTextFormatString="Are you sure you want to delete the Job Category - {0}?">
                                                                    <HeaderStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                            <EditFormSettings>
                                                                <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                                                </EditColumn>
                                                            </EditFormSettings>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsTraining" runat="server" DefaultContainerName="EntitiesPayrollClientHR"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="CLIENT_TRAINING_CATEGORIES" Include="JOB_TRAINING_CATEGORIES">
                                                        <InsertParameters>
                                                            <asp:ControlParameter ControlID="hfGrpId" Name="GRP_ID" DbType="Int32"
                                                                PropertyName="Value" />
                                                        </InsertParameters>
                                                    </asp:EntityDataSource>
                                                    <asp:EntityDataSource ID="edsJobCategory" runat="server" DefaultContainerName="EntitiesPayrollClientHR"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        OrderBy="it.JOB_TRN_CAT_CODE, it.DESCRIPTION" EntitySetName="JOB_TRAINING_CATEGORIES">
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgMandatory" runat="server" Width="70%" AllowSorting="true"
                                                        DataSourceID="edsMandatory" AllowAutomaticInserts="true"
                                                        AllowAutomaticUpdates="true" AllowAutomaticDeletes="true" AllowFilteringByColumn="false">
                                                        <ValidationSettings ValidationGroup="vgMandatoryGroups" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            <ClientEvents OnGridCreated="Training_OnGridCreated" OnCommand="Training_OnCommand" />
                                                        </ClientSettings>
                                                        <MasterTableView CommandItemDisplay="Top" AllowMultiColumnSorting="true" AutoGenerateColumns="False"
                                                            DataKeyNames="MAND_TRN_ID" DataSourceID="edsMandatory" EditMode="InPlace">
                                                            <CommandItemSettings AddNewRecordText="Add Mandatory Training" RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblManCmItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px;">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Mandatory Training" CommandName="InitInsert" OnClientClick="return TraAddNewRecordButton_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="InitInsertButton" OnClientClick="return TraInitInsertButton_OnClientClick(this);"
                                                                                CommandName="InitInsert" runat="server" Text="Add Mandatory Training" SkinID="NoBold"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="lnkManClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="lnkManShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter EditMantra column"
                                                                    UniqueName="EditMantra" InsertText="Save" UpdateText="Update">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="TRAINING_FREQUENCY" FilterControlAltText="Filter TRAINING_FREQUENCY column"
                                                                    HeaderText="Training Frequency" SortExpression="TRAINING_FREQUENCY" UniqueName="TraFreq"
                                                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbManTraFreq" runat="server" MarkFirstMatch="true" AllowCustomText="true"
                                                                            HighlightTemplatedItems="true" SelectedValue='<%# Bind("TRAINING_FREQUENCY") %>'
                                                                            Width="80%" EmptyMessage="Select" TabIndex="1" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                                                            ChangeTextOnKeyBoardNavigation="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="ANNUAL" Value="ANNUAL" />
                                                                                <telerik:RadComboBoxItem Text="QUARTERLY" Value="QUARTERLY" />
                                                                                <telerik:RadComboBoxItem Text="ONE-TIME" Value="ONE-TIME" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblManrcbManTraFreq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvrcbManTraFreq" runat="server" ForeColor="Red"
                                                                            ControlToValidate="rcbManTraFreq" ErrorMessage="Please select Training Frequency"
                                                                            Display="Dynamic" ValidationGroup="vgMandatoryGroups"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblTraFreq" runat="server" Text='<%# Eval("TRAINING_FREQUENCY") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35%" Font-Bold="true" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="35%" Wrap="False" Font-Bold="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="SEQUENCE" DataType="System.Int16" FilterControlAltText="Filter SEQUENCE column"
                                                                    HeaderText="Sequence" SortExpression="SEQUENCE" UniqueName="SeqManTra" FilterControlWidth="70%"
                                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntSeq" runat="server" Text='<%# Bind("SEQUENCE") %>'
                                                                            MaxLength="4" Width="80%" EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="0"
                                                                            TabIndex="2" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            NumberFormat-GroupSeparator="">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblManSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvManSeq" runat="server" ControlToValidate="rntSeq"
                                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter the Sequence" ValidationGroup="vgMandatoryGroups"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblSeq" runat="server" Text='<%# Eval("SEQUENCE") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Font-Bold="true" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="15%" Font-Bold="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="CATEGORY" FilterControlAltText="Filter CATEGORY column"
                                                                    HeaderText="Category" SortExpression="CATEGORY" UniqueName="CateManTra" FilterControlWidth="80%"
                                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbManCate" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                                            AllowCustomText="true" SelectedValue='<%# Bind("CATEGORY") %>' EmptyMessage="Select"
                                                                            TabIndex="3" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" Width="80%">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Value="TRAINING" Text="TRAINING" />
                                                                                <telerik:RadComboBoxItem Value="LICENSE" Text="LICENSE" />
                                                                                <telerik:RadComboBoxItem Value="CERTIFICATION" Text="CERTIFICATION" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblManrcbManCate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvrcbManCate" runat="server" ControlToValidate="rcbManCate"
                                                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Category" ValidationGroup="vgMandatoryGroups"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblCategory" runat="server" Text='<%# Eval("CATEGORY") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40%" Font-Bold="true" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" Wrap="False" Font-Bold="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter Delete column"
                                                                    UniqueName="DeleteColumn" ConfirmTextFields="TRAINING_FREQUENCY" ConfirmTextFormatString="Are you sure you want to delete the Training Frequency - {0}?">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="60px" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsMandatory" runat="server" DefaultContainerName="EntitiesPayrollClientHR"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="MANDATORY_TRAININGS" OrderBy="it.SEQUENCE">
                                                        <InsertParameters>
                                                            <asp:ControlParameter ControlID="rgTraining" Name="CLI_TRN_CAT_ID" DbType="Int32"
                                                                PropertyName="SelectedValue" />
                                                        </InsertParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:HiddenField ID="hfTraining" runat="server" />
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvReview" runat="server" Width="100%">
                                        <table id="tblReview" runat="server" width="100%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgReview" runat="server" Width="70%" DataSourceID="edsReview"
                                                        AllowSorting="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                        AllowAutomaticDeletes="true" AllowFilteringByColumn="false">
                                                        <ValidationSettings ValidationGroup="vgReview" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            <ClientEvents OnGridCreated="rgReview_OnGridCreated" OnCommand="rgReview_OnCommand" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" DataSourceID="edsReview"
                                                            DataKeyNames="CLI_REV_ID" CommandItemDisplay="Top" EditMode="InPlace">
                                                            <CommandItemSettings AddNewRecordText="Add Review" RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblRevCmItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px;">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Review" CommandName="InitInsert" OnClientClick="return RevAddNewRecordButton_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="InitInsertButton" OnClientClick="return RevInitInsertButton_OnClientClick(this);"
                                                                                CommandName="InitInsert" runat="server" Text="Add Review" SkinID="NoBold"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="lnkRevClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="lnkRevShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="REVIEW_TYPE" FilterControlAltText="Filter REVIEW_TYPE column"
                                                                    HeaderText="Review Type" SortExpression="REVIEW_TYPE" UniqueName="REVIEW_TYPE"
                                                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbRevType" runat="server" EmptyMessage="Select" MarkFirstMatch="true"
                                                                            AllowCustomText="true" HighlightTemplatedItems="true" Width="90%" DropDownWidth="250px"
                                                                            SelectedValue='<%# Bind("REVIEW_TYPE") %>' TabIndex="1" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                                                            ChangeTextOnKeyBoardNavigation="true">                                                                            
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Value="INTRODUCTORY - NEW POSITION" Text="INTRODUCTORY - NEW POSITION" />
                                                                                <telerik:RadComboBoxItem Value="INTRODUCTORY" Text="INTRODUCTORY" />
                                                                                <telerik:RadComboBoxItem Value="ANNIVERSARY" Text="ANNIVERSARY" />
                                                                                <telerik:RadComboBoxItem Value="PERFORMANCE" Text="PERFORMANCE" />
                                                                                <telerik:RadComboBoxItem Value="ANNUAL" Text="ANNUAL" />
                                                                                <telerik:RadComboBoxItem Value="CLINICAL COMPETENCY" Text="CLINICAL COMPETENCY" />
                                                                                <telerik:RadComboBoxItem Value="COMPETENCY" Text="COMPETENCY" />
                                                                                <telerik:RadComboBoxItem Value="ORIENTATION CHECKLIST" Text="ORIENTATION CHECKLIST" />
                                                                                <telerik:RadComboBoxItem Value="BLOOD GLUCOSE COMPETENCY" Text="BLOOD GLUCOSE COMPETENCY" />
                                                                                <telerik:RadComboBoxItem Value="CENTRAL LINE AND BLOOD DRAWS" Text="CENTRAL LINE AND BLOOD DRAWS" />
                                                                                <telerik:RadComboBoxItem Value="ORIENTATION PROGRESS MEETING" Text="ORIENTATION PROGRESS MEETING" />
                                                                                <telerik:RadComboBoxItem Value="PROBATION" Text="PROBATION" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblManrcbRevType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvrcbRevType" runat="server" ControlToValidate="rcbRevType"
                                                                            ErrorMessage="Please select Review Type" ForeColor="Red" ValidationGroup="vgReview"
                                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRevType" runat="server" Text='<%# Eval("REVIEW_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="35%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="35%" Font-Bold="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="MONTHS_SINCE_HIRE" DataType="System.Int16"
                                                                    FilterControlAltText="Filter MONTHS_SINCE_HIRE column" HeaderText="Months Since Hire"
                                                                    SortExpression="MONTHS_SINCE_HIRE" UniqueName="MONTHS_SINCE_HIRE" FilterControlWidth="75%"
                                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntMonthHire" runat="server" Text='<%# Bind("MONTHS_SINCE_HIRE") %>'
                                                                            MaxLength="4" Width="90%" EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="0"
                                                                            TabIndex="2" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            NumberFormat-GroupSeparator="">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblManMonthHire" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <asp:RequiredFieldValidator ID="rfvMonthHire" runat="server" ControlToValidate="rntMonthHire"
                                                                            ErrorMessage="Please enter Months Since Hire" ForeColor="Red" ValidationGroup="vgReview"
                                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblMonthHire" runat="server" Text='<%# Eval("MONTHS_SINCE_HIRE") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="20%" Font-Bold="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="FREQUENCY" FilterControlAltText="Filter FREQUENCY column"
                                                                    HeaderText="Frequency" SortExpression="FREQUENCY" UniqueName="FREQUENCY" FilterControlWidth="80%"
                                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbFrequency" runat="server" AllowCustomText="true" MarkFirstMatch="true"
                                                                            HighlightTemplatedItems="true" SelectedValue='<%# Bind("FREQUENCY") %>' TabIndex="3"
                                                                            Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Value="ONETIME" Text="ONETIME" />
                                                                                <telerik:RadComboBoxItem Value="ANNUAL" Text="ANNUAL" />
                                                                                <telerik:RadComboBoxItem Value="ANYTIME" Text="ANYTIME" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblManrcbFrequency" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvrcbFrequency" runat="server" ControlToValidate="rcbFrequency"
                                                                            ErrorMessage="Please select Frequency" ForeColor="Red" ValidationGroup="vgReview"
                                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblFreq" runat="server" Text='<%# Eval("FREQUENCY") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="35%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="35%" Font-Bold="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" UniqueName="DeleteColumn" CommandName="Delete"
                                                                    ConfirmTextFields="REVIEW_TYPE" ConfirmTextFormatString="Are you sure you want to delete the Review Type - {0}?">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                            <EditFormSettings>
                                                                <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                                                </EditColumn>
                                                            </EditFormSettings>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsReview" runat="server" DefaultContainerName="EntitiesPayrollClientHR"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="CLIENT_REVIEW_INFO">
                                                        <InsertParameters>
                                                            <asp:ControlParameter ControlID="hfGrpId" Name="GRP_ID" DbType="Int32"
                                                                PropertyName="Value" />
                                                        </InsertParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvVirtualFile" runat="server" Width="100%">
                                        <table id="tblVirtual" runat="server" width="100%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgVirtual" runat="server" Width="70%" AllowSorting="true" DataSourceID="edsVirtual"
                                                        AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                        AllowFilteringByColumn="false">
                                                        <ValidationSettings ValidationGroup="vgVirtual" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            <ClientEvents OnGridCreated="rgVirtual_OnGridCreated" OnCommand="rgVirtual_OnCommand" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                            DataKeyNames="CLI_VIR_FILE_ID" EditMode="InPlace" DataSourceID="edsVirtual">
                                                            <CommandItemSettings AddNewRecordText="Add Virtual File" RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblVirCmItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px;">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Virtual File" CommandName="InitInsert" OnClientClick="return VirAddNewRecordButton_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="InitInsertButton" OnClientClick="return VirInitInsertButton_OnClientClick(this);"
                                                                                CommandName="InitInsert" runat="server" Text="Add Virtual File" SkinID="NoBold"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="lnkVirClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="lnkVirShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="60px" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="ATTACHMENT_TYPES.ATT_TYP_CODE" DataType="System.String"
                                                                    FilterControlAltText="Filter ATTACHMENT_TYPES.ATT_TYP_CODE column" HeaderText="Doc Type"
                                                                    SortExpression="ATTACHMENT_TYPES.ATT_TYP_CODE" UniqueName="ATTACHMENT_TYPES.ATT_TYP_CODE"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblEditDocType" runat="server" Text='<%# Eval("ATTACHMENT_TYPES.ATT_TYP_CODE") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <InsertItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbAttTypes" runat="server" DataSourceID="edsAttachments"
                                                                            DataTextField="ATT_TYP_CODE" DataValueField="ATT_TYP_ID" ResolvedRenderMode="Classic"
                                                                            EmptyMessage="Select" AllowCustomText="true" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                                            Height="300px" DropDownWidth="400px" SelectedValue='<%# Bind("ATT_TYP_ID") %>'
                                                                            TabIndex="1" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true">
                                                                            <HeaderTemplate>
                                                                                <table id="tblhdrrcbAttTypes" width="370px">
                                                                                    <tr>
                                                                                        <td style="width: 140px">
                                                                                            <asp:Label ID="lblInsHdrDocType" runat="server" Text="Doc Type"></asp:Label>
                                                                                        </td>
                                                                                        <td style="width: 230px">
                                                                                            <asp:Label ID="lblInsHdrDesc" runat="server" Text="Description"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </HeaderTemplate>
                                                                            <ItemTemplate>
                                                                                <table id="tblitemrcbAttTypes" runat="server" width="370px">
                                                                                    <tr>
                                                                                        <td style="width: 140px" valign="top">
                                                                                            <asp:Label ID="lblInsItemDocType" runat="server" Text='<%# Eval("ATT_TYP_CODE") %>'
                                                                                                SkinID="NoBold"></asp:Label>
                                                                                        </td>
                                                                                        <td style="width: 230px" valign="top">
                                                                                            <asp:Label ID="lblInsItemDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </ItemTemplate>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblManrcbAttTypes" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvrcbAttTypes" runat="server" ControlToValidate="rcbAttTypes"
                                                                            ErrorMessage="Please select Doc Type" Display="Dynamic" ValidationGroup="vgVirtual"
                                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                                    </InsertItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblDocType" runat="server" Text='<%# Eval("ATTACHMENT_TYPES.ATT_TYP_CODE") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                                                        Width="40%" />
                                                                    <ItemStyle Font-Bold="False" HorizontalAlign="Left" VerticalAlign="Top" Width="40%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="EMPLOYER_VIEW_FLAG" FilterControlAltText="Filter EMPLOYER_VIEW_FLAG column"
                                                                    HeaderText="Employer?" SortExpression="EMPLOYER_VIEW_FLAG" UniqueName="EMPLOYER_VIEW_FLAG">
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbEmployerVwFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYER_VIEW_FLAG").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbEmployerVwFlag_OnClientSelectedIndexChanged"
                                                                            MarkFirstMatch="true" Width="80px">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbBillThroughAmdFlag" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbEmployerVwFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("EMPLOYER_VIEW_FLAG", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("EMPLOYER_VIEW_FLAG", args.get_item().get_value(), "EqualTo");

                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <asp:CheckBox ID="cbEmployer" runat="server" Checked='<%# IIF(Eval("EMPLOYER_VIEW_FLAG") = "Y", "True", "False") %>'
                                                                            TabIndex="2" />
                                                                    </EditItemTemplate>
                                                                    <InsertItemTemplate>
                                                                        <asp:CheckBox ID="cbEmployer" runat="server" Checked="true" TabIndex="2" />
                                                                    </InsertItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbEmployer" runat="server" Checked='<%# IIF(Eval("EMPLOYER_VIEW_FLAG") = "Y", "True", "False") %>'
                                                                            Enabled="False" />
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                                                        Width="15%" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="EMPLOYEE_VIEW_FLAG" FilterControlAltText="Filter EMPLOYEE_VIEW_FLAG column"
                                                                    HeaderText="Employee?" SortExpression="EMPLOYEE_VIEW_FLAG" UniqueName="EMPLOYEE_VIEW_FLAG">
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbEmployeeVwFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYEE_VIEW_FLAG").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbEmployeeVwFlag_OnClientSelectedIndexChanged"
                                                                            MarkFirstMatch="true" Width="80px">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbEmployeeVwFlag" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbEmployeeVwFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("EMPLOYEE_VIEW_FLAG", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("EMPLOYEE_VIEW_FLAG", args.get_item().get_value(), "EqualTo");

                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <asp:CheckBox ID="cbEmployee" runat="server" Checked='<%# IIF(Eval("EMPLOYEE_VIEW_FLAG") = "Y", "True", "False") %>'
                                                                            TabIndex="3" />
                                                                    </EditItemTemplate>
                                                                    <InsertItemTemplate>
                                                                        <asp:CheckBox ID="cbEmployee" runat="server" Checked="true" TabIndex="3" />
                                                                    </InsertItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbEmployee" runat="server" Checked='<%# IIF(Eval("EMPLOYEE_VIEW_FLAG") = "Y", "True", "False") %>'
                                                                            Enabled="False" />
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                                                        Width="15%" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="CONFIDENTIAL_FLAG" FilterControlAltText="Filter CONFIDENTIAL_FLAG column"
                                                                    HeaderText="Confidential?" SortExpression="CONFIDENTIAL_FLAG" UniqueName="CONFIDENTIAL_FLAG">
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbConfidentialFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CONFIDENTIAL_FLAG").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbConfidentialFlag_OnClientSelectedIndexChanged"
                                                                            MarkFirstMatch="true" Width="80px">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbConfidentialFlag" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbConfidentialFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("CONFIDENTIAL_FLAG", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("CONFIDENTIAL_FLAG", args.get_item().get_value(), "EqualTo");

                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <asp:CheckBox ID="cbConfidential" runat="server" Checked='<%# IIF(Eval("CONFIDENTIAL_FLAG") = "Y", "True", "False") %>'
                                                                            TabIndex="4" />
                                                                    </EditItemTemplate>
                                                                    <InsertItemTemplate>
                                                                        <asp:CheckBox ID="cbConfidential" runat="server" TabIndex="4" />
                                                                    </InsertItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbConfidential" runat="server" Checked='<%# IIF(Eval("CONFIDENTIAL_FLAG") = "Y", "True", "False") %>'
                                                                            Enabled="False" />
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                                                        Width="15%" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                    UniqueName="DeleteColumn" ConfirmTextFields="ATTACHMENT_TYPES.ATT_TYP_CODE" ConfirmTextFormatString="Are you sure you want to delete the Doc Type - {0}?">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                            <EditFormSettings>
                                                                <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                                                </EditColumn>
                                                            </EditFormSettings>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsVirtual" runat="server" DefaultContainerName="EntitiesPayrollClientHR"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="CLIENT_VIRTUAL_FILE_SETUP" Include="ATTACHMENT_TYPES" OrderBy="it.CLI_VIR_FILE_ID">
                                                        <InsertParameters>
                                                            <asp:Parameter Name="EMPLOYER_VIEW_FLAG" DbType="String" />
                                                            <asp:Parameter Name="EMPLOYEE_VIEW_FLAG" DbType="String" />
                                                            <asp:Parameter Name="CONFIDENTIAL_FLAG" DbType="String" />
                                                            <asp:ControlParameter ControlID="hfGrpId" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                                                            <asp:ControlParameter ControlID="hfClientGrpId" Name="CLIENT_PAY_INFO_ID" DbType="Int32" PropertyName="Value" />
                                                        </InsertParameters>
                                                        <UpdateParameters>
                                                            <asp:Parameter Name="EMPLOYER_VIEW_FLAG" DbType="String" />
                                                            <asp:Parameter Name="EMPLOYEE_VIEW_FLAG" DbType="String" />
                                                            <asp:Parameter Name="CONFIDENTIAL_FLAG" DbType="String" />
                                                            <asp:ControlParameter ControlID="hfGrpId" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                                                            <asp:ControlParameter ControlID="hfClientGrpId" Name="CLIENT_PAY_INFO_ID" DbType="Int32" PropertyName="Value" />
                                                        </UpdateParameters>
                                                    </asp:EntityDataSource>
                                                    <asp:EntityDataSource ID="edsAttachments" runat="server" DefaultContainerName="EntitiesPayrollClientHR"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="ATTACHMENT_TYPES" OrderBy="it.ATT_TYP_CODE">
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvExitQuestions" runat="server" Width="100%">
                                        <table id="tblExitQues" runat="server" width="100%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgExitQuestionnaires" runat="server" AllowSorting="true" Width="90%"
                                                        DataSourceID="edsExitQuestionnaires" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                        AllowAutomaticDeletes="true" AllowFilteringByColumn="false">
                                                        <ValidationSettings ValidationGroup="vgExitQuestionnaires" />
                                                        <ClientSettings EnablePostBackOnRowClick="true">
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="ExitQuestions_OnGridCreated" OnScroll="rgExitQuestionnaires_OnScroll"
                                                                OnCommand="rgExitQuestionnnaires_OnCommand" OnRowSelecting="ExQuest_OnRowSelecting"
                                                                OnRowClick="ExQuestions_OnRowClick" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                            DataKeyNames="EXT_QUES_ID" EditMode="InPlace" DataSourceID="edsExitQuestionnaires">
                                                            <CommandItemSettings AddNewRecordText="Add Exit Question" RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="rblEQuestioCmItmTmplte" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px;">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Exit Question" CommandName="InitInsert" OnClientClick="return ExQuestionnairesAddNewRecordButton_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="InitInsertButton" CommandName="InitInsert" runat="server" Text="Add Exit Question"
                                                                                SkinID="NoBold" OnClientClick="return ExQuestionnairesAddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="lnkEQuestioClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="lnkEQuestioShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="QUEST_CODE" FilterControlAltText="Filter QUEST_CODE column"
                                                                    HeaderText="Code" SortExpression="QUEST_CODE" UniqueName="QUEST_CODE" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbQuesCode" runat="server" Style="text-transform: uppercase;"
                                                                            Text='<%# Bind("QUEST_CODE") %>' Width="90%" MaxLength="10" TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblManQuesCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvQuesCode" runat="server" ControlToValidate="rtbQuesCode"
                                                                            ErrorMessage="Please enter Code" ForeColor="Red" Display="Dynamic" ValidationGroup="vgExitQuestionnaires"
                                                                            Font-Bold="false"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblQuesCode" runat="server" Text='<%# Eval("QUEST_CODE") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                                    <ItemStyle Font-Bold="True" HorizontalAlign="Left" VerticalAlign="Top" Width="15%"
                                                                        Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="QUEST_NAME" FilterControlAltText="Filter QUEST_NAME column"
                                                                    HeaderText="Questionnaire Name" SortExpression="QUEST_NAME" UniqueName="QUEST_NAME"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbQuestName" runat="server" Text='<%# Bind("QUEST_NAME") %>'
                                                                            Style="text-transform: uppercase;" Width="90%" TabIndex="2" MaxLength="80" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblManQuestName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvQuestName" runat="server" ControlToValidate="rtbQuestName"
                                                                            ErrorMessage="Please enter Questionnaire Name" ForeColor="Red" Display="Dynamic"
                                                                            ValidationGroup="vgExitQuestionnaires"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblQuestName" runat="server" Text='<%# Eval("QUEST_NAME") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="42%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="42%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                                    HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="EqualTo">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadDatePicker ID="rdpExitEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                            DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>' Width="100px">
                                                                            <DateInput ID="diExitEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <asp:Label ID="lblManExitEffDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvExitEffDate" runat="server" ControlToValidate="rdpExitEffDate"
                                                                            ErrorMessage="Please enter Eff Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgExitQuestionnaires"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="127px"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="127px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                                                    HeaderText="Term Date" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="EqualTo">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadDatePicker ID="rdpExitTermDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                            DbSelectedDate='<%# Bind("TERMINATION_DATE") %>' Width="100px">
                                                                            <DateInput ID="diExitTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <asp:CompareValidator ID="cvTermDate" runat="server" ControlToCompare="rdpExitEffDate"
                                                                            ForeColor="Red" ControlToValidate="rdpExitTermDate" Display="Dynamic" ErrorMessage="&lt;br/&gt;Please enter the Effective Date &lt;br/&gt;greater than Termination Date "
                                                                            Operator="GreaterThanEqual" Type="Date" ValidationGroup="vgExitQuestionnaires">
                                                                        </asp:CompareValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter Delete column"
                                                                    UniqueName="Delete" CommandName="Delete" ConfirmTextFields="QUEST_CODE" ConfirmTextFormatString="Are you sure you want to delete the Code - {0}?">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                            <EditFormSettings>
                                                                <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                                                </EditColumn>
                                                            </EditFormSettings>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsExitQuestionnaires" runat="server" DefaultContainerName="EntitiesPayrollClientHR"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="EXIT_QUESTIONNAIRES" OrderBy="it.EFFECTIVE_DATE DESC, it.TERMINATION_DATE DESC">
                                                        <InsertParameters>
                                                            <asp:ControlParameter ControlID="hfClientGrpId" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                                                PropertyName="Value" />
                                                        </InsertParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgExitQuestions" runat="server" AllowSorting="true" DataSourceID="edsExitQuestions"
                                                        Width="90%" AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                        AllowFilteringByColumn="false">
                                                        <ValidationSettings ValidationGroup="vgExitQuestions" />
                                                        <ClientSettings EnablePostBackOnRowClick="true">
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="ExitQuestions_OnGridCreated" OnScroll="rgExitQuestions_OnScroll"
                                                                OnCommand="rgExitQuestion_OnCommand" OnRowSelecting="ExQuest_OnRowSelecting"
                                                                OnRowClick="ExQuestions_OnRowClick" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                            DataKeyNames="EXT_QUS_ID" DataSourceID="edsExitQuestions" EditMode="InPlace">
                                                            <CommandItemSettings AddNewRecordText="Add Question" RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCmItmTmpl" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px;">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Question" CommandName="InitInsert" OnClientClick="return ExQuestionsAddNewRecordButton_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="InitInsertButton" CommandName="InitInsert" runat="server" Text="Add Question"
                                                                                SkinID="NoBold" OnClientClick="return ExQuestionsAddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="lnkEQuestClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="lnkEQuestShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" DataType="System.Int16" FilterControlAltText="Filter DISPLAY_SEQ column"
                                                                    HeaderText="Seq" SortExpression="DISPLAY_SEQ" UniqueName="DISPLAY_SEQ" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="65%" CurrentFilterFunction="EqualTo">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntDispSeq" runat="server" Text='<%# Bind("DISPLAY_SEQ") %>'
                                                                            Width="80%" EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="0"
                                                                            MaxLength="3" TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblManDispSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvDispSeq" runat="server" ControlToValidate="rntDispSeq"
                                                                            ErrorMessage="Please enter Seq" Display="Dynamic" ForeColor="Red" ValidationGroup="vgExitQuestions"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblDispSeq" runat="server" Text='<%# Eval("DISPLAY_SEQ") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="DISPLAY_QUES_NUM" FilterControlAltText="Filter DISPLAY_QUES_NUM column"
                                                                    HeaderText="Disp Num" SortExpression="DISPLAY_QUES_NUM" UniqueName="DISPLAY_QUES_NUM"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="65%" CurrentFilterFunction="EqualTo">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbDispNum" runat="server" Text='<%# Bind("DISPLAY_QUES_NUM") %>'
                                                                            Width="88%" TabIndex="2" MaxLength="10" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblrtbDispNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvrtbDispNum" runat="server" ControlToValidate="rtbDispNum"
                                                                            ErrorMessage="Please enter Disp Num" ForeColor="Red" Display="Dynamic" ValidationGroup="vgExitQuestions"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblDispNum" runat="server" Text='<%# Eval("DISPLAY_QUES_NUM") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="EXT_QUS_CODE" FilterControlAltText="Filter EXT_QUS_CODE column"
                                                                    HeaderText="Code" SortExpression="EXT_QUS_CODE" UniqueName="EXT_QUS_CODE" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbExtQusCode" runat="server" Text='<%# Bind("EXT_QUS_CODE") %>'
                                                                            Width="90%" TabIndex="3" MaxLength="10" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblrtbExtQusCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvrtbExtQusCode" runat="server" ControlToValidate="rtbExtQusCode"
                                                                            ErrorMessage="Please enter Code" ForeColor="Red" Display="Dynamic" ValidationGroup="vgExitQuestions"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblExtQusCode" runat="server" Text='<%# Eval("EXT_QUS_CODE") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="DISPLAY_TEXT" FilterControlAltText="Filter DISPLAY_TEXT column"
                                                                    HeaderText="Question" SortExpression="DISPLAY_TEXT" UniqueName="DISPLAY_TEXT"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbDispText" runat="server" Text='<%# Bind("DISPLAY_TEXT") %>'
                                                                            Width="90%" TabIndex="4" MaxLength="60" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblrtbDispText" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvrtbDispText" runat="server" ControlToValidate="rtbDispText"
                                                                            ErrorMessage="Please enter Question" ForeColor="Red" Display="Dynamic" ValidationGroup="vgExitQuestions"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblDispTxt" runat="server" Text='<%# Eval("DISPLAY_TEXT") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="37%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="37%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="ANSWER_TYPE" FilterControlAltText="Filter ANSWER_TYPE column"
                                                                    HeaderText="Answer Type" SortExpression="ANSWER_TYPE" UniqueName="ANSWER_TYPE"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="75%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbAnsType" runat="server" SelectedValue='<%# Bind("ANSWER_TYPE") %>'
                                                                            Width="80%" TabIndex="5" ResolvedRenderMode="Classic" Filter="StartsWith">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Value="TEXT" Text="TEXT" Selected="true" />
                                                                                <telerik:RadComboBoxItem Value="RADIO" Text="RADIO" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblrcbAnsType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvrcbAnsType" runat="server" ControlToValidate="rcbAnsType"
                                                                            ErrorMessage="Please select Answer Type" ForeColor="Red" Display="Dynamic" ValidationGroup="vgExitQuestions"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblAnsType" runat="server" Text='<%# Eval("ANSWER_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%"
                                                                        Wrap="true" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="GATHER_DETAIL_ANS_FLAG" FilterControlAltText="Filter GATHER_DETAIL_ANS_FLAG column"
                                                                    HeaderText="Gather Details?" SortExpression="GATHER_DETAIL_ANS_FLAG" UniqueName="GATHER_DETAIL_ANS_FLAG"
                                                                    FilterControlWidth="60%">
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbGatherDetFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("GATHER_DETAIL_ANS_FLAG").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbGatherDetFlag_OnClientSelectedIndexChanged"
                                                                            MarkFirstMatch="true" Width="60px">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbGatherDetFlag" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbGatherDetFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("GATHER_DETAIL_ANS_FLAG", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("GATHER_DETAIL_ANS_FLAG", args.get_item().get_value(), "EqualTo");

                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <asp:CheckBox ID="cbGatherAnsFlag" runat="server" Checked='<%# IIF(Eval("GATHER_DETAIL_ANS_FLAG") = "Y", "True", "False") %>'
                                                                            TabIndex="6" />
                                                                    </EditItemTemplate>
                                                                    <InsertItemTemplate>
                                                                        <asp:CheckBox ID="cbGatherAnsFlag" runat="server" TabIndex="6" />
                                                                    </InsertItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbGatherAnsFlag" runat="server" Checked='<%# IIF(Eval("GATHER_DETAIL_ANS_FLAG") = "Y", "True", "False") %>'
                                                                            Enabled="false" />
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%"
                                                                        Wrap="true" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter Delete column"
                                                                    UniqueName="Delete" ConfirmTextFields="EXT_QUS_CODE" ConfirmTextFormatString="Are you sure you want to delete the Code - {0}?">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                            <EditFormSettings>
                                                                <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                                                </EditColumn>
                                                            </EditFormSettings>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsExitQuestions" runat="server" DefaultContainerName="EntitiesPayrollClientHR"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="EXIT_QUESTIONS" OrderBy="it.DISPLAY_SEQ ASC">
                                                        <InsertParameters>
                                                            <asp:Parameter Name="GATHER_DETAIL_ANS_FLAG" DbType="String" />
                                                            <asp:ControlParameter ControlID="rgExitQuestionnaires" Name="EXT_QUES_ID" DbType="Int32"
                                                                PropertyName="SelectedValue" />
                                                        </InsertParameters>
                                                        <UpdateParameters>
                                                            <asp:Parameter Name="GATHER_DETAIL_ANS_FLAG" DbType="String" />
                                                        </UpdateParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgExitPotAns" runat="server" AllowSorting="true" DataSourceID="edsExitPotAns"
                                                        AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                        Width="90%" AllowFilteringByColumn="false">
                                                        <ValidationSettings ValidationGroup="vgExitPotAns" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            <ClientEvents OnGridCreated="ExitQuestions_OnGridCreated" OnCommand="rgExitPotAns_OnCommand"
                                                                OnRowSelecting="ExQuest_OnRowSelecting" OnRowClick="ExQuestions_OnRowClick" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                            DataKeyNames="EXT_ANS_ID" DataSourceID="edsExitPotAns" EditMode="InPlace">
                                                            <CommandItemSettings AddNewRecordText="Add Possible Answer" RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblEPosCmItmTmp" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px;">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Possible Answer" CommandName="InitInsert" OnClientClick="return ExPotAnsAddNewRecordButton_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="InitInsertButton" CommandName="InitInsert" runat="server" Text="Add Possible Answer"
                                                                                SkinID="NoBold" OnClientClick="return ExPotAnsAddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="lnkEPosClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="lnkEPosShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" DataType="System.Int16" FilterControlAltText="Filter DISPLAY_SEQ column"
                                                                    HeaderText="Seq" SortExpression="DISPLAY_SEQ" UniqueName="DISPLAY_SEQ" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="80%" CurrentFilterFunction="EqualTo">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntExtPotSeq" runat="server" Text='<%# Bind("DISPLAY_SEQ") %>'
                                                                            Width="80px" EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="0"
                                                                            MaxLength="3" TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblManExtPotSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvExtPotSeq" runat="server" ErrorMessage="Please enter Seq"
                                                                            ControlToValidate="rntExtPotSeq" Display="Dynamic" ForeColor="Red" ValidationGroup="vgExitPotAns"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblExtPotSeq" runat="server" Text='<%# Eval("DISPLAY_SEQ") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="15%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="EXT_ANS_CODE" FilterControlAltText="Filter EXT_ANS_CODE column"
                                                                    HeaderText="Code" SortExpression="EXT_ANS_CODE" UniqueName="EXT_ANS_CODE" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbExtPotAnsCode" runat="server" Style="text-transform: uppercase;"
                                                                            Text='<%# Bind("EXT_ANS_CODE") %>' Width="80%" TabIndex="2" MaxLength="10" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblManExtPotAnsCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvExtPotAnsCode" runat="server" ErrorMessage="Please enter Code"
                                                                            ControlToValidate="rtbExtPotAnsCode" Display="Dynamic" ForeColor="Red" ValidationGroup="vgExitPotAns"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblExtPotAnsCode" runat="server" Text='<%# Eval("EXT_ANS_CODE") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="ANSWER_TEXT" FilterControlAltText="Filter ANSWER_TEXT column"
                                                                    HeaderText="Possible Answers" SortExpression="ANSWER_TEXT" UniqueName="ANSWER_TEXT"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbExtPotAnsTxt" runat="server" Text='<%# Bind("ANSWER_TEXT") %>'
                                                                            Width="90%" TabIndex="3" MaxLength="512" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblManExtPotAnsTxt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvExtPotAnsTxt" runat="server" ErrorMessage="Please enter Possible Answers"
                                                                            ControlToValidate="rtbExtPotAnsTxt" Display="Dynamic" ForeColor="Red" ValidationGroup="vgExitPotAns"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblExtPotAnsTxt" runat="server" Text='<%# Eval("ANSWER_TEXT") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="45%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="45%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter Delete column"
                                                                    UniqueName="Delete" CommandName="Delete" ConfirmTextFields="EXT_ANS_CODE" ConfirmTextFormatString="Are you sure you want to delete the Code - {0}?">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsExitPotAns" runat="server" DefaultContainerName="EntitiesPayrollClientHR"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="EXIT_POTENTIAL_ANSWERS" OrderBy="it.DISPLAY_SEQ">
                                                        <InsertParameters>
                                                            <asp:ControlParameter ControlID="rgExitQuestions" Name="EXT_QUS_ID" DbType="Int32"
                                                                PropertyName="SelectedValue" />
                                                        </InsertParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <table runat="server">
                                                        <tr>
                                                            <td align="left">
                                                                <asp:Label ID="lblcbGroups" runat="server" Text="Group"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <UC:ucCbPayrollGroups ID="ucCbPayrollGroups" runat="server" />
                                                                <asp:HiddenField ID="hfExQuestions" runat="server" />
                                                            </td>
                                                            <td align="left">
                                                                <telerik:RadTextBox ID="rtbcbGrpName" runat="server" ReadOnly="true" MaxLength="40" Width="250px"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblcbExQues" runat="server" Text="Questionnaire"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <telerik:RadComboBox ID="rcbExQuestionnaire" runat="server" OnClientItemsRequesting="rcbExQuestionnaire_OnClientItemsRequesting"
                                                                    DropDownWidth="330px" EnableLoadOnDemand="true" MarkFirstMatch="true" Filter="StartsWith"
                                                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbExQuestionnaire_OnClientSelectedIndexChanged"
                                                                    OnClientKeyPressing="rcbExQuestionnaire_OnClientKeyPressing" OnClientDropDownClosed="rcbExQuestionnaire_OnClientDropDownClosed">
                                                                    <WebServiceSettings Method="getExitQuestionnaire" Path="ClientHRInfo.aspx">
                                                                    </WebServiceSettings>
                                                                    <HeaderTemplate>
                                                                        <table width="300px">
                                                                            <tr>
                                                                                <td align="center" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                                    <asp:Label ID="lblQuestCode" runat="server" Text="Quest Code"></asp:Label>
                                                                                </td>
                                                                                <td align="center" style="width: 200px; min-width: 200px; max-width: 200px;">
                                                                                    <asp:Label ID="lblQuestName" runat="server" Text="Quest Name"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate>
                                                                        <table width="300px">
                                                                            <tr>
                                                                                <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                                    #= Text #
                                                                                </td>
                                                                                <td align="left" style="width: 200px; min-width: 200px; max-width: 200px;">
                                                                                    #= Attributes.questName #     
                                                                                </td>
                                                            
                                                                            </tr>
                                                                        </table>
                                                                    </ClientItemTemplate>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                            <td align="left">
                                                                <telerik:RadTextBox ID="rtbCopyExQuesText" runat="server" ReadOnly="true" Width="250px"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td align="left">
                                                                <telerik:RadButton ID="rbCopyExQues" runat="server" Text="Copy" AutoPostBack="false"
                                                                    OnClientClicking="rbCopyExQues_OnClientClicking">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvReviewQuestions" runat="server" Width="100%">
                                        <table id="tblRevQues" runat="server" width="100%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgRevQuestionnaires" runat="server" AllowSorting="true" DataSourceID="edsRevQuestionnaires"
                                                        AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                        Width="90%" AllowFilteringByColumn="false">
                                                        <ValidationSettings ValidationGroup="vgRevQuestionnaires" />
                                                        <ClientSettings EnablePostBackOnRowClick="true">
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="ReviewQuestions_OnGridCreated" OnScroll="rgRevQuestionnaires_OnScroll"
                                                                OnCommand="rgRevQuestionnaires_OnCommand" OnRowClick="RevQues_OnRowClick" OnRowSelecting="RevQues_OnRowSelecting" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                            DataKeyNames="REV_QUES_ID" EditMode="InPlace" DataSourceID="edsRevQuestionnaires">
                                                            <CommandItemSettings AddNewRecordText="Add Review Questionnaire" RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCmItmTmplRevQuestio" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px;">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Review Question" CommandName="InitInsert" OnClientClick="return RevQuestionnairesAddNewRecordButton_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Review Question"
                                                                                SkinID="NoBold" OnClientClick="return RevQuestionnairesAddNewRecordButton_OnClientClick (this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="lnkRQuestioClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="lnkRQuestioShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="REV_CODE" FilterControlAltText="Filter REV_CODE column"
                                                                    HeaderText="Review Code" SortExpression="REV_CODE" UniqueName="REV_CODE" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbRevCode" runat="server" Style="text-transform: uppercase;"
                                                                            Text='<%# Bind("REV_CODE") %>' Width="90%" TabIndex="1" MaxLength="10" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblManRevCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRevCode" runat="server" ControlToValidate="rtbRevCode"
                                                                            ErrorMessage="Please enter Review Code" ForeColor="Red" Display="Dynamic" ValidationGroup="vgRevQuestionnaires"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRevCode" runat="server" Text='<%# Eval("REV_CODE") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="REV_NAME" FilterControlAltText="Filter REV_NAME column"
                                                                    HeaderText="Review Name" SortExpression="REV_NAME" UniqueName="REV_NAME" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbRevName" runat="server" Text='<%# Bind("REV_NAME") %>'
                                                                            Width="90%" TabIndex="2" MaxLength="40" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblManRevName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRevName" runat="server" ControlToValidate="rtbRevName"
                                                                            ErrorMessage="Please enter Review Name" ForeColor="Red" Display="Dynamic" ValidationGroup="vgRevQuestionnaires"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRevName" runat="server" Text='<%# Eval("REV_NAME") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="REV_EFF_DATE" DataType="System.DateTime" FilterControlAltText="Filter REV_EFF_DATE column"
                                                                    HeaderText="Eff Date" SortExpression="REV_EFF_DATE" UniqueName="REV_EFF_DATE"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="EqualTo">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadDatePicker ID="rdpRevEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                            DbSelectedDate='<%# Bind("REV_EFF_DATE") %>' Width="100px">
                                                                            <DateInput ID="diRevEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <asp:Label ID="lblManRevEffDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRevEffDate" runat="server" ControlToValidate="rdpRevEffDate"
                                                                            ErrorMessage="Please enter Eff date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgRevQuestionnaires"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRevEffDate" runat="server" Text='<%# Eval("REV_EFF_DATE", "{0:MM-dd-yyyy}") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="REV_TERM_DATE" DataType="System.DateTime"
                                                                    FilterControlAltText="Filter REV_TERM_DATE column" HeaderText="Term Date" SortExpression="REV_TERM_DATE"
                                                                    UniqueName="REV_TERM_DATE" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                                                    CurrentFilterFunction="EqualTo">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadDatePicker ID="rdpRevTermDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1980"
                                                                            DbSelectedDate='<%# Bind("REV_TERM_DATE") %>' Width="100px">
                                                                            <DateInput ID="diRevTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <asp:CompareValidator ID="cvTermDate" runat="server" ControlToCompare="rdpRevEffDate"
                                                                            ForeColor="Red" ControlToValidate="rdpRevTermDate" Display="Dynamic" ErrorMessage="&lt;br/&gt;Please enter the Effective Date &lt;br/&gt;greater than Termination Date "
                                                                            Operator="GreaterThanEqual" Type="Date" ValidationGroup="vgRevQuestionnaires">
                                                                        </asp:CompareValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRevTermDate" runat="server" Text='<%# Eval("REV_TERM_DATE", "{0:MM-dd-yyyy}") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter Delete column"
                                                                    UniqueName="Delete" ConfirmTextFields="REV_CODE" ConfirmTextFormatString="Are you sure you want to delete the Review Code - {0}?">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsRevQuestionnaires" runat="server" DefaultContainerName="EntitiesPayrollClientHR"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="REVIEW_QUESTIONNAIRES">
                                                        <InsertParameters>
                                                            <asp:ControlParameter ControlID="hfClientGrpId" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                                                PropertyName="Value" />
                                                        </InsertParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgRevQuestions" runat="server" AllowSorting="true" DataSourceID="edsRevQuestions"
                                                        Width="90%" AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                        AllowFilteringByColumn="false">
                                                        <ValidationSettings ValidationGroup="vgRevQuestions" />
                                                        <ClientSettings EnablePostBackOnRowClick="true">
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="false" />
                                                            <ClientEvents OnGridCreated="ReviewQuestions_OnGridCreated" OnScroll="rgRevQuestions_OnScroll"
                                                                OnCommand="rgRevQuestions_OnCommand" OnRowSelecting="RevQues_OnRowSelecting"
                                                                OnRowClick="RevQues_OnRowClick" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                            DataKeyNames="REV_QUS_ID" DataSourceID="edsRevQuestions" EditMode="InPlace">
                                                            <CommandItemSettings AddNewRecordText="Add Review Question" RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCmItmTmpRevQuest" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px;">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Question" CommandName="InitInsert" OnClientClick="return RevQuestionsAddNewRecordButton_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Question"
                                                                                SkinID="NoBold" OnClientClick="return RevQuestionsAddNewRecordButton_OnClientClick (this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="lnkRQuestClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="lnkRQuestShowFilter" runat="server" ext="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="REV_DISPLAY_SEQ" DataType="System.Int16" FilterControlAltText="Filter REV_DISPLAY_SEQ column"
                                                                    HeaderText="Seq" SortExpression="REV_DISPLAY_SEQ" UniqueName="REV_DISPLAY_SEQ"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="75%" CurrentFilterFunction="EqualTo">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntRevDisSeq" runat="server" Text='<%# Bind("REV_DISPLAY_SEQ") %>'
                                                                            Width="80%" EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="0"
                                                                            MaxLength="3" TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblManRevDispSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRevDispSeq" runat="server" ControlToValidate="rntRevDisSeq"
                                                                            ErrorMessage="Please enter Seq" Display="Dynamic" ForeColor="Red" ValidationGroup="vgRevQuestions"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRevDispSeq" runat="server" Text='<%# Eval("REV_DISPLAY_SEQ") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="10%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="REV_DISPLAY_QUES_NUM" FilterControlAltText="Filter REV_DISPLAY_QUES_NUM column"
                                                                    HeaderText="Disp Num" SortExpression="REV_DISPLAY_QUES_NUM" UniqueName="REV_DISPLAY_QUES_NUM"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="75%" CurrentFilterFunction="EqualTo">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbRevDispNum" runat="server" Text='<%# Bind("REV_DISPLAY_QUES_NUM") %>'
                                                                            Width="80%" TabIndex="2" MaxLength="10"
                                                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblManRevDispNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRevDispNum" runat="server" ControlToValidate="rtbRevDispNum"
                                                                            ErrorMessage="Please enter Disp Num" Display="Dynamic" ForeColor="Red" ValidationGroup="vgRevQuestions"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRevDispNum" runat="server" Text='<%# Eval("REV_DISPLAY_QUES_NUM") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="13%" Font-Bold="true"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="13%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="REV_QUS_CODE" FilterControlAltText="Filter REV_QUS_CODE column"
                                                                    HeaderText="Code" SortExpression="REV_QUS_CODE" UniqueName="REV_QUS_CODE" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbRevQusCode" runat="server" Style="text-transform: uppercase;"
                                                                            Text='<%# Bind("REV_QUS_CODE") %>' Width="90%" TabIndex="3" MaxLength="10" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblManRevQusCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRevQusCode" runat="server" ControlToValidate="rtbRevQusCode"
                                                                            ErrorMessage="Please enter Code" Display="Dynamic" ForeColor="Red" ValidationGroup="vgRevQuestions"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRevQusCode" runat="server" Text='<%# Eval("REV_QUS_CODE") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="REV_TEXT" FilterControlAltText="Filter REV_TEXT column"
                                                                    HeaderText="Question" SortExpression="REV_TEXT" UniqueName="REV_TEXT" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbRevText" runat="server" Text='<%# Bind("REV_TEXT") %>'
                                                                            Width="90%" TabIndex="4" MaxLength="1024" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TextMode="MultiLine">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblManRevText" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRevText" runat="server" ControlToValidate="rtbRevText"
                                                                            ErrorMessage="Please enter Question" Display="Dynamic" ForeColor="Red" ValidationGroup="vgRevQuestions"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRevText" runat="server" Text='<%# Eval("REV_TEXT") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="37%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="37%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="REV_ANS_TYPE" FilterControlAltText="Filter REV_ANS_TYPE column"
                                                                    HeaderText="Answer Type" SortExpression="REV_ANS_TYPE" UniqueName="REV_ANS_TYPE"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="75%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbRevAnsType" runat="server" SelectedValue='<%# Bind("REV_ANS_TYPE") %>'
                                                                            Width="80%" TabIndex="5" ResolvedRenderMode="Classic" Filter="StartsWith">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Value="TEXT" Text="TEXT" Selected="true" />
                                                                                <telerik:RadComboBoxItem Value="RADIO" Text="RADIO" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblManRevAnsType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRevAnsType" runat="server" ControlToValidate="rcbRevAnsType"
                                                                            ErrorMessage="Please select Answer Type" Display="Dynamic" ForeColor="Red" ValidationGroup="vgRevQuestions"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRevAnsType" runat="server" Text='<%# Eval("REV_ANS_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="14%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="14%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="REV_GATHER_DET_ANS_FLG" FilterControlAltText="Filter REV_GATHER_DET_ANS_FLG column"
                                                                    HeaderText="Gather Detail Ans?" SortExpression="REV_GATHER_DET_ANS_FLG" UniqueName="REV_GATHER_DET_ANS_FLG">
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbRevGatherDetFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("REV_GATHER_DET_ANS_FLG").CurrentFilterValue %>'
                                                                            OnClientSelectedIndexChanged="rcbRevGatherDetFlag_OnClientSelectedIndexChanged"
                                                                            MarkFirstMatch="true" Width="60px">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbRevGatherDetFlag" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbRevGatherDetFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() == "All")
                                                                                        tableView.filter("REV_GATHER_DET_ANS_FLG", args.get_item().get_value(), "NoFilter");
                                                                                    else
                                                                                        tableView.filter("REV_GATHER_DET_ANS_FLG", args.get_item().get_value(), "EqualTo");

                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <asp:CheckBox ID="cbRevGatherFlag" runat="server" Checked='<%# IIF(Eval("REV_GATHER_DET_ANS_FLG") = "Y", "True", "False") %>'
                                                                            TabIndex="6" />
                                                                    </EditItemTemplate>
                                                                    <InsertItemTemplate>
                                                                        <asp:CheckBox ID="cbRevGatherFlag" runat="server" TabIndex="6" />
                                                                    </InsertItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbRevGatherFlag" runat="server" Checked='<%# IIF(Eval("REV_GATHER_DET_ANS_FLG") = "Y", "True", "False") %>'
                                                                            Enabled="false" />
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%"
                                                                        Wrap="true" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter Delete column"
                                                                    UniqueName="Delete" ConfirmTextFields="REV_QUS_CODE" ConfirmTextFormatString="Are you sure you want to delete the Code - {0}?">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsRevQuestions" runat="server" DefaultContainerName="EntitiesPayrollClientHR"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="REVIEW_QUESTIONS" OrderBy="it.REV_DISPLAY_SEQ">
                                                        <InsertParameters>
                                                            <asp:ControlParameter ControlID="rgRevQuestionnaires" Name="REV_QUES_ID" DbType="Int32"
                                                                PropertyName="SelectedValue" />
                                                            <asp:Parameter Name="REV_GATHER_DET_ANS_FLG" DbType="String" />
                                                        </InsertParameters>
                                                        <UpdateParameters>
                                                            <asp:Parameter Name="REV_GATHER_DET_ANS_FLG" DbType="String" />
                                                        </UpdateParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgRevPosAns" runat="server" AllowSorting="true" DataSourceID="edsRevPosAns"
                                                        Width="90%" AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                        AllowFilteringByColumn="false">
                                                        <ValidationSettings ValidationGroup="vgRevPosAns" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="ReviewQuestions_OnGridCreated" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            <ClientEvents OnCommand="rgRevPosAns_OnCommand" OnRowSelecting="RevQues_OnRowSelecting"
                                                                OnRowClick="RevQues_OnRowClick" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                            DataKeyNames="REV_POTEN_ANS_ID" DataSourceID="edsRevPosAns" EditMode="InPlace">
                                                            <CommandItemSettings AddNewRecordText="Add Possible Answer" RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCmItmTmpRevPos" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px;">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Possible Answer" CommandName="InitInsert" OnClientClick="return RevPosAddNewRecordButton_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Possible Answer"
                                                                                SkinID="NoBold" OnClientClick="return RevPosAddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="lnkRPosClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="lnkRPosShowFilter" runat="server" ext="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="REV_DISPLAY_SEQ" DataType="System.Int16" FilterControlAltText="Filter REV_DISPLAY_SEQ column"
                                                                    HeaderText="Seq" SortExpression="REV_DISPLAY_SEQ" UniqueName="REV_DISPLAY_SEQ"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="EqualTo">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntRevDispSeq" runat="server" Text='<%# Bind("REV_DISPLAY_SEQ") %>'
                                                                            Width="90%" EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="0"
                                                                            MaxLength="3" TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblManRevDispSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRevDispSeq" runat="server" ControlToValidate="rntRevDispSeq"
                                                                            ErrorMessage="Please enter Seq" Display="Dynamic" ForeColor="Red" ValidationGroup="vgRevPosAns"
                                                                            Style="text-align: left"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRevDispSeq" runat="server" Text='<%# Eval("REV_DISPLAY_SEQ") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="REV_ANS_CODE" FilterControlAltText="Filter REV_ANS_CODE column"
                                                                    HeaderText="Code" SortExpression="REV_ANS_CODE" UniqueName="REV_ANS_CODE" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbRevAnsCode" runat="server" Style="text-transform: uppercase;"
                                                                            Text='<%# Bind("REV_ANS_CODE") %>' TabIndex="2" MaxLength="10" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="85%">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblManRevAnsCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRevAnsCode" runat="server" ControlToValidate="rtbRevAnsCode"
                                                                            ErrorMessage="Please enter Code" Display="Dynamic" ForeColor="Red" ValidationGroup="vgRevPosAns"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRevAnsCode" runat="server" Text='<%# Eval("REV_ANS_CODE") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" Wrap="True" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="REV_ANSWER_TEXT" FilterControlAltText="Filter REV_ANSWER_TEXT column"
                                                                    HeaderText="Possible Answers" SortExpression="REV_ANSWER_TEXT" UniqueName="REV_ANSWER_TEXT"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbRevAnsText" runat="server" Text='<%# Bind("REV_ANSWER_TEXT") %>'
                                                                            Width="90%" TabIndex="3" MaxLength="512" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblManRevAnsText" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRevAnsText" runat="server" ControlToValidate="rtbRevAnsText"
                                                                            ErrorMessage="Please enter Possible Answers" Display="Dynamic" ForeColor="Red"
                                                                            ValidationGroup="vgRevPosAns"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRevAnsText" runat="server" Text='<%# Eval("REV_ANSWER_TEXT") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter Delete column"
                                                                    UniqueName="Delete" ConfirmTextFields="REV_ANS_CODE" ConfirmTextFormatString="Are you sure you want to delete the Code - {0}?">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsRevPosAns" runat="server" DefaultContainerName="EntitiesPayrollClientHR"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="REVIEW_POTENTIAL_ANSWERS" OrderBy="it.REV_DISPLAY_SEQ ASC">
                                                        <InsertParameters>
                                                            <asp:ControlParameter ControlID="rgRevQuestions" Name="REV_QUS_ID" DbType="Int32"
                                                                PropertyName="SelectedValue" />
                                                        </InsertParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <table runat="server">
                                                        <tr>
                                                            <td align="left">
                                                                <asp:Label ID="lblRevcbGroup" runat="server" Text="Group"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <UC:ucCbPayrollGroups ID="ucCbPayrollGroups1" runat="server" />
                                                                <asp:HiddenField ID="hfRevQuestions" runat="server" />
                                                            </td>
                                                            <td align="left">
                                                                <telerik:RadTextBox ID="rtbRevGrpName" runat="server" ReadOnly="true" Width="250px"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblCopyRevQuestion" runat="server" Text="Questionnaire"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <telerik:RadComboBox ID="rcbCopyRevQuest" runat="server" OnClientItemsRequesting="rcbCopyRevQuest_OnClientItemsRequesting"
                                                                    DropDownWidth="400px" EnableLoadOnDemand="true" HighlightTemplatedItems="true"
                                                                    Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbCopyRevQuest_OnClientDropDownClosed"
                                                                    OnClientSelectedIndexChanged="rcbCopyRevQuest_OnClientSelectedIndexChanged" OnClientKeyPressing="rcbCopyRevQuest_OnClientKeyPressing">
                                                                    <WebServiceSettings Method="getRevQuestionnaire" Path="ClientHRInfo.aspx">
                                                                    </WebServiceSettings>
                                                                    <HeaderTemplate>
                                                                        <table width="350px">
                                                                            <tr>
                                                                                <td align="center" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                                    <asp:Label ID="lblRevQuestCode" runat="server" Text="Code"></asp:Label>
                                                                                </td>
                                                                                <td align="center" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                                    <asp:Label ID="lblRevQuesId" runat="server" Text="Rev Ques Id"></asp:Label>
                                                                                </td>
                                                                                <td align="center" style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                                    <asp:Label ID="lblRevQuestName" runat="server" Text="Review Questionnaire Name"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate>
                                                                        <table width="350px">
                                                                            <tr>                                                                               
                                                                                <td align="left" style="width: 100px; vertical-align: top; min-width: 100px; max-width: 100px;">
                                                                                    #= Text #     
                                                                                </td>
                                                                                 <td align="right" style="width: 100px; vertical-align: top; min-width: 100px; max-width: 100px;">
                                                                                    #= Value #
                                                                                </td>
                                                                                <td align="left" style="width: 150px; min-width: 150px; max-width: 150px;">
                                                                                    #= Attributes.revname #     
                                                                                </td>                                                            
                                                                            </tr>
                                                                        </table>
                                                                    </ClientItemTemplate>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                            <td align="left">
                                                                <telerik:RadTextBox ID="rtbRevQuestionnaire" runat="server" ReadOnly="true" Width="250px"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td align="left">
                                                                <telerik:RadButton ID="rbRevQuestCopy" runat="server" Text="Copy" AutoPostBack="false"
                                                                    OnClientClicking="rbRevQuestCopy_OnClientClicking">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvEvents" runat="server" Width="100%">
                                        <table id="tblEvents" runat="server" width="100%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgEvents" runat="server" AllowSorting="true" Width="60%" DataSourceID="edsEvents"
                                                        AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true">
                                                        <ValidationSettings ValidationGroup="vgEventTypes" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            <ClientEvents OnGridCreated="rgEvents_OnGridCreated" OnCommand="rgEvents_OnCommand" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" DataKeyNames="CLI_HR_EVT_TYP_ID"
                                                            CommandItemDisplay="Top" EditMode="InPlace" DataSourceID="edsEvents">
                                                            <CommandItemSettings AddNewRecordText="Add Event Type" RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCmItmTmpEvents" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px;">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Event Type" CommandName="InitInsert" OnClientClick="return EventsAddNewRecordButton_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return EventsAddNewRecordButton_OnClientClick(this);"
                                                                                CommandName="InitInsert" Text="Add Event Type" SkinID="NoBold"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="lnkEveClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="lnkEveShowFilter" runat="server" ext="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="EVENT_TYPE" FilterControlAltText="Filter EVENT_TYPE column"
                                                                    HeaderText="Event Type" SortExpression="EVENT_TYPE" UniqueName="EVENT_TYPE" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbEventType" runat="server" Text='<%# Bind("EVENT_TYPE") %>'
                                                                            Width="140px" Style="text-transform: uppercase;" TabIndex="1" MaxLength="10"
                                                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblManEventType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvEventType" runat="server" ControlToValidate="rtbEventType"
                                                                            ErrorMessage="Please enter Event Type" Display="Dynamic" ForeColor="Red" ValidationGroup="vgEventTypes"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblEventType" runat="server" Text='<%# Eval("EVENT_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="36%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="36%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbEventDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                            Style="text-transform: uppercase;" Width="90%" TabIndex="2" MaxLength="60" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblManEventDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvEventDesc" runat="server" ControlToValidate="rtbEventDesc"
                                                                            ErrorMessage="Please enter Description" Display="Dynamic" ForeColor="Red" ValidationGroup="vgEventTypes"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblEventDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60%"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter Delete column"
                                                                    UniqueName="Delete" ConfirmTextFields="EVENT_TYPE" ConfirmTextFormatString="Are you sure want to delete the Event Type - {0}?">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                            <EditFormSettings>
                                                                <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                                                </EditColumn>
                                                            </EditFormSettings>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsEvents" runat="server" DefaultContainerName="EntitiesPayrollClientHR"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="CLIENT_HR_EVENT_TYPES">
                                                        <InsertParameters>
                                                            <asp:ControlParameter ControlID="hfGrpId" Name="GRP_ID" DbType="Int32"
                                                                PropertyName="Value" />
                                                        </InsertParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                </telerik:RadMultiPage>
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
