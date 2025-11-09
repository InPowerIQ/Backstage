<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GuardianEligibleCarriers.aspx.vb"
    Inherits="Admin_GuardianEligibleCarriers" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmGuardEligCarriers" runat="server">
    <telerik:RadScriptManager ID="rsmPortaUser" runat="server">
        <Scripts>
            <telerik:RadScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <telerik:RadScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <telerik:RadScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpGuardEligCarriers" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramGuardEligCarriers" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblGuardEligCarriers">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblGuardEligCarriers" LoadingPanelID="ralpGuardEligCarriers" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbPlanTypes" runat="server">
        <script language="javascript" type="text/javascript">
            var alertFlag = 'YES';

            function pageLoad(sender, args) {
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

            function rgGuardian_OnGridCreated(sender, args) {
                var broseWinHeight = document.body.clientHeight;
                if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }

                var otherCtrlHt = 50;
                var DecidedHt = browserWinHeight - otherCtrlHt;
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                    args.set_cancel(true);
                }
            }

            function rcbPtyNum_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbPtyNum_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    var lblPtyName = document.getElementById(sender.get_id().replace("rcbPtyNum", "lblPtyName"));
                    var setPtyName = sender.get_selectedItem().get_attributes().getAttribute("name");
                    lblPtyName.innerHTML = setPtyName;
                }
                Page_ClientValidate('vgGuardian');
            }

            function rcbPtyNum_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById(sender.get_id().replace("rcbPtyNum", "lblPtyName")).innerHTML = "";
                }
            }

            function rcbPtyNum_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbPtyNum_OnClientItemsRequested(sender, args) {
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
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("err_msg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            function cvPtyNum_ClientValidationFunction(sender, args) {
                var rcbPtyNum = $find(sender.id.replace("cvPtyNum", "rcbPtyNum"));
                if (rcbPtyNum.get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblGuardEligCarriers" runat="server" width="800px" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgGuardEligCarriers" runat="server" CellSpacing="0" GridLines="None"
                        AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                        AllowSorting="true" DataSourceID="edsGuardian">
                        <ValidationSettings ValidationGroup="vgGuardian" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgGuardian_OnGridCreated" />
                            <Scrolling AllowScroll="false" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="True" />
                        </ClientSettings>
                        <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                            DataKeyNames="GUAR_ELIG_CAR_ID,PTY_ID" AllowMultiColumnSorting="true">
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Guardian Eligible Carrier"
                                                ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkGuardian" runat="server" Text="Add Guardian Eligible Carrier"
                                                ToolTip="Add Guardian Eligible Carrier" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkGuardianClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkGuardianShowHideFilter" runat="server" Text="Show Filter"
                                                CommandName="ShowFilter" Visible="true">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="EditCommand">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="center" VerticalAlign="Top" Width="50px"
                                        Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top"
                                        Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn HeaderText="Carrier" DataField="PARTIES.PTY_NUM" FilterControlAltText="Filter PARTIES.PTY_NUM column"
                                    SortExpression="PARTIES.PTY_NUM" UniqueName="PARTIES.PTY_NUM" FilterControlWidth="80%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbPtyNum" runat="server" DropDownWidth="300px" TabIndex="1"
                                            Width="130px" DataTextField="pty_num" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                            Filter="StartsWith" OnClientDropDownClosed="rcbPtyNum_OnClientDropDownClosed"
                                            OnClientKeyPressing="rcbPtyNum_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbPtyNum_OnClientSelectedIndexChanged"
                                            OnClientItemsRequesting="rcbPtyNum_OnClientItemsRequesting" OnClientItemsRequested="rcbPtyNum_OnClientItemsRequested"
                                            ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true">
                                            <WebServiceSettings Path="GuardianEligibleCarriers.aspx" Method="getPtyNum">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" valign="top" style="width: 125px;">
                                                            <asp:Label ID="lblPtyNum" runat="server" Text="Party Num"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top">
                                                            <asp:Label ID="lblPtyName" runat="server" Text="Party Name"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 125px; vertical-align:top">
                                                                #= Text #
                                                        </td>
                                                            <td align="left" valign= "top">
                                                                #= Attributes.name #
                                                        </td>
                                                    </tr>
                                               </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="llblPtyNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:CustomValidator ID="cvPtyNum" runat="server" ControlToValidate="rcbPtyNum" Display="Dynamic"
                                            ValidateEmptyText="true" ErrorMessage="<br>Please select Parties" ValidationGroup="vgGuardian"
                                            Font-Size="12px" ForeColor="Red" ClientValidationFunction="cvPtyNum_ClientValidationFunction"></asp:CustomValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGrpNum" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES.PTY_NUM") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top"
                                        Wrap="false" />
                                    <ItemStyle Width="150px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PARTIES.NAME" FilterControlAltText="Filter PARTIES.NAME column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                    HeaderText="Name" SortExpression="PARTIES.NAME" UniqueName="PARTIES.NAME">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblPtyName" runat="server" SkinID="NoBold">
                                        </asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPtyName" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES.NAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="200px" VerticalAlign="Top"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" Width="200px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="EqualTo"
                                    HeaderText="Effective Date" UniqueName="EFFECTIVE_DATE" SortExpression="EFFECTIVE_DATE">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'>
                                            <DateInput ID="diEffDate" runat="server" DisplayDateFormat="MM-dd-yyyy" DateFormat="MM-dd-yyyy"
                                                TabIndex="7" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblrfvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ErrorMessage="Please select Effective Date"
                                            ValidationGroup="vgGuardian" ControlToValidate="rdpEffDate" Display="Dynamic"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="120PX" Font-Bold="true" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="EqualTo"
                                    HeaderText="Termination Date" UniqueName="TERMINATION_DATE" SortExpression="TERMINATION_DATE">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdptermdate" runat="server" Width="100px" DbSelectedDate='<%# Bind("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'>
                                            <DateInput ID="diTermDate" runat="server" DisplayDateFormat="MM-dd-yyyy" DateFormat="MM-dd-yyyy"
                                                TabIndex="7" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" Font-Bold="true"/>
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommand"
                                    ConfirmTextFields="PARTIES.PTY_NUM" ConfirmTextFormatString="Are you sure you want to delete the Carrier - {0}?">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="top" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsGuardian" runat="server" DefaultContainerName="Entities"
                        ConnectionString="name=PtyEntities" EnableDelete="True" EnableFlattening="False"
                        Include="PARTIES" EnableInsert="True" EnableUpdate="true" EntitySetName="GUARDIAN_ELIGIBLE_CARRIERS"
                        OrderBy="it.PARTIES.PTY_NUM">
                        <InsertParameters>
                            <asp:Parameter Name="PTY_ID" DbType="Int32" />
                            <asp:Parameter Name="EFFECTIVE_DATE" DbType="Date" />
                            <asp:Parameter Name="TERMINATION_DATE" DbType="Date" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="EFFECTIVE_DATE" DbType="Date" />
                            <asp:Parameter Name="TERMINATION_DATE" DbType="Date" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
