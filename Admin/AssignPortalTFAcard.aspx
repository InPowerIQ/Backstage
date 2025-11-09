<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AssignPortalTFAcard.aspx.vb"
    Inherits="Admin_AssignPortalTFAcard" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formTFACard" runat="server">
        <telerik:RadScriptManager ID="rsmTFAgrid" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpTFAgrid" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramTFAgrid" runat="server">
            <ClientEvents OnRequestStart="ramTFAgrid_OnRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblTFAgrid">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblTFAgrid" LoadingPanelID="ralpTFAgrid" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbTFAgrid" runat="server">
            <script type="text/javascript">
                var AlertFlag = "YES";

                // For all textbox controls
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

                function pageLoad() {
                    showHideTFAtable($find("rcbTFAProcess").get_value())
                    changeButtonText($find("rcbGenPrintCardType").get_value())
                }

                function ramTFAgrid_OnRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbGenerate") >= 0) {

                    }
                    else if (args.get_eventTarget().indexOf("lnkPrint") >= 0) {
                        args.set_enableAjax(false);
                    }
                }

                function rcbTFAProcess_OnClientSelectedIndexChanged(sender, args) {
                    showHideTFAtable(sender.get_value())
                }

                function showHideTFAtable(selValue) {
                    if (selValue == "GENERATE_PRINT") {
                        document.getElementById("<%= tblTFAGeneratePrint.ClientID %>").style.display = "inline";
                        document.getElementById("<%= tblTFAAssignDeactivate.ClientID %>").style.display = "none";
                        document.getElementById("<%= trPrintCard.ClientID %>").style.display = "inline";
                        document.getElementById("<%= trGridCard.ClientID %>").style.display = "none";
                    }
                    else {
                        document.getElementById("<%= tblTFAGeneratePrint.ClientID %>").style.display = "none";
                        document.getElementById("<%= tblTFAAssignDeactivate.ClientID %>").style.display = "inline";
                        document.getElementById("<%= trPrintCard.ClientID %>").style.display = "none";
                        document.getElementById("<%= trGridCard.ClientID %>").style.display = "inline";
                    }
                }

                function rcbGenPrintCardType_OnClientSelectedIndexChanged(sender, args) {
                    changeButtonText(sender.get_value())
                }

                function changeButtonText(selValue) {
                    if (selValue == "PRINT") {
                        $find("<%= rbGenerate.ClientID %>").set_text("Print");
                    }
                    else {
                        $find("<%= rbGenerate.ClientID %>").set_text("Generate");
                    }
                }

                function rcbUsername_onClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                            sender.set_value(sender.get_highlightedItem().get_value());
                            sender.commitChanges();
                        }
                    }
                }

                function rcbUsername_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["InternalUserFlag"] = $find("<%= rcbUserType.ClientID %>").get_value();
                }

                function rcbUsername_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                item.select();
                            }
                            sender.commitChanges();
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (AlertFlag == "YES") {
                                AlertFlag = "NO";
                                alert("Session Expired");
                                return false;
                            }
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (AlertFlag == "YES") {
                                    AlertFlag = "NO";
                                    alert("Problem in getting User Name. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }
                }

                function OnClientGridCreated(sender, args) {

                    var browserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }

                    var otherCtrlHt = 135;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (sender.get_id() == "rgPrintCard") {
                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                        if ($find("rgPrintCard").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgPrintCard").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    if (sender.get_id() == "rgTFAGridCard") {
                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                        if ($find("rgTFAGridCard").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgTFAGridCard").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }


                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }     
                
                //pagemethod calling for report when lnkPrint button was clicked
                function lnkPrint_OnClientClick(index) {                      
                    var rgPrntCrd = $find("<%= rgPrintCard.ClientID %>").get_masterTableView();
                    rgPrntCrd.clearSelectedItems();
                    rgPrntCrd.get_dataItems()[index].set_selected(true);
                    $find("<%= ralpTFAgrid.ClientID %>").show("<%= tblTFAgrid.ClientID %>");
                    var ParamList = "+P_TFA_GRD_CRD_BCH_ID=" + $find("<%= rgPrintCard.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("tfa_grd_crd_bch_id") + "+P_TFA_GRD_CRD_HDR_ID=";
                    PageMethods.RunGridCardReport(ParamList, RunReportSuccess, RunReportFailure);
                    return false;
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpTFAgrid.ClientID %>").hide("<%= tblTFAgrid.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpTFAgrid.ClientID %>").hide("<%= tblTFAgrid.ClientID %>");
                    alert(retval.get_message());
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblTFAgrid" runat="server" width="100%">
                <tr>
                    <td>
                        <table id="tblFilter" runat="server">
                            <tr>
                                <td>
                                    <asp:Label ID="lblTFAProcess" runat="server" Text="Process: "></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbTFAProcess" runat="server" Width="125px" AutoPostBack="true"
                                        TabIndex="1" OnClientSelectedIndexChanged="rcbTFAProcess_OnClientSelectedIndexChanged">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="Assign/Deactivate" Value="ASSIGN_DEACTIVATE" />
                                            <telerik:RadComboBoxItem Text="Generate/Print" Value="GENERATE_PRINT" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                                <td>
                                    <table id="tblTFAGeneratePrint" runat="server" style="display: none">
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblGenPrintCard" runat="server" Text="Type: "></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadComboBox ID="rcbGenPrintCardType" runat="server" Width="95px" AutoPostBack="false"
                                                    TabIndex="2" OnClientSelectedIndexChanged="rcbGenPrintCardType_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="Generate" Value="GENERATE" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Print" Value="PRINT" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td style="padding-left: 6px;">
                                                <asp:Label ID="lblNoOfCard" runat="server" Text="No Of Card: "></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadNumericTextBox ID="rntbNoOfCard" runat="server" Width="60px" MinValue="1"
                                                    TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-DecimalDigits="0">
                                                </telerik:RadNumericTextBox>
                                            </td>
                                            <td style="padding-left: 5px;">
                                                <telerik:RadButton ID="rbGenerate" runat="server" Text="Generate" Width="90px" TabIndex="4">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                                <td>
                                    <table id="tblTFAAssignDeactivate" runat="server">
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblTFAcardStatus" runat="server" Text="TFA Card Status: "></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadComboBox ID="rcbTFAcardStatus" runat="server" Width="115px" TabIndex="5"
                                                    AutoPostBack="false">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" />
                                                        <telerik:RadComboBoxItem Text="ASSIGNED" Value="ASSIGNED" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="DEACTIVATED" Value="DEACTIVATED" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td style="padding-left: 6px;">
                                                <asp:Label ID="lblUserType" runat="server" Text="User: "></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadComboBox ID="rcbUserType" runat="server" Width="145px" TabIndex="6" AutoPostBack="false">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="INTERNAL" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="EXTERNAL" Value="N" Selected="true" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td style="padding-left: 4px;">
                                                <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Record" TabIndex="7"
                                                    Width="90px">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr id="trGridCard" runat="server">
                    <td>
                        <telerik:RadGrid ID="rgTFAGridCard" runat="server" CellSpacing="0" DataSourceID="sdsTFAGridCard"
                            GridLines="None" Width="70%" AllowFilteringByColumn="false" AllowSorting="True">
                            <ValidationSettings ValidationGroup="vgTFAGridCard" />
                            <GroupingSettings CaseSensitive="false" />
                            <ClientSettings>
                                <ClientEvents OnGridCreated="OnClientGridCreated" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <Selecting AllowRowSelect="true" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="TFA_GRD_CRD_HDR_ID" DataSourceID="sdsTFAGridCard"
                                CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                                <CommandItemSettings RefreshText="" />
                                <CommandItemTemplate>
                                    <table id="tblCmItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Assign Portal TFA Card" CommandName="InitInsert" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Assign Portal TFA Card"
                                                    SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">                                              
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                        UniqueName="EditCmdClmn">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="False" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn HeaderStyle-Font-Bold="true" HeaderText="Username" SortExpression="Username"
                                        AutoPostBackOnFilter="true" AllowFiltering="true" DataField="Username" FilterControlAltText="Filter Username column"
                                        UniqueName="Username">
                                        <HeaderStyle Font-Bold="True" Width="30%" HorizontalAlign="Center" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="30%" />
                                        <ItemTemplate>
                                            <asp:Label ID="lblUsername" runat="server" SkinID="NoBold" Text='<%# Eval("Username") %>'></asp:Label>
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <telerik:RadComboBox ID="rcbUsername" runat="server" AppendDataBoundItems="true"
                                                TabIndex="8" DropDownWidth="220px" EmptyMessage="" Width="150px" EnableLoadOnDemand="true"
                                                MarkFirstMatch="true" OnClientKeyPressing="rcbUsername_onClientKeyPressing" DataTextField="username"
                                                DataValueField="port_user_id" Filter="StartsWith" HighlightTemplatedItems="false"
                                                OnClientItemsRequested="rcbUsername_OnClientItemsRequested" OnClientItemsRequesting="rcbUsername_OnClientItemsRequesting"
                                                ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                                                <WebServiceSettings Path="AssignPortalTFAcard.aspx" Method="getPortalUser">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblDes" runat="server" ForeColor="Red" Height="8px" Text=" *" Width="2px"></asp:Label>
                                            <br />
                                            <span style="color: Red">
                                                <asp:RequiredFieldValidator ID="rfvUsername" runat="server" ControlToValidate="rcbUsername"
                                                    Display="Dynamic" ErrorMessage="Please select Username" Font-Size="8pt" InitialValue=""
                                                    ValidationGroup="vgTFAGridCard">
                                                </asp:RequiredFieldValidator>
                                            </span>
                                        </InsertItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblUsername" runat="server" SkinID="NoBold" Text='<%# Eval("Username") %>'></asp:Label>
                                            <asp:HiddenField ID="hfPortUserId" runat="server" Value='<%# Eval("port_user_id") %>' />
                                        </EditItemTemplate>
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderStyle-Font-Bold="true" HeaderText="TFA Card No" FilterControlWidth="70%"
                                        AutoPostBackOnFilter="true" AllowFiltering="true" UniqueName="TFACardNo" DataField="tfa_grd_crd_hdr_id"
                                        FilterControlAltText="Filter tfa_grd_crd_hdr_id column" SortExpression="tfa_grd_crd_hdr_id">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblCardNo" runat="server" SkinID="NoBold" Text='<%# Eval("tfa_grd_crd_hdr_id")%>'></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCardNo" runat="server" SkinID="NoBold" Text='<%# Eval("tfa_grd_crd_hdr_id")%>'></asp:Label>
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbCardNo" runat="server" EnabledStyle-HorizontalAlign="Right"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" DecimalDigits="0" IncrementSettings-InterceptMouseWheel="false"
                                                Type="Number" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0" MaxLength="6"
                                                TabIndex="9" Text='<%# Eval("tfa_grd_crd_hdr_id") %>' Width="85px">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblCardMan" runat="server" ForeColor="Red" Height="8px" Text=" *"
                                                Width="2px"></asp:Label>  
                                            <br />
                                            <span style="color: Red">
                                                <asp:RequiredFieldValidator ID="rfvCardNo" runat="server" ControlToValidate="rntbCardNo"
                                                    Display="Dynamic" ErrorMessage="Please enter Card Number" Font-Size="8pt" ValidationGroup="vgTFAGridCard">
                                                </asp:RequiredFieldValidator>
                                            </span>
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="15%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" SortExpression="EFFECTIVE_DATE"
                                        FilterControlAltText="Filter EFFECTIVE_DATE column" UniqueName="EFFECTIVE_DATE"
                                        HeaderText="Effective Date" DataType="System.DateTime" AutoPostBackOnFilter="true"
                                        FilterControlWidth="80%">
                                        <ItemTemplate>
                                            <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                                SkinID="No Bold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpEffDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE")%>'
                                                Width="100px" AutoPostBack="false" MinDate="01/01/1800" MaxDate="01/01/3000"
                                                DateInput-DateFormat="MM-dd-yyyy">
                                                <DateInput ID="diEffDate" runat="server" TabIndex="10" DisplayDateFormat="MM-dd-yyyy">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblManEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                Display="Dynamic" ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgTFAGridCard"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="18%"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="18%" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderStyle-Font-Bold="true" HeaderText="Status" SortExpression="Status"
                                        AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlAltText="Filter Status column"
                                        DataField="Status" UniqueName="Status">
                                        <HeaderStyle Font-Bold="True" Width="20%" HorizontalAlign="Center" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                                        <ItemTemplate>
                                            <asp:Label ID="lblStatus" runat="server" SkinID="NoBold" Text='<%# Eval("Status")%>'></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbStatus" runat="server" Width="95px" AutoPostBack="false"
                                                TabIndex="11" SelectedValue='<%# Eval("Status") %>'>
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="ASSIGNED" Value="ASSIGNED" />
                                                    <telerik:RadComboBoxItem Text="DEACTIVATE" Value="DEACTIVATED" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <telerik:RadComboBox ID="rcbStatus" runat="server" Width="95px" AutoPostBack="false"
                                                TabIndex="11" SelectedValue='<%# Eval("Status") %>'>
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="ASSIGN" Value="ASSIGNED" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </InsertItemTemplate>
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderStyle-Font-Bold="true" HeaderText="Notes" UniqueName="Notes"
                                        AllowFiltering="false" DataField="Notes" SortExpression="Notes">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="45%" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="45%" />
                                        <ItemTemplate>
                                            <asp:Label ID="lblNotes" runat="server" SkinID="NoBold" Text='<%# Eval("Notes")%>'></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbNotes" runat="server" Width="300px" TextMode="MultiLine" Text='<%# Eval("Notes")%>'
                                                TabIndex="12">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblNotesMan" runat="server" ForeColor="Red" Height="8px" SkinID="NoBold"
                                                Text=" *" Width="2px"></asp:Label>
                                            <br />
                                            <span style="color: Red">
                                                <asp:RequiredFieldValidator ID="rfvNotes" runat="server" ControlToValidate="rtbNotes"
                                                    Display="Dynamic" ErrorMessage="Please enter Notes" Font-Size="8pt" ValidationGroup="vgTFAGridCard">
                                                </asp:RequiredFieldValidator>
                                            </span>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                        </InsertItemTemplate>
                                    </telerik:GridTemplateColumn>
                                </Columns>
                            </MasterTableView>
                            <HeaderStyle Wrap="True" />
                            <ItemStyle Wrap="True" />
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr id="trPrintCard" runat="server">
                    <td>
                        <telerik:RadGrid ID="rgPrintCard" runat="server" CellSpacing="0" DataSourceID="sdsPrintCard"
                            GridLines="None" Width="70%" AllowSorting="True">
                            <ClientSettings>
                                <ClientEvents OnGridCreated="OnClientGridCreated" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <Selecting AllowRowSelect="true" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="tfa_grd_crd_bch_id" ClientDataKeyNames="tfa_grd_crd_bch_id" DataSourceID="sdsPrintCard"
                                CommandItemDisplay="None" AllowMultiColumnSorting="true">
                                <CommandItemSettings RefreshText="" />
                                <Columns>
                                    <telerik:GridTemplateColumn HeaderStyle-Font-Bold="true" HeaderText="Description"
                                        SortExpression="action_desc" UniqueName="action_desc">
                                        <HeaderStyle Font-Bold="True" Width="45%" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="40%" />
                                        <ItemTemplate>
                                            <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("action_desc") %>'></asp:Label>
                                        </ItemTemplate>
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataType="System.DateTime" HeaderStyle-Font-Bold="true"
                                        UniqueName="action_date" SortExpression="action_date" HeaderStyle-VerticalAlign="Top"
                                        HeaderStyle-Width="90px" HeaderText="Creation Time" HeaderStyle-HorizontalAlign="Center"
                                        ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top">
                                        <ItemTemplate>
                                            <asp:Label ID="lblCreatedDate" runat="server" Text='<%# Eval("action_date") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderStyle-Font-Bold="true" HeaderText="Count" SortExpression="action_rec_count"
                                        UniqueName="action_rec_count">
                                        <HeaderStyle Font-Bold="True" Width="8%" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="8%" />
                                        <ItemTemplate>
                                            <asp:Label ID="lblCount" runat="server" SkinID="NoBold" Text='<%# Eval("action_rec_count")%>'></asp:Label>
                                        </ItemTemplate>
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderStyle-Font-Bold="true" HeaderText="Card#" SortExpression="card_serial"
                                        UniqueName="card_serial">
                                        <HeaderStyle Font-Bold="True" Width="16%" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="16%" />
                                        <ItemTemplate>
                                            <asp:Label ID="lblCardSerial" runat="server" SkinID="NoBold" Text='<%# Eval("card_serial")%>'></asp:Label>
                                        </ItemTemplate>
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderStyle-Font-Bold="true" HeaderText="Status" SortExpression="Status"
                                        UniqueName="Status">
                                        <HeaderStyle Font-Bold="True" Width="16%" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="16%" />
                                        <ItemTemplate>
                                            <asp:Label ID="lblStatus" runat="server" SkinID="NoBold" Text='<%# Eval("Status")%>'></asp:Label>
                                        </ItemTemplate>
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn AllowFiltering="false">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="40px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="40px" />
                                        <ItemTemplate>
                                            <asp:LinkButton ID="lnkPrint" runat="server" Text='<%# IIF(Eval("status")="PRINTED","Print","") %>'
                                                 OnClientClick="lnkPrint_OnClientClick"></asp:LinkButton>
                                            <asp:HiddenField ID="hfBatchId" runat="server" Value='<%# Eval("tfa_grd_crd_bch_id") %>' />
                                        </ItemTemplate>
                                    </telerik:GridTemplateColumn>
                                </Columns>
                            </MasterTableView>
                            <HeaderStyle Wrap="True" />
                            <ItemStyle Wrap="True" />
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>
                    </td>       
                    <td>
                        <asp:HiddenField ID="hfParam" runat="server" />
                    </td>
                </tr>
            </table>            
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none">
            </telerik:RadButton>
            <asp:SqlDataSource ID="sdsPortUserName" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
            <asp:SqlDataSource ID="sdsTFAGridCard" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
            <asp:SqlDataSource ID="sdsPrintCard" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
        </div>
    </form>
</body>
</html>
