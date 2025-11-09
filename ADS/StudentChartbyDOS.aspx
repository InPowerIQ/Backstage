<%@ Page Language="VB" AutoEventWireup="false" CodeFile="StudentChartbyDOS.aspx.vb"
    Inherits="ADS_StudentChartbyDOS" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSelectStudent.ascx" TagName="ucSelectStudent" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmStudentChartByDOS" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmStudentChartByDOS" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralStudentChartByDOS" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbStudentChartByDOS" runat="server">
            <script type="text/javascript" language="javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfRecGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbGroup_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfRecGrpID.ClientID %>").value = "";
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
                            var keyCode = evt.charcode || evt.keyCode;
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

                function rcbStudents_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["ShowAll"] = true;
                    args.get_context()["GrpID"] = document.getElementById("<%= hfRecGrpID.ClientID %>").value;
                }

                function rcbStudents_OnClientItemsRequested(sender, args) {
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

                function imgFindStudent_OnClientClick(sender, e) {
                    if (document.getElementById("<%= hfOpenStudentWindowFlag.ClientID %>").value == "Y") {
                        ucSelectStudents(document.getElementById("<%= hfRecGrpID.ClientID %>").value, "Y");
                    }
                    else {
                        document.getElementById("<%= hfOpenStudentWindowFlag.ClientID %>").value = "Y";
                    }
                    return false;
                }

                function ucSelStudentWindowClose() {

                }

                function ucSelectedStudentDetails(SelStuID) {
                    document.getElementById("<%= hfStuID.ClientID %>").value = SelStuID;
                    wsPMSystem.GetStudentName(SelStuID,
                                 function GetStudentNameSuccess(result) {
                                     if (result.split("|")[0] == "SUCCESS") {

                                         $find("<%= rcbStudents.ClientID %>").set_text(result.split("|")[1]);
                                         $find("<%= rcbStudents.ClientID %>").requestItems();

                                     }
                                     else
                                         alert("Problem in getting Student Name. Please contact administrator");
                                 },
                                  function GetStudentNameFailure() {
                                      alert("Problem in getting Student Name. Please contact administrator");
                                  });
                    return false;
                }

                function rcbStudents_OnClientFocus(sender, args) {
                    if (sender.get_text() == "" || sender.get_text() == "Select Student") {
                        document.getElementById("<%= hfStuID.ClientID %>").value = "";
                        sender.set_emptyMessage("");
                    }
                }

                function rcbStudents_OnClientBlur(sender, args) {
                    if (sender.get_text() == "" || sender.get_text() == "Select Student") {
                        document.getElementById("<%= hfStuID.ClientID %>").value = "";
                        sender.set_emptyMessage("Select Student");
                    }
                }

                function rcbStudents_OnSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfStuID.ClientID %>").value = sender.get_value();
                    }
                }

                function rcbStudents_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfStuID.ClientID %>").value = "";
                    }
                }

                function rbGenerateReport_OnClientClicking(sender, args) {
                    var FromDate = $find("<%=rdpDateFrom.ClientID%>").get_selectedDate();
                    var ToDate = $find("<%=rdpToDate.ClientId %>").get_selectedDate();             

                    if (!Page_ClientValidate("vgTopProvider")) {
                        args.set_cancel(true);
                    }
                    else if (StuID != "" && FromDate != null && ToDate != null) {
                        $find("<%= ralStudentChartByDOS.ClientID %>").show("<%=tblStudentChartByDOS.ClientID %>");
                        var GrpNum = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_text();
                        var StuID = document.getElementById("<%= hfStuID.ClientID %>").value;
                        var StuName = $find("<%= rcbStudents.ClientID %>").get_text();
                        var LastFirstName = StuName.split("(")[0];
                        var studentID = StuName.split("(")[1].replace(")", "").trim();
                        var LastName = LastFirstName.split(",")[0].trim().charAt(0);
                        var FirstName = LastFirstName.split(",")[1].trim().charAt(0);
                        var MergeName = FirstName + LastName;
                        var RandomNum = Math.floor(1000 + Math.random() * 1000).toString();
                        var filenameformat = GrpNum + "_" + studentID + "_" + MergeName + "_" + FromDate.format("MM-dd-yyyy") + "_" + ToDate.format("MM-dd-yyyy");
                        PageMethods.runReport(StuID, FromDate.format("dd-MMM-yyyy"), ToDate.format("dd-MMM-yyyy"),filenameformat, RunReportSuccess, RunReportFailure);
                    }

                    function RunReportSuccess(retVal) {
                        if (retVal.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfFileName.ClientID %>").value = retVal.split("|")[1];                            
                            $find("<%=rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retVal.split("|")[1]);
                        }
                        $find("<%= ralStudentChartByDOS.ClientID %>").hide("<%=tblStudentChartByDOS.ClientID %>");
                    }

                    function RunReportFailure(retVal) {
                        $find("<%= ralStudentChartByDOS.ClientID %>").hide("<%=tblStudentChartByDOS.ClientID %>");
                        alert(retVal.get_message());
                    }
                  
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblStudentChartByDOS" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" width="95px">
                                <asp:Label ID="lblGroup" runat="server" Text="Group" wrap="false">
                                </asp:Label>
                            </td>
                            <td valign="top" width="150px">
                                <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td valign="top" width="280px">
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="350px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td style="width: 95px;" valign="top">
                                <asp:Label ID="lblStudent" runat="server" Text="Student Name: "></asp:Label>
                            </td>
                            <td width="50px" valign="top">
                                <asp:ImageButton ID="imgFindStudent" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    Width="18px" Height="18px" OnClientClick="return imgFindStudent_OnClientClick(this,event);" />
                            </td>
                            <td style="width: 300px;" valign="top">
                                <telerik:RadComboBox ID="rcbStudents" runat="server" AppendDataBoundItems="true"
                                    EmptyMessage="Select Student" ShowToggleImage="false" DataTextField="name" DataValueField="ptyStuID"
                                    Width="250px" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbStudents_OnClientItemsRequesting" TabIndex="2"
                                    OnClientItemsRequested="rcbStudents_OnClientItemsRequested" OnClientBlur="rcbStudents_OnClientBlur"
                                    OnClientSelectedIndexChanged="rcbStudents_OnSelectedIndexChanged" OnClientFocus="rcbStudents_OnClientFocus"
                                    HighlightTemplatedItems="false" MarkFirstMatch="true" OnClientDropDownClosed="rcbStudents_OnClientDropDownClosed"
                                    EnableTextSelection="false">
                                    <WebServiceSettings Path="../wsBackStage.asmx" Method="GetStudents">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblStu" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvStu" runat="server" ErrorMessage="<br/> Please select student "
                                    Font-Size="Smaller" ForeColor="Red" ControlToValidate="rcbStudents" Display="Dynamic"
                                    ValidationGroup="vgTopProvider" >
                                </asp:RequiredFieldValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="95px" valign="top">
                                <asp:Label ID="lblDateFrom" runat="server" Text=" DOS From"></asp:Label>
                            </td>
                            <td valign="top" width="150px">
                                <telerik:RadDatePicker ID="rdpDateFrom" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    MinDate="01-01-1800" MaxDate="01-01-3000" Width="100px">
                                    <DateInput ID="diDateFrom" runat="server" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvDateFrom" runat="server" ControlToValidate="rdpDateFrom"
                                    Display="Dynamic" ErrorMessage="<br/> Please select DOS From" ForeColor="Red"
                                    ValidationGroup="vgTopProvider">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" width="46px">
                                <asp:Label ID="lblToDate" runat="server" Text="DOS To">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    MinDate="01-01-1800" MaxDate="01-01-3000" Width="100px">
                                    <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="4">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblmandTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                    Display="Dynamic" ErrorMessage="<br/> Please select DOS To" ForeColor="Red" ValidationGroup="vgTopProvider">
                                </asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvTo" runat="server" ControlToValidate="rdpToDate" Display="Dynamic"
                                    ControlToCompare="rdpDateFrom" Operator="GreaterThanEqual" ErrorMessage=" <br/> DOS To should be greater than DOS From"
                                    ForeColor="Red" ValidationGroup="vgTopProvider"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="510px">
                                <table align="center">
                                    <tr>
                                        <td valign="top">
                                            <telerik:RadButton ID="rbGenerateReport" runat="server" Text="Generate Report" ValidationGroup="vgTopProvider"
                                                ToolTip="Generate Report" TabIndex="5" AutoPostBack="false" OnClientClicking="rbGenerateReport_OnClientClicking"
                                                Width="110px">
                                            </telerik:RadButton>
                                            <asp:HiddenField ID="hfParam" runat="server" />
                                            <asp:HiddenField ID="hfFileName" runat="server" />
                                            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <asp:HiddenField ID="hfRecGrpID" runat="server" />
                                        <asp:HiddenField ID="hfStuID" runat="server" />
                                        <asp:HiddenField ID="hfOpenStudentWindowFlag" runat="server" Value="Y" />
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <uc:ucSelectStudent ID="ucSelectStudent" runat="server" />
    </div>
    </form>
</body>
</html>
