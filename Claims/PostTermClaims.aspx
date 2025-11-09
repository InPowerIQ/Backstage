<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PostTermClaims.aspx.vb"
    Inherits="Claims_PostTermClaims" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucClaimsPartySearch.ascx" TagName="ucClaimsPartySearch"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Post Term Claims-(Select Group or SSN-To see all leave both blank) </title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formPostTermClaims" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpPostTermClaims" runat="server" />
    <telerik:RadScriptManager ID="rsmPostTermClaims" runat="server" AsyncPostBackTimeout="9000" EnablePageMethods="true" >
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <asp:HiddenField ID="hfSelGrpID" runat="server" />
    <asp:HiddenField ID="hfSelPtyID" runat="server" />
    <asp:HiddenField ID="hfParam" runat="server" />
    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    <uc:ucSearchGroup ID="ucSearchGroup" runat="server"></uc:ucSearchGroup>
    <uc:ucClaimsPartySearch ID="ucClaimsPartySearch" runat="server"></uc:ucClaimsPartySearch>
    <table id="tblPostTermClaims" runat="server">
        <tr>
            <td valign="top">
                <asp:Label ID="lblGroups" runat="server" Text="Group">
                </asp:Label>
            </td>
            <td valign="top">
                <telerik:RadComboBox ID="rcbGroupNum" runat="server" DropDownWidth="520" EmptyMessage=""
                    EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientItemsRequesting="rcbGroupNum_OnClientItemsRequesting"
                    OnClientItemsRequested="PostTermClaim_OnClientItemsRequested" AppendDataBoundItems="true"
                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="PostTermClaim_OnClientKeyPressing"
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
            </td>
            <td valign="top">
                <asp:ImageButton ID="imgSearchGrpnum" runat="server" text="Enter Value Of Find" autopostback="true"
                    ImageUrl="~/Picture/FindImage.jpg" Width="18px" OnClientClick="return imgSearchGrpnum_OnClientClicked(this)" />
            </td>
            <td valign="top">
                <telerik:RadTextBox ID="rtbGrpName" ReadOnly="true" runat="server" Width="350px"
                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
        </tr>
        <tr>
            <td valign="top">
                <asp:Label ID="lblssn" runat="server" Text="SSN">
                </asp:Label>
            </td>
            <td valign="top">
                <telerik:RadComboBox ID="rcbSSN" runat="server" AppendDataBoundItems="true" Width="150px"
                    Height="300" EmptyMessage="" DropDownWidth="670px" HighlightTemplatedItems="true"
                    TabIndex="2" EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting"
                    OnClientItemsRequested="PostTermClaim_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged"
                    OnClientKeyPressing="PostTermClaim_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                    OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed">
                    <HeaderTemplate>
                        <table width="610px" style="table-layout: fixed;">
                            <tr>
                                <td align="left" style="width: 100px;">
                                    <asp:Label ID="lblHdrSSN" runat="server" Text="SSN"></asp:Label>
                                </td>
                                <td align="left" style="width: 120px;">
                                    <asp:Label ID ="lblHdrMemberId" runat="server" Text="Member ID"></asp:Label>
                                </td>
                                <td align="left" style="width: 100px;">
                                    <asp:Label ID="lblHdrPtyNum" runat="server" Text="Party Num"></asp:Label>
                                </td>
                                <td align="left" style="width: 140px;">
                                    <asp:Label ID="lblFName" runat="server" Text="First Name"></asp:Label>
                                </td>
                                <td align="left" style="width: 140px;">
                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                </td>
                            </tr>
                        </table>
                    </HeaderTemplate>
                    <ClientItemTemplate>
                       <table width="610Px" style="table-layout: fixed;">
                             <tr>
                                  <td align="left" valign="top" style="width: 100px;">
                                        #= Text #
                                    </td>
                                    <td align="left" valign="top" style="width: 120px;">
                                         #=  Attributes.member_id #
                                      </td>
                                      <td align="left" valign="top" style="width: 100px;">
                                          #= Attributes.pty_num #     
                                        </td>
                                        <td align="left" valign="top" style="width: 140px;">
                                          #= Attributes.first_name #     
                                        </td>
                                         <td align="left" valign="top" style="width: 140px;">
                                             #= Attributes.name #     
                                          <td>
                           </tr>
                       </table>
                    </ClientItemTemplate>
                    <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbSSN">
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
                <asp:Label ID="lblFromDate" runat="server" Text="From Date">
                </asp:Label>
            </td>
            <td valign="top">
                <telerik:RadDatePicker ID="rdpFromDate" MaxDate="01-01-3000" MinDate="01-01-1800"
                    runat="server" Width="110px">
                    <DateInput ID="diFromDate" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                        TabIndex="3" runat="server">
                    </DateInput>
                </telerik:RadDatePicker>
            </td>
            <td valign="top">
                <asp:Label ID="lblto" Text="To" runat="server"></asp:Label>
            </td>
            <td valign="top">
                <asp:Label ID="lblToDate" runat="server">
                </asp:Label>
                <telerik:RadDatePicker ID="rdpToDate" MaxDate="01-01-3000" MinDate="01-01-1800" runat="server"
                    Width="110px">
                    <DateInput ID="diTodate" DateFormat="MM-dd-yyyy" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                        runat="server">
                    </DateInput>
                </telerik:RadDatePicker>
                <br />
                <asp:CompareValidator ID="cvDate" runat="server" ControlToCompare="rdpFromDate" ControlToValidate="rdpToDate"
                    Operator="GreaterThanEqual" Type="Date" ForeColor="Red" Display="Dynamic" ErrorMessage="To Date should be greater than or equal to From Date"
                    ValidationGroup="vgPostTermClaims">
                </asp:CompareValidator>
            </td>
        </tr>
        <tr>
            <td>
            </td>
            <td>
            </td>
            <td>
            </td>
            <td align="right">
                <telerik:RadButton ID="rbView" runat="server" AutoPostBack="true" Text="View" TabIndex="5"
                    ValidationGroup="vgPostTermClaims" OnClientClicking="rbView_OnClientClicking" >
                </telerik:RadButton>
            </td>
        </tr>
    </table>
    <telerik:RadScriptBlock ID="rsbPostTermClaims" runat="server">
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
                }
            }
        
            function rcbSSN_OnClientItemsRequesting(sender, args) {
                if (sender.get_text() != "") {
                    if (sender.get_text().length < 4) {
                        args.set_cancel(true);
                        return false;
                    }
                }
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["GrpID"] = document.getElementById("<%= hfSelGrpID.ClientID%>").value;
            }
        
            function PostTermClaim_OnClientItemsRequested(sender, args) {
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
                }
            }

            function PostTermClaim_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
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
                ucClaimsPartySearch(document.getElementById("<%= hfSelGrpID.clientID%>").value);
                return false;
            }
        
            function ucPartySearchReturn(ptyID, fid_ssn, FullName) {
                document.getElementById("<%= hfSelPtyID.ClientID %>").value = ptyID;
                var rcbSSN = $find("<%= rcbSSN.clientID %>");
                rcbSSN.clearItems();
                rcbSSN.set_text(fid_ssn);
                $find("<%= rtbPartyName.ClientID %>").set_value(FullName);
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
                    var rcbGroupNum = $find("<%= rcbGroupNum.ClientID %>");
                    rcbSSN.clearSelection();
                    rcbSSN.clearItems();                    
                    $find("<%= rtbPartyName.ClientID %>").set_value("");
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
            
            // Added by Vignesh Babu.S.S on 10-11-2016 To Generate the Report File and Client Validation Checking -- Start
            function rbView_OnClientClicking(sender, args) {    
                if (!Page_ClientValidate("vgPostTermClaims")) {
                    args.set_cancel(true);
                }                
                else {
                    $find('<%= ralpPostTermClaims.ClientID %>').show('<%= tblPostTermClaims.ClientID %>');
                   var paramList = "";
                   var trdxparamList = "";

                    if ($find("<%= rcbGroupNum.ClientID %>").get_text() == "") {
                        document.getElementById("<%= hfSelGrpID.ClientID %>").value = "";
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                    }
                    if ($find("<%= rcbSSN.ClientID%>").get_text() == "") {
                        document.getElementById("<%= hfSelPtyID.ClientID%>").value == "";
                        $find("<%= rtbPartyName.ClientID%>").set_value("");
                    }
                   
                   if (document.getElementById("<%= hfSelGrpID.ClientID %>").value != "") {
                        paramList = "+p_grp_id=" + document.getElementById("<%= hfSelGrpID.ClientID %>").value;  
                        trdxparamList = "+P_GRP_ID=" + document.getElementById("<%= hfSelGrpID.ClientID %>").value;
                   }

                   if (document.getElementById("<%= hfSelPtyID.ClientID%>").value != "") {
                        paramList = paramList + "+p_pty_id=" + document.getElementById("<%= hfSelPtyID.ClientID%>").value;
                        trdxparamList = trdxparamList +  "+P_PTY_ID=" + document.getElementById("<%= hfSelPtyID.ClientID%>").value;
                   }

                   if ($find("<%= rdpFromDate.ClientID %>").get_selectedDate() != null) {
                        paramList = paramList + "+p_start_date=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");    
                   }

                    if ($find("<%= rdpToDate.ClientID %>").get_selectedDate() != null) {
                        paramList = paramList + "+p_end_date=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }                                                        
                   if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                       var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                       var i;
                       for (i = 0; i < radioLength; i++) {
                           if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                               if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                   PageMethods.RunPostTermClaimsReport(trdxparamList, "pdf", RunReportSuccess, RunReportFailure);
                                   break;
                               }
                               else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                   wsBackStage.GetReportFileName("post_term_claims", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                   break;
                               }
                           }
                       }

                   }
                   //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                   else {
                       if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("post_term_claims", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunPostTermClaimsReport(trdxparamList, "pdf", RunReportSuccess, RunReportFailure);
                       }

                   }
               }
            }

            function RunReportSuccess(retval){
                if(retval.split("|")[0] == "SUCCESS"){
                    document.getElementById("<%= hfParam.ClientID %>").value=retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {                   
                    alert(retval.split("|")[1]);
                }
                $find('<%= ralpPostTermClaims.ClientID %>').hide('<%= tblPostTermClaims.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpPostTermClaims.ClientID %>').hide('<%= tblPostTermClaims.ClientID %>');
                alert(retval.get_message())
            }
             function getRadWindow() {
                        var oWindow = null;
                        if (window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                        return oWindow;
                    }
            // -- End
            
        </script>
    </telerik:RadScriptBlock>
    </form>
</body>
</html>
