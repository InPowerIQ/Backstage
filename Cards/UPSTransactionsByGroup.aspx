<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UPSTransactionsByGroup.aspx.vb"
    Inherits="Cards_UPSTransactionsByGroup" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
    </style>
</head>
<body>
    <form id="frmUPSTransactionsByGroup" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmUPSTransactionsByGroup" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpUPSTransactionsByGroup" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramUPSTransactionsByGroup" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblUPSTransactionsByGroup">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblUPSTransactionsByGroup" LoadingPanelID="ralpUPSTransactionsByGroup" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnRebindData">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblUPSTransactionsByGroup" LoadingPanelID="ralpUPSTransactionsByGroup" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbUPSTransactionsByGroup" runat="server">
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

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function Group_SelectedIndexChange(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        var grp_id = sender.get_selectedItem().get_value();
                        document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                        $find("<%= rcbReportingLocation.ClientID %>").clearSelection();
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                        document.getElementById("<%= hfRepLocID.ClientID %>").value = 0;
                    }
                }

                function Group_DropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        var combo = $find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup");
                        combo.clearSelection();
                        combo.get_items().clear();
                        combo.commitChanges();
                        $find("<%= rcbReportingLocation.ClientID %>").clearSelection();
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                        document.getElementById("<%= hfRepLocID.ClientID %>").value = 0;
                       
                    }
                }

                function cvGroup_ClientValidationFunction(sender, args) {
                    var rcbGroup = $find(sender.id.replace("cvGroup", "ucGroupForGrid_rcbGroup"));
                    var hfGrpID = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    if (hfGrpID == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rcbReportingLocation_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    args.get_context()["rep_loc_id"] = document.getElementById("<%= hfRepLocID.ClientID %>").value;
                }

                function rcbReportingLocation_OnClientItemsRequested(sender, args) {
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

                function rcbReportingLocation_OnClientSelectedIndexChanging(sender, args) {
                    args.get_item().get_attributes().getAttribute("rep_loc_code");
                }

                function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbDescription.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        document.getElementById("<%= hfRepLocID.ClientID %>").value = sender.get_value();
                    }
                }

                function rcbReportingLocation_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                        document.getElementById("<%= hfRepLocID.ClientID %>").value = 0;
                    }
                }

                function rcbReportingLocation_OnClientDropDownOpening(sender, args) {
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                        alert("Please Select Group");
                        args.set_cancel(true);
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rgParticipants_OnGridCreated(sender, args) {
                    var decidedHt = 250;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 5 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function rbCreateTxns_OnClientClicking(sender, args) {
                    var rgParticipants = $find('<%=rgParticipants.ClientID %>').get_masterTableView();
                    if (rgParticipants.get_selectedItems().length == 0) {
                        alert("Please select atleast one record ");
                        args.set_cancel(true);
                    }
                }

           
            </script>
        </telerik:RadScriptBlock>
        <table id="tblUPSTransactionsByGroup" runat="server" width="100%">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td width="120px" valign="top">
                                            <asp:Label ID="lblGrp" runat="server" Text="Group"></asp:Label>
                                        </td>
                                        <td width="150px" valign="top">
                                            <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                            <asp:CustomValidator ID="cvGroup" runat="server" Display="Dynamic" ErrorMessage="Please select a Group"
                                                Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="" ValidateEmptyText="true"
                                                ValidationGroup="valGetParticipants" ForeColor="Red" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblGroup" runat="server" SkinID="NoBold" ForeColor="Red" Text="*"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="400px"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblReportingLocation" runat="server" Text="Location(Optional)"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbReportingLocation" runat="server" MarkFirstMatch="true"
                                                Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                                AppendDataBoundItems="true" Width="150px" DropDownWidth="400px" EnableLoadOnDemand="true"
                                                AutoPostBack="false" OnClientKeyPressing="OnClientKeyPressing" EmptyMessage=""
                                                OnClientItemsRequesting="rcbReportingLocation_OnClientItemsRequesting" OnClientSelectedIndexChanging="rcbReportingLocation_OnClientSelectedIndexChanging"
                                                OnClientItemsRequested="rcbReportingLocation_OnClientItemsRequested" TabIndex="2"
                                                OnClientSelectedIndexChanged="rcbReportingLocation_OnClientSelectedIndexChanged"
                                                OnClientDropDownClosed="rcbReportingLocation_OnClientDropDownClosed" OnClientDropDownOpening="rcbReportingLocation_OnClientDropDownOpening">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px">
                                                                <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 200px">
                                                                <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                           <table>
                                                              <tr>
                                                                <td align="left" style="width:100px">
                                                                        #= Text #
                                                                </td>
                                                                <td align="left" style="width:200px">
                                                                        #= Attributes.description #
                                                               </td>                                                            
                                                             </tr>
                                                          </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="~/wsCards.asmx" Method="GetReportingLocation">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbDescription" runat="server" ReadOnly="true" Width="400px"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblAsOfDate" runat="server" Text="As of date ">
                                            </asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                                DateInput-DisplayDateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="105px">
                                                <DateInput ID="DateInput1" runat="server" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblAsOfDateStar" runat="server" SkinID="NoBold" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvAsOfDate" runat="server" ErrorMessage="<br/>Please select As of date"
                                                ForeColor="Red" ControlToValidate="rdpAsOfDate" Display="Dynamic" ValidationGroup="valGetParticipants"
                                                Font-Bold="false" Font-Size="8pt">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td>
                                            <asp:HiddenField ID="hfGrpID" runat="server" />
                                            <asp:HiddenField ID="hfRepLocID" runat="server" Value="0" />
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td width="750px" align="right">
                                            <telerik:RadButton ID="rbGetParticipants" runat="server" TabIndex="4" ValidationGroup="valGetParticipants"
                                                Text="Get Participants">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgParticipants" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                    AllowMultiRowSelection="true" AllowFilteringByColumn="false">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgParticipants_OnGridCreated" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="PLN_PRT_ID" CommandItemDisplay="None">
                                        <CommandItemSettings RefreshText="" />
                                        <Columns>
                                            <telerik:GridClientSelectColumn HeaderText="Sel?" HeaderStyle-Width="35px" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Center" ItemStyle-Width="35px" HeaderStyle-Font-Bold="true"
                                                ItemStyle-Wrap="false">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                                HeaderText="Last Name" SortExpression="NAME" UniqueName="NAME" FilterControlWidth="70%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="MIDDLE_INITIAL" FilterControlAltText="Filter MIDDLE_INITIAL column"
                                                HeaderText="MI" SortExpression="MIDDLE_INITIAL" UniqueName="MIDDLE_INITIAL" FilterControlWidth="70%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="FIRST_NAME" FilterControlAltText="Filter FIRST_NAME column"
                                                HeaderText="First Name" SortExpression="FIRST_NAME" UniqueName="FIRST_NAME" FilterControlWidth="70%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="FID_SSN" FilterControlAltText="Filter FID_SSN column"
                                                HeaderText="SSN" SortExpression="FID_SSN" UniqueName="FID_SSN" FilterControlWidth="70%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                             <telerik:GridBoundColumn DataField="member_id" FilterControlAltText="Filter member_id column"
                                                HeaderText="Member ID" SortExpression="member_id" UniqueName="member_id" FilterControlWidth="70%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="effective_date" DataType="System.DateTime" FilterControlAltText="Filter effective_date column"
                                                HeaderText="Effective Date" SortExpression="effective_date" UniqueName="effective_date"
                                                DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="70%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="termination_date" DataType="System.DateTime"
                                                FilterControlWidth="70%" FilterControlAltText="Filter termination_date column"
                                                DataFormatString="{0:MM-dd-yyyy}" HeaderText="Term Date" SortExpression="termination_date"
                                                UniqueName="termination_date">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsPlanParticipants" runat="server" ProviderName="System.Data.OracleClient">
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <asp:Button ID="btnRebindData" runat="server" Style="display: none;" />
                            </td>
                        </tr>
                    </table>
                    <table width="100%">
                        <tr>
                            <td align="right" width="100%">
                                <telerik:RadButton ID="rbCreateTxns" runat="server" TabIndex="5" Text="Create Txns"
                                    OnClientClicking="rbCreateTxns_OnClientClicking" Visible="true">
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
