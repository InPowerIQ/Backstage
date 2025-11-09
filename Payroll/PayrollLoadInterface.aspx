<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollLoadInterface.aspx.vb"
    Inherits="Payroll_payrollLoadInterface" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/Payroll/ucEmployeeRecords.ascx" TagName="ucEmployeeRecords"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmLoadInterface" runat="server">
    <telerik:RadScriptManager ID="rsmPayrlLoadInterface" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadScriptBlock ID="rsmPayLoadInterface" runat="server">
        <script type="text/javascript" language="javascript">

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

            function rgPayLoadInterface_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (200 > dataHeight) {
                    scrollArea.style.height = dataHeight + "px";
                }
                else {
                    scrollArea.style.height = (200 * 0.67) + "px";
                }
                if ($find("<%= rgPayLoadInterface.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgPayLoadInterface.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            function imgbtnFind_OnClientClick(sender) {
                ucSearchGroup("", "N");
                return false;
            }

            function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                document.getElementById("<%= hfGroupId.ClientID %>").value = GrpID;
                $find("<%= ucGroupForGrid.clientID %>" + "_rcbGroup").set_text(GrpNum);
                $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                $find("<%= rgPayLoadInterface.ClientID %>").get_masterTableView().rebind();
                return false;
            }

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                    document.getElementById("<%= rbtnLoad.ClientID %>").click();
                }
            }

            function rbProcess_OnClientClicking(sender, args) {
                if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                    alert("Please select a Group");
                    args.set_cancel(true);
                }
                else {
                    var ruDownload = $find("<%= ruDownload.ClientID %>");
                    if (ruDownload.getUploadedFiles().length == 0) {
                        alert("Please download a file to process");
                        args.set_cancel(true);
                    }
                }
            }

            function rwError_OnClientShow(sender, args) {
                rgLoadError_OnGridCreated($find("<%= rgLoadError.ClientID %>"), '');
            }

            function rgLoadError_OnGridCreated(sender, args) {
                scrollArea = sender.GridDataDiv;
                dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (180 > dataHeight) {
                    scrollArea.style.height = dataHeight + 10 + "px";
                    $find("<%= rgLoadError.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgLoadError.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = (180 * 0.67) + "px";
                    $find("<%= rgLoadError.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgLoadError.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }

            function rbError_OnClientClicked(sender, args) {
                if ($find("<%= rgPayLoadInterface.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                    document.getElementById("<%= btnRebind.ClientID %>").click();
                    $find("<%= ralpLoadInterface.ClientID %>").hide("<%= btnRebind.ClientID %>");
                }
                else {
                    alert("Please select Interface Load Batches.");
                }
            }

            function OnRequestStart(sender, args) {
                if ((args.get_eventTarget().indexOf("imgExcel") >= 0))
                    args.set_enableAjax(false);
            }

            function rcbGroup_OnClientTextChange(sender, args) {
                var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup");
                var rtbGrpName = $find("<%= rtbGrpName.ClientID %>");

                if (rcbGroup.get_text() == "") {
                    rtbGrpName.set_value("");
                    document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                }
                document.getElementById("<%= rbtnLoad.ClientID %>").click();
            }

            function rbSave_OnClientClicking(sender, args) {
                if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                    alert("Please select a Group");
                    args.set_cancel(true);
                }
                else if ($find("<%= rgPayLoadInterface.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                    alert("Please select Interface Load Batches.");
                    args.set_cancel(true);
                }
            }

            function rbDiscard_OnClientClicking(sender, args) {
                if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                    alert("Please select a Group");
                    args.set_cancel(true);
                }
                else if ($find("<%= rgPayLoadInterface.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                    alert("Please select Interface Load Batches.");
                    args.set_cancel(true);
                }
            }

            function rgPayLoadInterface_OnCommand(sender, args) {
                if (args.get_commandName() == "Filter") {
                    $find("<%= ucSearchGroup.ClientID %>" + "_rwFindGroup").close();
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 13) || (args.get_keyCode == 10)) {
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

            function ruDownload_OnClientFileUploadFailed(sender, args) {
                alert("Problem while uploading. Please contact Administrator");
            }

        </script>
    </telerik:RadScriptBlock>
    <telerik:RadAjaxLoadingPanel ID="ralpLoadInterface" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramLoadInterface" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblLoadInterFace">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblLoadInterFace" LoadingPanelID="ralpLoadInterface" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="btnRebind">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblLoadInterFace" LoadingPanelID="ralpLoadInterface" />
                    <telerik:AjaxUpdatedControl ControlID="tblErr" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblErrWindow">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblErrWindow" LoadingPanelID="ralpLoadInterface" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <asp:HiddenField ID="hfGroupId" runat="server" />
    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
    <div>
        <table id="tblLoadInterFace" runat="server">
            <tr>
                <td>
                    <table id="tblLoadInter" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td style="width: 30px; white-space: nowrap">
                                <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    Width="20px" Height="20px" OnClientClick="return imgbtnFind_OnClientClick(this);"
                                    ToolTip="Find Groups" />
                            </td>
                            <td style="width: 80px; white-space: nowrap">
                                <asp:Label ID="lblGrp" runat="server" Text="Group Num"></asp:Label>
                            </td>
                            <td style="width: 160px; white-space: nowrap">
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td style="width: 80px; white-space: nowrap">
                                <asp:Label ID="lblName" runat="server" Text="Group Name"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="320px"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Button ID="btnRebind" runat="server" Style="display: none" />
                                <asp:Button ID="rbtnLoad" runat="server" Style="display: none" />
                            </td>
                        </tr>
                    </table>
                    <table id="tblPayInter" runat="server">
                        <tr>
                            <td style="padding-top:8px">
                                <telerik:RadAsyncUpload ID="ruDownload" runat="server" Width="150%" MaxFileInputsCount="1"
                                    OnClientFileUploadFailed="ruDownload_OnClientFileUploadFailed">
                                </telerik:RadAsyncUpload>
                            </td>
                            <td valign="middle">
                                <telerik:RadButton ID="rbProcess" runat="server" Text="Process" OnClientClicking="rbProcess_OnClientClicking"
                                    ToolTip="Enter value for Process">
                                </telerik:RadButton>
                            </td>
                            <td valign="middle">
                                <asp:Label ID="lblNoteField" runat="server" Text="Import file must be in CSV format"
                                    ForeColor="Red"></asp:Label>
                            </td>
                        </tr>
                    </table>
                    <table id="tblPyrlInter" runat="server" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgPayLoadInterface" runat="server" DataSourceID="edsPayrlLoadInterface"
                                    Width="100%" AllowSorting="true">
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgPayLoadInterface_OnGridCreated" OnCommand="rgPayLoadInterface_OnCommand" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView EditMode="InPlace" AutoGenerateColumns="False" DataKeyNames="PAY_INTER_LOAD_HDR_ID"
                                        ClientDataKeyNames="PAY_INTER_LOAD_HDR_ID" DataSourceID="edsPayrlLoadInterface"
                                        CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                        <CommandItemTemplate>
                                            <table id="tblPayInterfaceCmItmTmplte" runat="server" width="100%">
                                                <tr>
                                                    <td align="left" style="white-space: nowrap;">
                                                        <asp:Label ID="lblCmdItemTempl" runat="server" Text="Interface Load Batches"></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkPayInterLoadClearFilter" runat="server" Text="Clear Filter"
                                                            CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px">
                                                        <asp:LinkButton ID="lnkPayInterHdrFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                            <telerik:GridDateTimeColumn DataField="TIME_STAMP" DataType="System.DateTime" FilterControlAltText="Filter TIME_STAMP column"
                                                HeaderText="Time Stamp" SortExpression="TIME_STAMP" UniqueName="TIME_STAMP" CurrentFilterFunction="EqualTo"
                                                PickerType="None" FilterDateFormat="MM-dd-yyyy" AutoPostBackOnFilter="true" DataFormatString="{0:MM-dd-yyyy hh:mm:ss}"
                                                FilterControlWidth="70%" EnableTimeIndependentFiltering="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="8%"
                                                    Wrap="False" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="False" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="FILE_NAME" FilterControlAltText="Filter FILE_NAME column"
                                                HeaderText="File Name" SortExpression="FILE_NAME" UniqueName="FILE_NAME" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%"
                                                    Wrap="False" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="COMMENTS" FilterControlAltText="Filter COMMENTS column"
                                                HeaderText="Comments" SortExpression="COMMENTS" UniqueName="COMMENTS" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%"
                                                    Wrap="False" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                                HeaderText="Status" SortExpression="STATUS" UniqueName="STATUS" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" FilterControlWidth="50%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="8%"
                                                    Wrap="False" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="8%" Wrap="False" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsPayrlLoadInterface" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                                    EnableFlattening="False" EntitySetName="PAY_INTER_LOAD_HDRS" OrderBy="it.[PAY_INTER_LOAD_HDR_ID]DESC">
                                    <WhereParameters>
                                        <asp:ControlParameter ControlID="hfGroupId" Name="P_GRP_ID" DefaultValue="0" DbType="Int32" />
                                    </WhereParameters>
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <UC:ucEmployeeRecords ID="ucEmployeeRecords" runat="server" />
                            </td>
                        </tr>
                        <tr align="right">
                            <td>
                                <telerik:RadButton ID="rbError" runat="server" Text="Error" OnClientClicked="rbError_OnClientClicked"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbSave" runat="server" Text="Save" OnClientClicking="rbSave_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbDiscard" runat="server" Text="Discard" OnClientClicking="rbDiscard_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <table id="tblErr" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwError" runat="server" Modal="true" Behaviors="Move, Close"
                        Height="400px" OnClientShow="rwError_OnClientShow" VisibleStatusbar="false" Title="Errors"
                        Width="800px">
                        <ContentTemplate>
                            <table id="tblErrWindow" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgLoadError" runat="server" Width="100%">
                                            <ClientSettings>
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <Selecting AllowRowSelect="true" />
                                                <ClientEvents OnGridCreated="rgLoadError_OnGridCreated" />
                                            </ClientSettings>
                                            <ExportSettings ExportOnlyData="true" OpenInNewWindow="true">
                                                <Excel Format="ExcelML" />
                                            </ExportSettings>
                                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top">
                                                <CommandItemSettings ShowExportToExcelButton="true" />
                                                <CommandItemTemplate>
                                                    <table id="tblCmdLoadError" runat="server" width="100%">
                                                        <tr>
                                                            <td align="left" style="white-space: nowrap;">
                                                                <asp:Label ID="lblCmdLoadError" runat="server" Text="Load Errors"></asp:Label>
                                                            </td>
                                                            <td id="tdExcel" align="right" style="width: 1%">
                                                                <asp:ImageButton ID="imgExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                                    CommandName="ExportToExcel" ToolTip="Export To Excel" Width="18px" Height="18px"
                                                                    Visible="true" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="fid_ssn" FilterControlAltText="Filter fid_ssn column"
                                                        HeaderText="Fid SSN" SortExpression="fid_ssn" UniqueName="fid_ssn">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                            Width="70px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="70px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="last_name" FilterControlAltText="Filter last_name column"
                                                        HeaderText="Last Name" SortExpression="last_name" UniqueName="last_name">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                            Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="first_name" FilterControlAltText="Filter first_name column"
                                                        HeaderText="First Name" SortExpression="first_name" UniqueName="first_name">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                            Width="100px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="error_text" FilterControlAltText="Filter error_text column"
                                                        HeaderText="Error Text" SortExpression="error_text" UniqueName="error_text">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                                            Width="200px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="200px" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:SqlDataSource ID="sdsLoadError" runat="server" ProviderName="System.Data.OracleClient">
                                        </asp:SqlDataSource>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
                <td>
                    <asp:HiddenField ID="hfPayInterDetID" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
