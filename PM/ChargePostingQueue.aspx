<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ChargePostingQueue.aspx.vb"
    Inherits="PM_ChargePostingQueue" %>

<%@ Register Src="~/Tools/ucAttachment.ascx" TagName="ucAttchement" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucChargePosting.ascx" TagName="ucChargePost" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="form1" runat="server" defaultbutton="dummy">
    <div>
        <telerik:RadScriptManager ID="rsmReceBankVerify" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpReceBankVerify" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramReceBankVerify" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblReceBankVerify">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblReceBankVerify" LoadingPanelID="ralpReceBankVerify" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblChargePost">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblChargePost" LoadingPanelID="ralpReceBankVerify" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbReceBankVerify" runat="server">
            <script type="text/javascript">              

                function rgReceipts_GridCreated(sender, args) {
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

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (document.getElementById("<%= hfFiltering.ClientID %>").value == "No")
                        var decidedHt = browserWinHeight - 170;
                    else
                        var decidedHt = browserWinHeight - 150;

                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgReceipts_GridCreated($find("<%= rgReceipts.ClientID %>"), '');
                }


                function imgbtnAttach_OnClientClick(sender) {
                    var hfPMRecID = document.getElementById(sender.id.replace("imgbtnAttach", "hfPMRecID")).value;

                    document.getElementById("<%= ucAttachment.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_REC_ID";
                    document.getElementById("<%= ucAttachment.ClientID %>" + "_hfPMRecId").value = hfPMRecID;
                    document.getElementById("<%= ucAttachment.ClientID %>" + "_hfShowHierarchy").value = "Y";
                }

                function lnkPost_OnClientClick(sender) {
                    $find("<%= rwChargePosting.ClientID%>").set_title("Charge Posting - Carrier Name: " + document.getElementById(sender.id.replace("lnkPost", "hfCarrierName")).value + "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;School: " + document.getElementById(sender.id.replace("lnkPost", "hfSchool")).value)
                    ucChargePost(document.getElementById(sender.id.replace("lnkPost", "hfGRPID")).value, document.getElementById(sender.id.replace("lnkPost", "hfPMRecpID")).value, $find("<%= rwChargePosting.ClientID%>").get_id());
                    //$find("<%= rwChargePosting.ClientID%>").show();
                    return false;
                }

                function rwChargePosting_OnClientBeforeShow(sender, args) {
                    ResizeChargPostWindow();
                }

                function ResizeChargPostWindow() {
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                        browserWinWidth = window.innerWidth;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                        browserWinWidth = document.documentElement.clientWidth;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                        browserWinWidth = document.body.clientWidth;
                    }
                    $find("<%= rwChargePosting.ClientID%>").set_width(browserWinWidth - 5);
                    $find("<%= rwChargePosting.ClientID%>").set_height(browserWinHeight - 5);
                }

                function rwChargePosting_OnClientClose(sender, args) {
                    sender.close();
                }              
            </script>
        </telerik:RadScriptBlock>
        <table id="tblReceBankVerify" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgReceipts" runat="server" DataSourceID="EDSReceipts" HeaderStyle-Font-Bold="true"
                        AllowSorting="true" AllowFilteringByColumn="false" Width="100%" AllowAutomaticUpdates="true">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                            <ClientEvents OnGridCreated="rgReceipts_GridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PM_REC_ID" DataSourceID="EDSReceipts"
                            ClientDataKeyNames="STATUS" Width="100%" CommandItemDisplay="Top">
                            <BatchEditingSettings EditType="Cell" OpenEditingEvent="Click" />
                            <CommandItemSettings ShowAddNewRecordButton="false" />
                            <NoRecordsTemplate>
                                <center>
                                    No records to display
                                </center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="false">
                                    <ItemTemplate>
                                        <asp:ImageButton ID="imgbtnAttach" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                            Width="18px" Height="18px" OnClientClick="return imgbtnAttach_OnClientClick(this);"
                                            OnClick="imgbtnAttach_OnClick" />
                                        <asp:HiddenField ID="hfPMRecID" runat="server" Value='<%# Eval("PM_REC_ID") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Width="30px" />
                                    <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Post" UniqueName="Post" AllowFiltering="false">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkPost" runat="server" ForeColor="#0000ff" OnClientClick="return lnkPost_OnClientClick(this)"
                                            Text="Post"></asp:LinkButton>
                                        <asp:HiddenField ID="hfGRPID" runat="server" Value='<%# Eval("GRP_ID") %>' />
                                        <asp:HiddenField ID="hfPMRecpID" runat="server" Value='<%# Eval("PM_REC_ID") %>' />
                                        <asp:HiddenField ID="hfCarrierName" runat="server" Value='<%# Eval("INSURANCE_CARRIERS.CARRIER_NAME") %>' />
                                        <asp:HiddenField ID="hfSchool" runat="server" Value='<%# Eval("GROUPS.NAME") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="INSURANCE_CARRIERS.CARRIER_NAME" FilterControlAltText="Filter INSURANCE_CARRIERS.CARRIER_NAME column"
                                    HeaderText="Carrier Name" SortExpression="INSURANCE_CARRIERS.CARRIER_NAME" UniqueName="INSURANCE_CARRIERS.CARRIER_NAME"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblCarrierName" runat="server" SkinID="NoBold" Text='<%# Eval("INSURANCE_CARRIERS.CARRIER_NAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                    HeaderText="Amount" SortExpression="AMOUNT" UniqueName="AMOUNT" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbAmount" runat="server" text='<%# Bind("AMOUNT") %>'
                                            Width="80%" MaxLength="15" Style="text-align: right;">
                                            <NumberFormat DecimalDigits="2" />
                                        </telerik:RadNumericTextBox>
                                        <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ErrorMessage="Please enter Amount"
                                            Display="Dynamic" ControlToValidate="rntbAmount" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AMOUNT")) %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAYMENT_TYPE" FilterControlAltText="Filter PAYMENT_TYPE column"
                                    HeaderText="Payment Type" SortExpression="PAYMENT_TYPE" UniqueName="PAYMENT_TYPE"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblPayementType" runat="server" SkinID="NoBold" Text='<%# Eval("PAYMENT_TYPE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ERA_FLAG" FilterControlAltText="Filter ERA_FLAG column"
                                    HeaderText="ERA?" SortExpression="ERA_FLAG" UniqueName="ERA_FLAG" AllowFiltering="false">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbEraFlag" runat="server" Checked='<%# IIF(Eval("ERA_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter DOCUMENT_NUM column"
                                    HeaderText="Doc Num" SortExpression="DOCUMENT_NUM" UniqueName="DOCUMENT_NUM"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblDocumentNum" runat="server" SkinID="NoBold" Text='<%# Eval("DOCUMENT_NUM") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="GROUPS.NAME" FilterControlAltText="Filter GROUPS.NAME column"
                                    HeaderText="School" SortExpression="GROUPS.NAME" UniqueName="GROUPS.NAME" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblGroupName" runat="server" SkinID="NoBold" Text='<%# Eval("GROUPS.NAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BILLING_MEMO" FilterControlAltText="Filter BILLING_MEMO column"
                                    HeaderText="Memo" SortExpression="BILLING_MEMO" UniqueName="BILLING_MEMO" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblBilling" runat="server" SkinID="NoBold" Text='<%# Eval("BILLING_MEMO") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="GROUPS.GRP_NUM" FilterControlAltText="Filter GROUPS.GRP_NUM column"
                                    HeaderText="Group Num" SortExpression="GROUPS.GRP_NUM" UniqueName="GROUPS.GRP_NUM"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblGroupNum" runat="server" SkinID="NoBold" Text='<%# Eval("GROUPS.GRP_NUM") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="EDSReceipts" runat="server" ConnectionString="name=PMEntities"
                        DefaultContainerName="PMEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="PM_RECEIPTS" Include="INSURANCE_CARRIERS, GROUPS, PM_RECEIPT_BATCHES"
                        OrderBy="it.GROUPS.NAME, it.PM_RECEIPT_BATCHES.PM_REC_BCH_DATE">
                    </asp:EntityDataSource>
                    <UC:ucAttchement ID="ucAttachment" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfFiltering" runat="server" Value="Yes" />
                    <asp:Button ID="dummy" runat="server" Text="" OnClientClick="return false;" Style="display: none;" />
                </td>
            </tr>                       
        </table>
        <telerik:RadWindow ID="rwChargePosting" EnableShadow="true" Behaviors="Move,Close,Resize"
            OnClientClose="rwChargePosting_OnClientClose" Title="Charge Posting - " Modal="true"
            Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true" runat="server"
            OnClientBeforeShow="rwChargePosting_OnClientBeforeShow">
            <ContentTemplate>
                <UC:ucChargePost ID="ucChargePost" runat="server" />
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
