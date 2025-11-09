<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SearchEDIAcknowledgement.aspx.vb"
    Inherits="PM_SearchEDIAcknowledgement" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmEDIgrid" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpEDIgrid" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramEDIgrid" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblEDIgrid">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblEDIgrid" LoadingPanelID="ralpEDIgrid" />
                    <telerik:AjaxUpdatedControl ControlID="rwSearchSchool"/>
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbEDIgrid" runat="server">
        <script type="text/javascript">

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

            function rgEDIgrid_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (300 > dataHeight) {
                    scrollArea.style.height = dataHeight + 20 + "px";
                }
                else {
                    scrollArea.style.height = (300 * 0.67) + "px";
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function OnRequestStart(sender, args) {

                if ((args.get_eventTarget().indexOf("lnkFileName") >= 0))
                    args.set_enableAjax(false);
                isAjax = true;
            }
            function selSerachSchool(sender, args) {                
                $find("<%=rtbSchoolName.ClientID %>").set_value(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndex()], "SchoolName").innerHTML);
                $find("<%=rwSearchSchool.ClientID %>").close();
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblEDIgrid" runat="server" width="70%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table width="550px">
                        <tr>
                            <td style="width: 70px">
                                <asp:Label ID="lblFromDate" runat="server" Text="From Date: "></asp:Label>
                            </td>
                            <td style="width: 40px" align="left">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px" AutoPostBack="false"
                                    MinDate="01/01/1800" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy" DateInput-TabIndex="1"
                                    DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblDateFrom" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            </td>
                            <td style="width: 40px">
                                <asp:Label ID="lblToDate" runat="server" Text="To Date: "></asp:Label>
                            </td>
                            <td style="width: 150px" align="left">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px" AutoPostBack="false"
                                    MinDate="01/01/1800" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy" DateInput-TabIndex="2"
                                    DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblDateTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                                    ErrorMessage="Please enter From Date" ForeColor="Red" Display="Dynamic" Font-Size="Small"
                                    ValidationGroup="vgSearchEDI"></asp:RequiredFieldValidator>
                            </td>
                            <td colspan="2">
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                    ErrorMessage="Please enter To Date" ForeColor="Red" Display="Dynamic" Font-Size="Small"
                                    ValidationGroup="vgSearchEDI"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                                <asp:CompareValidator ID="cmpareToDate" runat="server" ControlToCompare="rdpFromDate"
                                    ValidationGroup="vgSearchEDI" ErrorMessage="To Date on or after the From Date "
                                    Font-Size="Small" ForeColor="Red" ControlToValidate="rdpToDate" Operator="GreaterThanEqual"
                                    Display="Dynamic"></asp:CompareValidator>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblSearchText" runat="server" Text="Search Text: "></asp:Label>
                            </td>
                            <td colspan="3">
                                <telerik:RadTextBox ID="rtbSearchText" runat="server" TabIndex="3" MaxLength="60"
                                    Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblSearch" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td colspan="3" style="width: 50px">
                                <asp:RequiredFieldValidator ID="rfvSearchText" runat="server" ControlToValidate="rtbSearchText"
                                    ErrorMessage="Please enter Search Text" ForeColor="Red" Display="Dynamic" Font-Size="Small"
                                    ValidationGroup="vgSearchEDI"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblSchool" runat="server" Text="School Name: "></asp:Label>
                            </td>
                            <td colspan="3">
                                <telerik:RadTextBox ID="rtbSchoolName" runat="server" TabIndex="4" MaxLength="60"
                                    Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblSchoolName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                               <asp:ImageButton id="ibSearchSchool" runat="server" ImageUrl="~/Picture/FindImage.jpg" Height="18px" Width="18px" ToolTip="Search School" style="vertical-align:middle" />
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td colspan="3" style="width: 50px">
                                <asp:RequiredFieldValidator ID="rfvSchoolName" runat="server" ControlToValidate="rtbSchoolName"
                                    ErrorMessage="Please enter School Name" ForeColor="Red" Display="Dynamic" Font-Size="Small"
                                    ValidationGroup="vgSearchEDI"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td align="center" colspan="4">
                                <telerik:RadButton ID="rbSearch" runat="server" Text="Search" Width="100px" ValidationGroup="vgSearchEDI">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                                <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                                <br />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgEDIgrid" runat="server" CellSpacing="0" GridLines="None" Width="100%"
                        AllowFilteringByColumn="false" AllowSorting="True">
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgEDIgrid_OnGridCreated" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None" AllowMultiColumnSorting="true">
                            <CommandItemSettings RefreshText="" />
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <ExpandCollapseColumn Created="True">
                            </ExpandCollapseColumn>
                            <Columns>
                                <telerik:GridTemplateColumn HeaderStyle-Font-Bold="true" HeaderText="File Name" SortExpression="fileName"
                                    UniqueName="fileName">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkFileName" runat="server" Text='<%# Bind("fileName") %>' OnClick="lnkFileName_OnClick"></asp:LinkButton>
                                        <asp:HiddenField ID="hfFileNameFolder" runat="server" Value='<%# Eval("fileNameFolder") %>' />
                                    </ItemTemplate>
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataType="System.DateTime" HeaderStyle-Font-Bold="true"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="175px" HeaderText="Creation Time"
                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top">
                                    <ItemTemplate>
                                        <asp:Label ID="lblCreatedTime" runat="server" Text='<%# Eval("creationTime") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                </telerik:GridTemplateColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                        <HeaderStyle Wrap="True" />
                        <ItemStyle Wrap="True" />
                    </telerik:RadGrid>                 
                </td>
            </tr>
        </table>
        <telerik:RadWindow runat="server" ID="rwSearchSchool" Title="Select School" VisibleStatusbar="false"
                        Width="530px" Height="433px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close, Resize"
                        KeepInScreenBounds="true">
                        <ContentTemplate>
                            <table id="tblReceipts" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgSerachSchool" runat="server" CellSpacing="0" GridLines="None"
                                            Width="99%" AllowFilteringByColumn="false" AllowSorting="false">
                                            <ClientSettings>
                                                <ClientEvents OnRowSelected="selSerachSchool"/>
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="350px"/>
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None" AllowMultiColumnSorting="true">
                                                <CommandItemSettings RefreshText="" />
                                                <RowIndicatorColumn Visible="False">
                                                </RowIndicatorColumn>
                                                <ExpandCollapseColumn Created="True">
                                                </ExpandCollapseColumn>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn>
                                                        <HeaderStyle HorizontalAlign="center" Width="50px" />
                                                        <ItemStyle HorizontalAlign="Center" Width="50px" />
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn DataField="Text" HeaderText="School Name" UniqueName="SchoolName" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                                <EditFormSettings>
                                                    <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                                    </EditColumn>
                                                </EditFormSettings>
                                            </MasterTableView>
                                            <HeaderStyle Wrap="True" />
                                            <ItemStyle Wrap="True" />
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
        <asp:SqlDataSource ID="sdsEDIgrid" runat="server" ProviderName="System.Data.OracleClient">
        </asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
