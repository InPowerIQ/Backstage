<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PMInboundCorrespondence.aspx.vb"
    Inherits="PM_PMInboundCorrespondence" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSelectStudentName.ascx" TagName="ucSelectStudentName" TagPrefix="uc"%>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style>
        .cbcovid input
        {
            height:15px;
            width:15px;
        }
        .SearchIcon{
            margin-top: 2px;
            padding-left: 28px;
            position: absolute;
        }
    </style>
</head>
<body>
    <form id="fmARInboundCorresPondence" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPmInboundCorrespondence" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpInboundAttach" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPmInboundCorrespondence" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblInboundAttach">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblInboundAttach" LoadingPanelID="ralpInboundAttach" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>            
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpInboundAttach" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbInboundAttach" runat="server">
            <script type="text/javascript" language="javascript">

                var alertFlag = "YES";

                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rcbSearchStudents_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["ShowAll"] = true;
                    args.get_context()["GrpID"] = document.getElementById("<%= hfSelGroupId.ClientID %>").value;
                }

                function rcbSearchStudents_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.get_items().getItem(0);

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
                                    alert("Problem in getting students. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }

                }

                function rcbSDesc_OnClientKeyPressing(sender, args) {

                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function rcbSearchStudents_OnClientSelectedIndexChanged(sender, args) {
                    document.getElementById("<%= hfSelStuID.ClientID %>").value = sender.get_value();
                    $find("<%= rcbMapCarCarrierName.ClientID %>").clearSelection();
                    $find("<%= rcbMapCarCarrierName.ClientID %>").clearItems();
                    document.getElementById("<%= hfStuInsInfoId.ClientID %>").value = "";
                }

                function rcbPMGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfSelGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                    $find("<%= rcbSearchStud.ClientID %>").clearSelection();
                    $find("<%= rcbSearchStud.ClientID %>").clearItems();
                    $find("<%= rcbMapCarCarrierName.ClientID %>").clearSelection();
                    $find("<%= rcbMapCarCarrierName.ClientID %>").clearItems();
                    document.getElementById("<%= hfStuInsInfoId.ClientID %>").value = "";
                    document.getElementById("<%= hfSelStuID.ClientID %>").value = "";
                }

                function rcbPMGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbPMGroup_OnClientDropDownOpening(sender, args) {

                }

                function rcbPMGroup_OnClientSelectedIndexChanging(sender, args) {
                    if (args.get_item() != null) {
                        // args.get_item().set_text(args.get_item().get_attributes().getAttribute("name"));
                    }
                }

                function rcbPMGroup_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                            sender.commitChanges();
                        }
                    }

                }

                function rcbPMGroup_OnClientItemsRequested(sender, args) {

                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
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


                function rgARQueue_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;


                    if (300 > dataHeight) {
                        scrollArea.style.height = dataHeight + 20 + "px";
                    }
                    else {
                        scrollArea.style.height = (400 * 0.67) + "px";
                    }

                }


                function rbAttachDoc_OnClientClicking(sender, args) {
                    var SelectID = "";
                    var ClaimIds = "";
                    var ClaimFormt = "";

                    var SelectCount = $find("<%= rgARQueue.ClientID %>").get_masterTableView().get_selectedItems().length;
                    if (document.getElementById("<%= hfSelGroupId.ClientID %>").value == "") {
                        alert("Please Select School")
                        args.set_cancel(true);
                    }
                    else if (document.getElementById("<%= hfSelStuID.ClientID %>").value == "") {
                        alert("Please Select Student")
                        args.set_cancel(true);
                    }
                    else if (document.getElementById("<%= hfStuInsInfoId.ClientID %>").value == "") {
                        alert("Please Select Carrier")
                        args.set_cancel(true);
                    }
                    else if (SelectCount == 0) {
                        alert("Please Select atleast one Claim")
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpInboundAttach.ClientID %>").show("<%= tblInboundAttach.ClientID %>");
                        for (var Item = 0; Item < SelectCount; Item++) {
                            SelectID = $find("<%= rgARQueue.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("claim_no")
                            if (ClaimIds == "") {
                                ClaimIds = "<claim_hdrs><claim_hdr><amd_clm_hdr_id>" + SelectID + "</amd_clm_hdr_id></claim_hdr>"
                            }
                            else {
                                ClaimIds = ClaimIds + "<claim_hdr><amd_clm_hdr_id>" + SelectID + "</amd_clm_hdr_id></claim_hdr>"
                            }


                        }
                        if (ClaimIds != "") {
                            ClaimFormt = ClaimIds + "</claim_hdrs>"
                        }
                        document.getElementById("<%= lblClmXMLValue.ClientID %>").innerHTML = ClaimFormt
                        document.getElementById("<%= lblClmXMLValue.ClientID %>").style.display = 'none';
                        var StuInsInfoId = document.getElementById("<%= hfStuInsInfoId.ClientID %>").value;
                        var CovidClaimFlag = document.getElementById("<%= hfCovidClaimFlag.ClientID %>").value;
                        if (ClaimFormt != "") {
                            PageMethods.GetARTxnId(ClaimFormt, StuInsInfoId,CovidClaimFlag, GetARTxnIdSuccess, GetARTxnIdFailure)
                            args.set_cancel(true);
                        }else
                            $find("<%= ralpInboundAttach.ClientID %>").hide("<%= tblInboundAttach.ClientID %>");
                    }


                    function GetARTxnIdSuccess(Result) {

                        if (Result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfPMARTxnID.ClientID %>").value = Result.split("|")[1];
                            document.getElementById("<%= hfAttCount.ClientID %>").value = Result.split("|")[2];

                            //Modified by Karthik on 10-03-2016
                            document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_AR_QUEUE_TXN_ID";
                            document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = Result.split("|")[1];
                            document.getElementById("<%= ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";

                            var stuName = $find("<%= rcbSearchStud.ClientID %>").get_text();
                            document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfAttWndTitle").value = " AR Attachments for " + stuName;

                            $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                            GetBindAttachments();
                        }
                        else {
                            if (Result == "MULTIPLE_SOURCE_EXISTS") {
                                alert("Cannot combine multiple claim sources")

                            }
                            else {
                                alert(Result);
                            }

                        }
                        $find("<%= ralpInboundAttach.ClientID %>").hide("<%= tblInboundAttach.ClientID %>");
                    }

                    function GetARTxnIdFailure(result) {
                        alert(result.get_message());
                        $find("<%= ralpInboundAttach.ClientID %>").hide("<%= tblInboundAttach.ClientID %>");
                    }

                }

                function rbGetClaims_OnClientClicking(sender, args) {

                    if (document.getElementById("<%= hfSelGroupId.ClientID %>").value == "") {
                        alert("Please Select School")
                        args.set_cancel(true);
                    }
                    else if (document.getElementById("<%= hfSelStuID.ClientID %>").value == "") {
                        alert("Please Select Student")
                        args.set_cancel(true);
                    }
                    else if (document.getElementById("<%= hfStuInsInfoId.ClientID %>").value == "") {
                        alert("Please Select Carrier")
                        args.set_cancel(true);
                    }
                    if (($find("<%= rdpDos.ClientID%>").get_selectedDate() == "") || ($find("<%= rdpDos.ClientID%>").get_selectedDate() == null)) {
                        document.getElementById("<%= hfDateFlag.ClientID %>").value = "N"
                    }
                    else {
                        document.getElementById("<%= hfDateFlag.ClientID %>").value = "Y"
                    }
                    var cbCovidClaims = document.getElementById("<%= cbCovidClaims.ClientID %>");
                    if(cbCovidClaims.checked==true)
                    document.getElementById("<%= hfCovidClaimFlag.ClientID %>").value = "Y";
                    else
                    document.getElementById("<%= hfCovidClaimFlag.ClientID %>").value = "N";
                    
                }


                function rcbSearchStudents_OnClientDropDownOpening(sender, args) {
                    if (document.getElementById("<%= hfSelGroupId.ClientID %>").value == "") {
                        alert("Please Select School before Selecting Student")
                        args.set_cancel(true);
                    }
                }
                function rcbSearchStudents_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }
                function ucAttachmentClose() {
                    var ClmHdrId = document.getElementById("<%= lblClmXMLValue.ClientID %>").innerHTML;
                    var ArTxnId = document.getElementById("<%= hfPMARTxnID.ClientID %>").value;
                    var AttachCount = document.getElementById("<%= hfAttCount.ClientID %>").value;
                    var stu_ins_info_id = document.getElementById("<%= hfStuInsInfoId.ClientID %>").value
                    PageMethods.AttachCloseARTxns(ClmHdrId, ArTxnId, AttachCount, stu_ins_info_id, AttachCloseARTxnsSuccess, AttachCloseARTxnsFailure)

                    function AttachCloseARTxnsSuccess(Resultvalue) {
                        if (Resultvalue.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= lblClmXMLValue.ClientID %>").innerHTML = ""
                            document.getElementById("<%= hfPMARTxnID.ClientID %>").value = ""
                            document.getElementById("<%= hfAttCount.ClientID %>").value = ""
                            document.getElementById("<%= hfSelGroupId.ClientID %>").value = ""
                            document.getElementById("<%= hfStuInsInfoId.ClientID %>").value = ""
                            document.getElementById("<%= hfSelStuID.ClientID %>").value = ""
                            document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = ""
                            $find("<%= rcbPMGroup.ClientID %>").clearSelection();
                            $find("<%= rcbSearchStud.ClientID %>").clearSelection();
                            $find("<%= rcbMapCarCarrierName.ClientID %>").clearSelection();
                            $find("<%= rdpDos.ClientID %>").clear();
                            document.getElementById("cbCovidClaims").checked = false;                            
                            $find("<%= rgARQueue.ClientID %>").get_masterTableView().rebind();
                        }
                        else {
                            alert(Resultvalue);
                        }
                    }
                    function AttachCloseARTxnsFailure(result) {
                        alert(result.get_message());
                    }

                }



                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

                function rcbMapCarCarrierName_OnClientItemRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["match"] = sender.get_text();
                    args.get_context()["StuID"] = document.getElementById("<%= hfSelStuID.ClientID %>").value;

                }

                function rcbMapCarCarrierName_OnClientItemsRequested(sender, args) {

                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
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
                                    alert("Problem in getting carrier name. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }


                }

                function rcbMapCarCarrierName_OnClientSelectedIndexChanged(sender, args) {

                    if (sender.get_highlightedItem() != null) {
                        document.getElementById("<%=hfStuInsInfoId.clientID %>").value = sender.get_highlightedItem().get_value();
                    }


                }


                function rcbMapCarCarrierName_OnClientKeyPressing(sender, args) {

                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }

                }

                function rcbMapCarCarrierName_OnClientDropDownOpening(sender, args) {
                    if (document.getElementById("<%= hfSelStuID.ClientID %>").value == "") {
                        alert("Please Select Student before Selecting Carrier")
                        args.set_cancel(true);
                    }



                }



                function rcbPMGroup_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfSelGroupId.ClientID %>").value = ""
                        $find("<%= rcbSearchStud.ClientID %>").clearSelection();
                        $find("<%= rcbSearchStud.ClientID %>").clearItems();
                        $find("<%= rcbMapCarCarrierName.ClientID %>").clearSelection();
                        $find("<%= rcbMapCarCarrierName.ClientID %>").clearItems();
                        document.getElementById("<%= hfStuInsInfoId.ClientID %>").value = "";
                        document.getElementById("<%= hfSelStuID.ClientID %>").value = "";
                        if ($find("rgARQueue").get_masterTableView().get_dataItems().length > 0) {
                            $find("<%= rgARQueue.ClientID %>").get_masterTableView().rebind();
                        }
                    }
                }

                function rcbMapCarCarrierName_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfStuInsInfoId.ClientID %>").value = "";

                    }
                }

                function rcbSearchStudents_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rcbMapCarCarrierName.ClientID %>").clearSelection();
                        $find("<%= rcbMapCarCarrierName.ClientID %>").clearItems();
                        document.getElementById("<%= hfStuInsInfoId.ClientID %>").value = "";
                        document.getElementById("<%= hfSelStuID.ClientID %>").value = "";

                    }
                }

                 function ucSelectedStudentDetails(SelStuID) {
                        wsPMSystem.GetStudentName(SelStuID,
                            function GetStudentNameSuccess(result) {
                                if (result.split("|")[0] == "SUCCESS") {
                                     $find("<%= rcbSearchStud.ClientID %>").set_text(result.split("|")[1]);
                                    document.getElementById("<%= hfSelStuID.ClientID %>").value = SelStuID;
                                     $find("<%= rcbSearchStud.ClientID %>").set_value(SelStuID);
                                }
                                else 
                                         alert("Problem in getting Student Name. Please contact administrator");
                                 },
                            function GetStudentNameFailure() {
                                      alert("Problem in getting Student Name. Please contact administrator");
                                  });
                            return false;   
                    }

                    function imgFindStudent_OnClientClick(sender, e) {
                        if (document.getElementById("<%= hfSelGroupId.ClientID %>").value == "") {
                            alert("Please Select School before Selecting Student")
                            return false;
                        }
                        ucSelectStudentName(document.getElementById("<%= hfSelGroupId.ClientID %>").value);
                        return false;
                    }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblInboundAttach" runat="server" width="100%">
            <tr>
                <td style="width: 100%">
                    <table id="tblFilter" runat="server" width="100%">
                        <tr>
                            <td style="width: 22%">
                                <asp:Label ID="lblgrpName" runat="server" Text="School: ">
                                </asp:Label>
                            </td>
                            <td style="width: 22%">
                                <asp:Label ID="lblStudentID" runat="server" Width="40px" Text="Student: ">
                                </asp:Label>
                            </td>
                            <td style="width: 24%">
                                <asp:Label ID="lblCarrier" runat="server" Text="Carrier: ">
                                </asp:Label>
                            </td>                            
                             <td style="width: 20%">
                                   <table width="100%">
                                        <tr>
                                            <td style="width: 35%">
                                                <asp:Label ID="lblDoshdr" runat="server" Text="DOS: ">
                                                </asp:Label>
                                           </td>
                                            <td align="center" style="width: 25%">
                                                <asp:Label ID="lblCovidClaim" runat="server" Text="Covid Claim?">
                                    </asp:Label>
                                            </td>
                                            <td style="width:40%"></td>
                                        </tr>
                                    </table>
                                </td>
                        </tr>
                        <tr>
                            <td style="width: 22%">
                                <telerik:RadComboBox ID="rcbPMGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=" "
                                    Width="85%" DropDownWidth="350px" EnableLoadOnDemand="true" TabIndex="1" MarkFirstMatch="true"
                                    OnClientItemsRequesting="rcbPMGroup_OnClientItemsRequesting" Filter="StartsWith"
                                    OnClientSelectedIndexChanged="rcbPMGroup_SelectedIndexChanged" OnClientItemsRequested="rcbPMGroup_OnClientItemsRequested"
                                    ChangeTextOnKeyBoardNavigation="true" OnClientTextChange="rcbPMGroup_OnClientTextChange"
                                    OnClientDropDownOpening="rcbPMGroup_OnClientDropDownOpening" OnClientKeyPressing="rcbPMGroup_OnClientKeyPressing"
                                    AutoPostBack="false" HighlightTemplatedItems="true">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 270px;">
                                                    <asp:Label ID="lblGroupName" runat="server" Text="Name"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate> 
                                                                                        <table>
                                                                                           <tr>
                                                                                             <td align="left" style="width: 80px;">
                                                                                                  #= Attributes.grpnum #  
                                                                                               </td>
                                                                                             <td align="left" >
                                                                                              #= Text #   
                                                                                             </td>
                                                                                            </tr>
                                                                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetGroups">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblReqGroup" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                 <asp:ImageButton ID="imgSearch" runat="server" ImageUrl="~/Picture/FindImage.jpg" 
                                        Width="18px" Height="18px" CssClass="SearchIcon" OnClientClick="return imgFindStudent_OnClientClick(this,event);" />
                            </td>
                            <td style="width: 22%">
                                <telerik:RadComboBox ID="rcbSearchStud" runat="server" Width="85%" TabIndex="2" AppendDataBoundItems="true"
                                    EmptyMessage=" " DataTextField="name" DataValueField="ptyStuID" Filter="StartsWith"
                                    MarkFirstMatch="true" HighlightTemplatedItems="true" AutoPostBack="false" DropDownWidth="270px"
                                    EnableLoadOnDemand="true" OnClientItemsRequesting="rcbSearchStudents_OnClientItemsRequesting"
                                    OnClientKeyPressing="rcbSearchStudents_OnClientKeyPressing" OnClientDropDownOpening="rcbSearchStudents_OnClientDropDownOpening"
                                    OnClientItemsRequested="rcbSearchStudents_OnClientItemsRequested" OnClientTextChange="rcbSearchStudents_OnClientTextChange"
                                    OnClientSelectedIndexChanged="rcbSearchStudents_OnClientSelectedIndexChanged">
                                    <WebServiceSettings Path="../wsBackStage.asmx" Method="GetStudents">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblStudentReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                            <td style="width: 24%">
                                <telerik:RadComboBox ID="rcbMapCarCarrierName" runat="server" EnableLoadOnDemand="true"
                                    Filter="StartsWith" Height="200px" AutoPostBack="false" MarkFirstMatch="true"
                                    TabIndex="3" OnClientDropDownOpening="rcbMapCarCarrierName_OnClientDropDownOpening"
                                    HighlightTemplatedItems="true" Width="90%" DropDownWidth="700px" OnClientKeyPressing="rcbMapCarCarrierName_OnClientKeyPressing"
                                    OnClientItemsRequesting="rcbMapCarCarrierName_OnClientItemRequesting" OnClientSelectedIndexChanged="rcbMapCarCarrierName_OnClientSelectedIndexChanged"
                                    OnClientItemsRequested="rcbMapCarCarrierName_OnClientItemsRequested" DropDownAutoWidth="Disabled"
                                    OnClientTextChange="rcbMapCarCarrierName_OnClientTextChange">
                                    <HeaderTemplate>
                                        <table width="100%" style="table-layout: fixed; white-space: nowrap">
                                            <tr>
                                                <td align="left" style="width: 53%; white-space: nowrap">
                                                    <asp:Label ID="lblMapCarCarrier" runat="server" Text="Carrier"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 24%; white-space: nowrap">
                                                    <asp:Label ID="lblMapCarAddress" runat="server" Text="Address"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 9%; white-space: nowrap">
                                                    <asp:Label ID="lblMapCarCity" runat="server" Text="City"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 7%; white-space: nowrap">
                                                    <asp:Label ID="lblMapCarState" runat="server" Text="State"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 7%; white-space: nowrap">
                                                    <asp:Label ID="lblMapCarZip" runat="server" Text="Zip"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                        <table width="100%"  style="table-layout: fixed;white-space: nowrap">
                                                            <tr>
                                                                <td  valign="top" align="left"  style="width: 53%; white-space: nowrap">
                                                                #= Text #
                                                                </td>
                                                            <td valign="top" align="left" style="width: 24%; white-space: nowrap" >
                                                                #= Attributes.address_1 #     
                                                                </td>
                                                                <td valign="top" align="left" style="width: 9%; white-space: nowrap">
                                                                #= Attributes.city #     
                                                                </td>
                                                                <td valign="top" align="left" style="width: 7%; white-space: nowrap">
                                                                #= Attributes.state #     
                                                                </td>
                                                                <td valign="top" align="left" style="width: 7%; white-space: nowrap" >
                                                                #= Attributes.zip #     
                                                                </td>                                                                                        
                                                            </tr>
                                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="PMInboundCorrespondence.aspx" Method="GetCarrierName">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblCarrierReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                            <td style="width:20%">
                                <table width="100%">
                                    <tr>
                                        <td align="left" style="width: 35%">
                                            <telerik:RadDatePicker ID="rdpDos" runat="server" Width="110px">
                                                <DateInput ID="diDos" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:RequiredFieldValidator ID="rfvDOS" runat="server" ControlToValidate="rdpDos"
                                                EnableClientScript="true" Display="Dynamic" ForeColor="Red" ValidationGroup="vgGetClm"></asp:RequiredFieldValidator>
                                        </td>
                                        <td align="center" style="width: 25%">
                                                <asp:CheckBox ID="cbCovidClaims" runat="server" cssClass="cbcovid" TabIndex="5" />
                                        </td>
                                        <td align="left" style="width: 40%">
                                            <telerik:RadButton ID="rbGetClaims" runat="server" Text="Get Claims" OnClientClicking="rbGetClaims_OnClientClicking"
                                                TabIndex="6" Width="90px">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr> 
            <tr>
                <td>
                    <telerik:RadGrid ID="rgARQueue" runat="server" AllowSorting="True" Width="100%" DataSourceID="sdsCorrespondence"
                        AllowPaging="false" GroupPanelPosition="Top" AllowFilteringByColumn="true" ResolvedRenderMode="Classic"
                        EnableLinqExpressions="false" AllowMultiRowSelection="true">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgARQueue_OnGridCreated" />
                            <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                        </ClientSettings>
                        <GroupingSettings CaseSensitive="false" />
                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                            EditMode="InPlace" DataKeyNames="claim_no" AllowPaging="false" ClientDataKeyNames="claim_no">
                            <CommandItemTemplate>
                                <table id="tblCmdItemARQueue" runat="server" width="100%">
                                    <tr>
                                        <td align="right" width="92%">
                                            <asp:LinkButton ID="lnkARClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 70%; white-space: nowrap">
                                            <asp:LinkButton ID="lnkARShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="5%" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn UniqueName="SelColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="5%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="Application" DataField="Application_name" SortExpression="Application_name"
                                    DataType="System.String" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" UniqueName="Application_name">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="10%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="DOS " DataField="DateOfService" SortExpression="DateOfService"
                                    DataType="System.DateTime" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                    AutoPostBackOnFilter="true" UniqueName="DateOfService">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Claim # " DataField="claim_no" SortExpression="claim_no"
                                    DataType="System.Int32" FilterControlWidth="67%" CurrentFilterFunction="EqualTo"
                                    AutoPostBackOnFilter="true" UniqueName="claim_no">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="10%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Provider" DataField="provider_name" SortExpression="provider_name"
                                    DataType="System.String" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" UniqueName="provider_name">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="30%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Billed Amount" DataField="total_charge" SortExpression="total_charge"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                    DataType="System.Decimal" DataFormatString="{0:n}" UniqueName="total_charge">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="10%" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="10%" />
                                </telerik:GridBoundColumn>
                                 <telerik:GridBoundColumn HeaderText="Category" DataField="cat_desc" SortExpression="cat_desc"
                                    DataType="System.String" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" UniqueName="cat_desc">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="30%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                </telerik:GridBoundColumn>
                                 <telerik:GridBoundColumn HeaderText="AR Age" DataField="ar_age" SortExpression="ar_age"
                                    DataType="System.Decimal" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" UniqueName="ar_age">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="30%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                </telerik:GridBoundColumn>                                
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsCorrespondence" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT 
                                                ach.amd_clm_hdr_id                                 claim_no
                                                ,TO_CHAR(ach.dos, 'MM-dd-yyyy')                    DateOfService
                                                , ach.stu_id  
                                                , pm_inv_pkg.get_carrier_name(ach.last_sent_ins_car_id, ach.last_sent_pm_ins_car_id, ach.grp_id)  pricarriername
                                                , pm_pkg.get_resource_name(ach.orig_pm_res_id)  provider_name
                                                , pm_inv_pkg.get_clm_charged_amt(ach.amd_clm_hdr_id)    total_charge
                                                , DECODE( ach.claim_source, 'PM', 'HEALTH', 'EMR', 'HEALTH', 'EXTERNAL', 'HEALTH', 'ADS', NVL2(ach.nutrition_visit_id, 'NUTRITION', 'ATHLETIC'), ach.claim_source) Application_name
                                                , pc.description                                    cat_desc
                                                , ROUND(TRUNC(SYSDATE) - pt.first_edi_sent_out_date) ar_age
                                        FROM  
                                               amd_claim_hdrs    ach
                                               JOIN (SELECT amd_clm_hdr_id, stu_ins_info_id, max(AMD_CLM_INS_DET_ID) FROM amd_claim_ins_details GROUP BY amd_clm_hdr_id,stu_ins_info_id)     acid ON ( acid.amd_clm_hdr_id = ach.amd_clm_hdr_id ) 
                                               JOIN student_insurance_info 	sii     ON ( sii.stu_ins_info_id = acid.stu_ins_info_id )
                                               LEFT JOIN (
                                                    pm_Ar_queue_txns	    pt      
                                                    JOIN pm_ar_queue_claims pac     ON ( pac.pm_ar_queue_txn_id =  pt.pm_ar_queue_txn_id AND pac.resolved_org_usr_id IS NULL) 
                                                    JOIN pm_ar_categories	pc      ON ( pc.pm_Ar_cat_id = pt.pm_ar_cat_id )
                                                ) ON ( pt.stu_ins_info_id =  sii.stu_ins_info_id AND ach.amd_clm_hdr_id = pac.amd_clm_hdr_id AND pt.resolved_org_usr_id IS NULL )
                                        WHERE
                                               ach.grp_id = :P_GRP_ID
                                               AND ach.stu_id = :P_STU_ID
                                               AND sii.stu_ins_info_id = :P_STU_INS_INFO_ID  
                                               AND ach.status IN ('RECONCILE','SUBMITTED','COMPLETED')
                                               AND EXISTS ( SELECT 1 FROM amd_claim_details acd WHERE acd.amd_clm_hdr_id = ach.amd_clm_hdr_id AND acd.bill_method = 'I' )
                                               AND 
                                               (
                                                  (:FLAG = 'Y' AND TRUNC(ach.DOS) = :P_DOS) 
                                                    OR 
                                                   :FLAG = 'N'
                                                )
                                               AND
                                               (
			                                        (:P_COVID_CLAIM_FLAG = 'N' AND (ach.cov_clm_bch_id IS NULL AND NOT  EXISTS(SELECT 1 FROM vw_covid_claims where amd_clm_hdr_id = ach.amd_clm_hdr_id))
                                                    )
			                                        OR
			                                        (:P_COVID_CLAIM_FLAG = 'Y' AND(ach.cov_clm_bch_id IS NOT NULL OR  EXISTS(SELECT 1 FROM vw_covid_claims where amd_clm_hdr_id = ach.amd_clm_hdr_id))
			                                        )
		                                        )
                                   
                                       ORDER BY 
                                                ach.dos DESC">
                        <SelectParameters>
                            <asp:ControlParameter Name="P_STU_ID" ControlID="hfSelStuID" DbType="Int32" PropertyName="Value"
                                DefaultValue="0" />
                            <asp:ControlParameter Name="P_STU_INS_INFO_ID" ControlID="hfStuInsInfoId" DbType="Int32"
                                PropertyName="Value" DefaultValue="0" />
                            <asp:ControlParameter Name="P_GRP_ID" ControlID="hfSelGroupId" DbType="Int32" PropertyName="Value"
                                DefaultValue="0" />
                            <asp:Parameter Name="P_DOS" DbType="String" DefaultValue="NULL" />
                            <asp:ControlParameter Name="FLAG" ControlID="hfDateFlag" DbType="String" DefaultValue="N"
                                PropertyName="Value" />
                             <asp:ControlParameter Name="P_COVID_CLAIM_FLAG" ControlID="hfCovidClaimFlag" DbType="String" DefaultValue="N"
                                PropertyName="Value" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <telerik:RadButton ID="rbAttachDoc" runat="server" Text="Attach Document" OnClientClicking="rbAttachDoc_OnClientClicking"
                        AutoPostBack="false">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfSelGroupId" runat="server" />
                    <asp:HiddenField ID="hfSelStuID" runat="server" />
                    <asp:HiddenField ID="hfClmHdrId" runat="server" />
                    <asp:HiddenField ID="hfPMARTxnID" runat="server" />
                    <asp:HiddenField ID="hfAttCount" runat="server" />
                    <asp:HiddenField ID="hfDateFlag" runat="server" />
                    <asp:HiddenField ID="hfStuInsInfoId" runat="server" />
                    <asp:HiddenField ID="hfCovidClaimFlag" runat="server" />
                </td>
            </tr>
             <tr>
                    <td>
                        <uc:ucSelectStudentName ID="ucSelectStudentName" runat="server"/>
                    </td>
                </tr>
        </table>
        <asp:Label ID="lblClmXMLValue" runat="server" Style="display: none;"></asp:Label>
        <div id="divARAttach" runat="server">            
            <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
        </div>
    </div>
    </form>
</body>
</html>
