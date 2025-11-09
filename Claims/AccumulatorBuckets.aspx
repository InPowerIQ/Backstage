<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AccumulatorBuckets.aspx.vb"
    Inherits="Claims_AccumulatorBuckets" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucClaimsPartySearch.ascx" TagName="ucClaimsPartySearch"
    TagPrefix="uc" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Accumulator Buckets -(Select Group or SSN or Effective Date or Termination Date-
        To see all leave both blank) </title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmAccumulatorBuckets" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpAccumulatorBuckets" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramAccumulatorBuckets" runat="server">
    </telerik:RadAjaxManager>
    <asp:HiddenField ID="hfSelGrpID" runat="server" />
    <asp:HiddenField ID="hfSelPtyID" runat="server" />
    <asp:HiddenField ID="hfParam" runat="server" />
    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
    </telerik:RadButton>
    <uc:ucSearchGroup ID="ucSearchGroup" runat="server"></uc:ucSearchGroup>
    <uc:ucClaimsPartySearch ID="ucClaimsPartySearch" runat="server"></uc:ucClaimsPartySearch>
    <table id="tblAccumulatorBuckets" runat="server" style="table-layout: fixed">
        <tr>
            <td>
                <asp:Label ID="lblHdrText" runat="server" Text="Accumulator Buckets"></asp:Label>
            </td>
        </tr>
        <tr>
            <td>
                <table>
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblGroups" runat="server" Text="Group">
                            </asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadComboBox ID="rcbGroupNum" runat="server" DropDownWidth="520" EmptyMessage="Select"
                                EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientItemsRequesting="rcbGroupNum_OnClientItemsRequesting"
                                OnClientItemsRequested="AccumBucket_OnClientItemsRequested" AppendDataBoundItems="true"
                                ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="AccumBucket_OnClientKeyPressing"
                                OnClientDropDownClosed="rcbGroupNum_OnClientDropDownClosed" HighlightTemplatedItems="true"
                                OnClientSelectedIndexChanged="rcbGroupNum_OnClientSelectedIndexChanged" Filter="StartsWith"
                                TabIndex="1" Width="150px">
                                <HeaderTemplate>
                                    <table style="width: 505px">
                                        <tr>
                                            <td style="width: 150px;" align="left">
                                                <asp:Label ID="lblHeaderGroupNum" runat="server" Width="100px" Text="Group Num"></asp:Label>
                                            </td>
                                            <td style="width: 350px;" align="left">
                                                <asp:Label ID="lblHeaderName" runat="server" Width="100px" Text="Name"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                <table style="width: 505px">
                                                    <tr>
                                                        <td style="width: 150px;">
                                                            #= Text #
                                                        </td>
                                                        <td style="width: 350px;">
                                                             #= Attributes.name # 
                                                        </td>
                                                    </tr>
                                                </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbGetGrp">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                            <br />
                                <asp:RequiredFieldValidator ID="rfvGrpName" runat="server" ControlToValidate="rtbGrpName" Display="Dynamic" ForeColor="Red" ValidationGroup="vgAccumBucket" ErrorMessage="Please select group"> </asp:RequiredFieldValidator>
                        </td>
                        <td valign="top">
                            <asp:ImageButton ID="imgSearchGrpnum" runat="server" text="Enter Value Of Find" autopostback="true"
                                ImageUrl="~/Picture/FindImage.jpg" Width="18px" OnClientClick="return imgSearchGrpnum_OnClientClicked(this)" />
                        </td>
                        <td valign="top" >
                            <telerik:RadTextBox ID="rtbGrpName" ReadOnly="true" runat="server" Width="350px"
                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                            <asp:Label ID="lblGrpName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblssn" runat="server" Text="SSN">
                            </asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadComboBox ID="rcbSSN" runat="server" AppendDataBoundItems="true" Width="150px"
                                Height="300" EmptyMessage="Select" DropDownWidth="550px" HighlightTemplatedItems="true"
                                TabIndex="2" EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting"
                                OnClientItemsRequested="AccumBucket_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged"
                                OnClientKeyPressing="AccumBucket_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed" Filter="StartsWith">
                                <HeaderTemplate>
                                    <table width="490px" style="table-layout: fixed;">
                                        <tr>
                                            <td align="left" style="width: 100px;">
                                                <asp:Label ID="lblHdrSSN" runat="server" Text="SSN"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 100px;">
                                                <asp:Label ID="lblHdrMemId" runat="server" Text="Member ID"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 190px;">
                                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 190px;">
                                                <asp:Label ID="lblFName" runat="server" Text="First Name"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                                          <table width="550px" style="table-layout: fixed;">
                                                                           <tr>
                                                                                <td align="left" valign="top" style="width: 100px;">
                                                                                       #= Text #
                                                                                 </td>
                                                                                 <td align="left" valign="top" style="width: 100px;">
                                                                                           #= Attributes.member_id #     
                                                                                 <td>
                                                                                 <td align="left" valign="top" style="width: 190px;">
                                                                                           #= Attributes.name #     
                                                                                 <td>
                                                                                 <td align="left" valign="top" style="width: 190px;">
                                                                                            #= Attributes.first_name #     
                                                                                 </td>
                                                                              </tr>
                                                                              </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="AccumulatorBuckets.aspx" Method="GetrcbSSN">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td valign="top">
                            <asp:ImageButton ID="imgPartySearch" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                ToolTip="Search Employee" OnClientClick="return imgPartySearch_OnClientClicked(this);" />
                        </td>
                         <td valign="top">
                            <telerik:RadTextBox ID="rtbPartyName" ReadOnly="true" runat="server" Width="350px"
                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblMemberId" runat="server" Text="Member ID">
                            </asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadTextBox ID="rtbMemberId" ReadOnly="true" runat="server" Width="150px"
                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblEffectiveDate" runat="server" Text="Effective Date">
                            </asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" Width="110px">
                                <DateInput ID="diEffDate" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    TabIndex="3" runat="server">
                                </DateInput>
                            </telerik:RadDatePicker>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblTerminationDate" Text="Termination Date" runat="server"></asp:Label>
                        </td>
                        <td valign="top">
                            <asp:Label ID="lblTerminationDafdte" runat="server">
                            </asp:Label><telerik:RadDatePicker ID="rdpTerminationDate" Width="110px" runat="server">
                                <DateInput ID="diTermDate" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    TabIndex="4" runat="server">
                                </DateInput>
                            </telerik:RadDatePicker>
                            <br />
                            <asp:CompareValidator ID="cvDate" runat="server" ControlToCompare="rdpEffectiveDate"
                                ControlToValidate="rdpTerminationDate" Operator="GreaterThanEqual" Type="Date"
                                ForeColor="Red" Display="Dynamic" ErrorMessage="Termination Date should be greater than or equal to Effective Date"
                                ValidationGroup="vgAccumBucket">
                            </asp:CompareValidator>
                            <table>
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td>
                                                    <telerik:RadButton ID="rbAccPdf" runat="server" TabIndex="5" Width="100px" AutoPostBack="false"
                                                        ValidationGroup="vgAccumBucket" ToolTip="Enter value for Print" Text="Print" Value="PDF" 
                                                        OnClientClicking="rbReport_OnClientClicking">
                                                    </telerik:RadButton>
                                                </td>
                                                <td>
                                                    <telerik:RadButton ID="rbAccExcel" runat="server" TabIndex="6" Width="100px" AutoPostBack="false"
                                                        ValidationGroup="vgAccumBucket" ToolTip="Enter value for Excel" Text="Excel" Value="EXCEL" 
                                                        OnClientClicking="rbReport_OnClientClicking">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    <telerik:RadScriptBlock ID="rsbAccumulatorBuckets" runat="server">
        <script type="text/javascript">
            var alertFlag = "YES";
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

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function rcbGroupNum_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfSelGrpID.clientID%>").value = sender.get_value();
                    $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                    rcbSSN.clearSelection();
                    rcbSSN.clearItems();
                    $find("<%= rtbPartyName.ClientID %>").set_value("");
                    document.getElementById("<%= hfSelPtyID.ClientID %>").value = "";
                    $find("<%= rtbMemberId.ClientID%>").set_value("");
                }
            }

            function rcbSSN_OnClientItemsRequesting(sender, args) {

                if ($find("<%= rcbSSN.ClientID%>").get_text() != "") {
                    if ($find("<%= rcbSSN.ClientID%>").get_text().length < 4) {
                        args.set_cancel(true);
                    }

                }
               
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["GrpID"] = document.getElementById("<%= hfSelGrpID.clientID%>").value;
            }

            function AccumBucket_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbSSN_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfSelPtyID.clientID%>").value = sender.get_value();
                    $find("<%= rtbPartyName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("FullName"));
                    $find("<%= rtbMemberId.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("member_id"));
                }
            }


            function imgSearchGrpnum_OnClientClicked(sender) {
                ucSearchGroup("", "N");
                return false;
            }

            function ucSearchGroupResult(grpNum, grpID, ACA_REPORT_BASIS, grpname, context) {
                document.getElementById("<%= hfSelGrpID.clientID%>").value = grpID;
                var rcbGroupNum = $find("<%= rcbGroupNum.clientID %>");
                rcbGroupNum.clearItems();
                rcbGroupNum.set_text(grpNum);
                $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                rcbSSN.clearSelection();
                rcbSSN.clearItems();
                document.getElementById("<%= hfSelPtyID.ClientID %>").value = "";
                $find("<%= rtbPartyName.ClientID %>").set_value("");
            }

            function imgPartySearch_OnClientClicked(sender) {
                ucClaimsPartySearch(document.getElementById("<%= hfSelGrpID.clientID%>").value, "ACCUM");
                return false;
            }

            function ucPartySearchReturn(ptyID, fid_ssn, FullName, member_id) {
                document.getElementById("<%= hfSelPtyID.ClientID %>").value = ptyID;
                var rcbSSN = $find("<%= rcbSSN.clientID %>");
                rcbSSN.clearItems();
                rcbSSN.set_text(fid_ssn);
                $find("<%= rtbPartyName.ClientID %>").set_value(FullName);
                $find("<%= rtbMemberId.ClientID%>").set_value(member_id);
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function rcbGroupNum_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbGroupNum_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= hfSelGrpID.clientID%>").value = "";
                    $find("<%= rtbGrpName.ClientID %>").set_value("");
                    var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                    rcbSSN.clearSelection();
                    rcbSSN.clearItems();
                    $find("<%= rtbPartyName.ClientID %>").set_value("");
                    $find("<%= rtbMemberId.ClientID%>").set_value("");
                }
            }

            function rcbSSN_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= hfSelPtyID.ClientID %>").value = "";
                    $find("<%= rcbSSN.clientID %>").set_text("");
                    $find("<%= rtbPartyName.ClientID %>").set_value("");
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

            function AccumBucket_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode=="13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            // Added by Reshma on 11-oct-2016 Start ----------

            function rbReport_OnClientClicking(sender, args) {
                    if ($find("<% = rcbGroupNum.ClientID %>").get_value() == "") {
                        ValidatorEnable(rfvGrpName, true);
                        return false;
                        args.set_cancel(true);
                    }
                    else {
                       
                        var effdate = "";
                        var trdxeffdate = "";
                        if ($find("<%= rdpEffectiveDate.ClientID %>").get_selectedDate() != null) {
                            effdate = $find("<%= rdpEffectiveDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                            trdxeffdate = $find("<%= rdpEffectiveDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                    }
                     var termdate = "";
                        var trdxtermdate = "";
                        if ($find("<%= rdpTerminationDate.ClientID %>").get_selectedDate() != null) {
                            termdate = $find("<%=rdpTerminationDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                            trdxtermdate = $find("<%=rdpTerminationDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            
                    }
                $find("<%= ralpAccumulatorBuckets.ClientID%>").show("<%= tblAccumulatorBuckets.ClientID%>");
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    if (sender.get_value() == "PDF") {

                                        var trdxparam = "+P_GRP_ID=" + document.getElementById("<%= hfSelGrpID.ClientID%>").value + "+P_PTY_ID=" + document.getElementById("<%= hfSelPtyID.ClientID%>").value + "+P_EFF_DATE=" + trdxeffdate + "+P_TERM_DATE=" + trdxtermdate + "+P_FOR_EXCEL=N"; // TRDX
                                        PageMethods.RunAccumulatorBucketsReport(trdxparam, "PDF", RunReportSuccess, RunReportFailure);
                                    }
                                    else {

                                        var trdxparam = "+P_GRP_ID=" + document.getElementById("<%= hfSelGrpID.ClientID%>").value + "+P_PTY_ID=" + document.getElementById("<%= hfSelPtyID.ClientID%>").value + "+P_EFF_DATE=" + trdxeffdate + "+P_TERM_DATE=" + trdxtermdate + "+P_FOR_EXCEL=Y";
                                        PageMethods.RunAccumulatorBucketsReport(trdxparam, "xlsx", RunReportSuccess, RunReportFailure);
                                    }
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    if (sender.get_value() == "PDF") {
                                        var rdfparam = "+p_grp_id=" + document.getElementById("<%= hfSelGrpID.ClientID%>").value + "+p_pty_id=" + document.getElementById("<%= hfSelPtyID.ClientID%>").value + "+p_eff_date=" + effdate + "+p_term_date=" + termdate + "+p_for_excel=N";  //RDF
                                        wsBackStage.GetReportFileName("accum_buckets", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                       var rdfparam = "+p_grp_id=" + document.getElementById("<%= hfSelGrpID.ClientID%>").value + "+p_pty_id=" + document.getElementById("<%= hfSelPtyID.ClientID%>").value + "+p_eff_date=" + effdate + "+p_term_date=" + termdate + "+p_for_excel=Y";  //RDF
                                        wsBackStage.GetReportFileName("accum_buckets", "DELIMITEDDATA_ONLY", rdfparam, RunReportSuccess, RunReportFailure);
                                    }
                                    break;
                                }
                            }
                        }
                    }
                      //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                        if (document.getElementById("<%= hfSelPtyID.ClientID %>").value == "N") {
                            if (sender.get_value() == "PDF") {
                               var rdfparam = "+p_grp_id=" + document.getElementById("<%= hfSelGrpID.ClientID%>").value + "+p_pty_id=" + document.getElementById("<%= hfSelPtyID.ClientID%>").value + "+p_eff_date=" + effdate + "+p_term_date=" + termdate + "+p_for_excel=N" ;  //RDF
                                wsBackStage.GetReportFileName("accum_buckets", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                var trdxparam = "+P_GRP_ID=" + document.getElementById("<%= hfSelGrpID.ClientID%>").value + "+P_PTY_ID=" + document.getElementById("<%= hfSelPtyID.ClientID%>").value + "+P_EFF_DATE=" + trdxeffdate + "+P_TERM_DATE=" + trdxtermdate + "+P_FOR_EXCEL=N"; // TRDX
                                wsBackStage.GetReportFileName("accum_buckets", "DELIMITEDDATA_ONLY", rdfparam, RunReportSuccess, RunReportFailure);
                            }
                        }
                        else {
                            if (sender.get_value() == "PDF") {
                                var trdxparam = "+P_GRP_ID=" + document.getElementById("<%= hfSelGrpID.ClientID%>").value + "+P_PTY_ID=" + document.getElementById("<%= hfSelPtyID.ClientID%>").value + "+P_EFF_DATE=" + trdxeffdate + "+P_TERM_DATE=" + trdxtermdate + "+P_FOR_EXCEL=N"; // TRDX
                                PageMethods.RunAccumulatorBucketsReport(trdxparam, "PDF", RunReportSuccess, RunReportFailure);
                            }
                            else {
                                 var trdxparam = "+P_GRP_ID=" + document.getElementById("<%= hfSelGrpID.ClientID%>").value + "+P_PTY_ID=" + document.getElementById("<%= hfSelPtyID.ClientID%>").value + "+P_EFF_DATE=" + trdxeffdate + "+P_TERM_DATE=" + trdxtermdate + "+P_FOR_EXCEL=Y";
                                PageMethods.RunAccumulatorBucketsReport(trdxparam, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                       
                    }
                }
               
                

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find('<%=rbfile.ClientID %>').click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                $find("<%= ralpAccumulatorBuckets.ClientID%>").hide("<%= tblAccumulatorBuckets.ClientID%>");
            }

            function RunReportFailure(retval) {
                $find("<%= ralpAccumulatorBuckets.ClientID%>").hide("<%= tblAccumulatorBuckets.ClientID%>");
                alert(retval.get_message());
            }
            function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }

            /// ---- End

        </script>
    </telerik:RadScriptBlock>
    </form>
</body>
</html>
