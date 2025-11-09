<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GenerateInvoice.aspx.vb"
    Inherits="PM_GenerateInvoice" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmGenerateInvoice" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpGenerateInvoice" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramGenerateInvoice" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblGenerateInvoice">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblGenerateInvoice" LoadingPanelID="ralpGenerateInvoice" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rbGenerateInvoice">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rwError" LoadingPanelID="ralpGenerateInvoice" />
                        <telerik:AjaxUpdatedControl ControlID="tblGenerateInvoice" LoadingPanelID="ralpGenerateInvoice" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
    </div>
    <telerik:RadScriptBlock ID="rcbErrCode" runat="server">
        <script type="text/javascript" language="javascript">

            var alertFlag = "YES";
            var ValidGroupCount = "";
            function pageLoad() {

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                  }

             function rcbGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
             }



            function rcbGroup_OnClientItemsRequested(sender, args) {

                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        var item = sender.findItemByValue(sender.get_value());
                        if (item != null) {

                        }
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

            function btnOK_Click(sender, args) {
                $find("<%=rwError.ClientID%>").close();
                return false;
            }

            function rbGenInv_Click(sender) {
               GridCreated($find("<%= rgResult.ClientID %>"), '');
               document.getElementById("<%= lblTransfromdate.ClientID %>").innerHTML = $find("rcbMonth").get_selectedItem().get_attributes().getAttribute("FromDate")
                document.getElementById("<%= lblTransTodate.ClientID %>").innerHTML = $find("rcbMonth").get_selectedItem().get_attributes().getAttribute("ToDate")
            }


            function rcbMonth_OnClientSelectedIndexChanged(sender, args) {
                document.getElementById("<%= lblTransfromdate.ClientID %>").innerHTML = args.get_item().get_attributes().getAttribute("FromDate");
                document.getElementById("<%= lblTransTodate.ClientID %>").innerHTML = args.get_item().get_attributes().getAttribute("ToDate");
            }



            function GridCreated(sender, args) {

                var rgResult = $find("<%= rgResult.ClientID %>")
                if (rgResult != null) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (dataHeight > 320) {
                        scrollArea.style.height = "320px";
                    }
                    else
                        scrollArea.style.height = dataHeight + "px";
                }
            }

            function rwError_OnClientShow(sender, args) 
            {

                GridCreated($find("<%= rgResult.ClientID %>"), '');
                $find("<%= rwError.ClientID %>").set_height(document.getElementById("<%= tblResult.ClientID %>").clientHeight + 50);
              }

            function rgResult_OnCommand(sender, args) {


            }

            function rbGenerateInvoice_OnClientClicking(sender, args) {
                if ($find("<%= rcbGroup.ClientID %>").get_value() == "") {
                    if ($find("<%= rcbGroup.ClientID %>").get_text() != $find("<%= rcbGroup.ClientID %>").get_emptyMessage()) {
                        alert("Please select a Group");
                        args.set_cancel(true);
                    } 
                }
            }
            function rcbHealh_OnClientKeyPressing(sender, args) {

                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                        

                    }
                }
            }


            //When tab select
            function rcbGroup_OnClientKeyPressing(sender, args) {

                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                        

                    }
                }
            }


          
        </script>
    </telerik:RadScriptBlock>
    <table id="tblGenerateInvoice" runat="server" class="clsBorderTd" border="0" cellpadding="5"
        cellspacing="0">
        <tr>
            <td valign="top" width="95px" style="padding: left=10px; padding: right=0px;">
                <asp:Label ID="lblInvMonth" runat="server" Text="Invoice Month :"></asp:Label>
            </td>
            <td valign="top" width="130px">
                <telerik:RadComboBox ID="rcbMonth" runat="server" Width="100px" AppendDataBoundItems="true"
                    AutoPostBack="false" OnClientSelectedIndexChanged="rcbMonth_OnClientSelectedIndexChanged"
                    EmptyMessage="Select" Height="350px">
                </telerik:RadComboBox>
                <asp:Label ID="lblMonth" runat="server" ForeColor="Red" SkinID="NoBold" Text=" *"></asp:Label>
                <asp:RequiredFieldValidator ID="rfvMonth" runat="server" ControlToValidate="rcbMonth"
                    Display="Dynamic" ErrorMessage="<br>Please select Month" InitialValue="Select"
                    ValidationGroup="Validate" Font-Size="10pt"></asp:RequiredFieldValidator>
            </td>
            <td>
                <asp:Label ID="lblTransaction" runat="server" Text="Transaction Date :"></asp:Label>
            </td>
            <td valign="top">
                <asp:Label ID="lblTransFrom" runat="server" Text="From :"></asp:Label>
                <asp:Label ID="lblTransFromDate" runat="server" Text="" SkinID="NoBold"></asp:Label>
            </td>
            <td valign="top">
                <asp:Label ID="lblTransTo" runat="server" Text="To :"></asp:Label>
                <asp:Label ID="lblTransToDate" runat="server" Text="" SkinID="NoBold"></asp:Label>
            </td>
        </tr>
        <tr>
            <td valign="top" width="50px">
                <asp:Label ID="lblGroup" runat="server" Text="Group :"></asp:Label>
            </td>
            <td valign="top" width="320px" colspan="1">
                <telerik:RadComboBox ID="rcbGroup" runat="server" Width="300px" OnClientItemsRequested="rcbGroup_OnClientItemsRequested" AppendDataBoundItems="true" EmptyMessage="All Groups"
                    OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnSelectedIndexChanged="rcbGroup_SelectedIndexChanged"  OnClientKeyPressing="rcbGroup_OnClientKeyPressing"
                    EnableLoadOnDemand="true" MarkFirstMatch="true" AutoPostBack="true" ChangeTextOnKeyBoardNavigation="false" DropDownWidth="390px"  
                    Filter="Contains">
                    <HeaderTemplate>
                        <table>
                            <tr>
                                <td align="left" style="width: 80px;">
                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                    </asp:Label>
                                </td>
                                <td align="left">
                                    <asp:Label ID="lblName" runat="server" Text="Name">
                                    </asp:Label>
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
                                                                                   #= Attributes.name #     
                                                                                  </td>
                                                                              </tr>
                                                                                        </table>
                    </ClientItemTemplate>
                    <WebServiceSettings Path="GenerateInvoice.aspx" Method="GetGroups">
                    </WebServiceSettings>
                </telerik:RadComboBox>
            </td>
            <td valign="top" width="105px">
                <asp:Label ID="lblHealthCenter" runat="server" Text="Health Center :"></asp:Label>
            </td>
            <td valign="top" colspan="2">
                <telerik:RadComboBox ID="rcbHealthCenter" runat="server" Width="240px" AppendDataBoundItems="true" OnClientKeyPressing="rcbHealh_OnClientKeyPressing"
                    DataTextField="hc_name" DataValueField="hc_id" DataSourceID="sdsHealthCenter"  Filter="Contains" 
                    EmptyMessage="All Health Centers" MarkFirstMatch="true">
                    <Items>
                        <telerik:RadComboBoxItem Text="All Health Centers" />
                    </Items>
                </telerik:RadComboBox>
            </td>
        </tr>
        <tr>
        </tr>
        <tr>
        </tr>
        <tr>
            <td colspan="6" align="center">
                <telerik:RadButton ID="rbGenerateInvoice" runat="server" Text="Generate" OnClientClicked="rbGenInv_Click" OnClientClicking="rbGenerateInvoice_OnClientClicking"
                    AutoPostBack="true">
                </telerik:RadButton>
            </td>
        </tr>
        <tr>
            <td colspan="6">
            </td>
        </tr>
    </table>
    <table id="tblError" runat="server">
        <tr>
            <td>
                <telerik:RadWindow ID="rwError" runat="server" Behaviors="Close, Move, Resize" Visible="false"
                    Title="Result" Modal="true" Width="680px" VisibleStatusbar="false" DestroyOnClose="true"
                    OnClientShow="rwError_OnClientShow">
                    <ContentTemplate>
                        <div id="divErr" runat="server">
                            <table id="tblResult" runat="server" width="650px">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgResult" runat="server" ShowHeader="false" Width="100%" HeaderStyle-HorizontalAlign="Left">
                                            <ExportSettings OpenInNewWindow="true" ExportOnlyData="true" FileName="Invoice_Report"
                                                Pdf-DefaultFontFamily="Arial" Pdf-PageBottomMargin="0.5in" Pdf-PageLeftMargin="0.5in"
                                                Pdf-PageRightMargin="0.5in" Pdf-PageTopMargin="0.4in">
                                                <Pdf PageWidth="850" PaperSize="A4" PageHeight="600" />
                                            </ExportSettings>
                                            <ClientSettings>
                                                <ClientEvents OnCommand="rgResult_OnCommand" />
                                                <Scrolling AllowScroll="true" />
                                            </ClientSettings>
                                            <MasterTableView Width="100%">
                                                <CommandItemSettings ShowExportToPdfButton="false" ShowAddNewRecordButton="false"
                                                    ShowRefreshButton="false" />
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="center">
                                        <telerik:RadButton ID="btnOK" runat="server" Text="OK" OnClientClicking="btnOK_Click"
                                            AutoPostBack="false">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbPrint" runat="server" Text="Export to Pdf">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </div>
                    </ContentTemplate>
                </telerik:RadWindow>
            </td>
        </tr>
    </table>
    <asp:SqlDataSource ID="sdsHealthCenter" runat="server" ProviderName="System.Data.OracleClient">
    </asp:SqlDataSource>
    </form>
</body>
</html>
