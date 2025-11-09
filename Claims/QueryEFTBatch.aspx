<%@ Page Language="VB" AutoEventWireup="false" CodeFile="QueryEFTBatch.aspx.vb" Inherits="MailRoom_QueryEFTBatch" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style>
        .rgFooter td {
            background-color: rgb(204, 229, 255) !important;
        }
    </style>
</head>
<body>
    <form id="fmViewEFTBatch" runat="server">
        <telerik:RadAjaxLoadingPanel ID="ralpEFTBatch" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmEFTBatch" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramEFTBatch" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEFTBatch">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEFTBatch" LoadingPanelID="ralpEFTBatch" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCreateEFTBatch" runat="server">
            <script type="text/javascript">

                var chk_reg_id, prov_amt;

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function OnGridCreated(sender, args) {
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var scrollArea = sender.GridDataDiv;
                    var decideHeight = 600;

                    if (sender.get_id() == "rgEFTPayments") {
                        if (decideHeight > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                        }
                        else {
                            scrollArea.style.height = decideHeight + "px";
                        }                            
                    }
                    else if (sender.get_id() == "rwDetails_C_rgDetails") {
                        var rwDetails = $find("<%=rwDetails.ClientID%>");
                        if (scrollArea != null) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                        }
                        else {
                            scrollArea.style.height = (150 * 0.67) + "px";
                        }
                        if (rwDetails != null) {
                            rwDetails.set_height(document.getElementById("<%= tblDetails.ClientID %>").clientHeight + 50 + "px");
                        }
                    }
                }

                function rwDetails_OnClientShow(sender, args) {
                    OnGridCreated($find("<%= rgdetails.ClientID %>"), '');
                }

                function rbDetails_OnClientClicking(sender, args) {
                    if ($find("<%= rgEFTPayments.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("There is no EFT payments to details.");
                        args.set_cancel(true);
                    }
                    else {
                        if ($find("<%= rgEFTPayments.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select atleast one EFT Payment.");
                        }
                        else {
                            $find("<%= ralpEFTBatch.ClientID %>").show("<%= tblEFTBatch.ClientID %>");
                            chk_reg_id = $find("<%= rgEFTPayments.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("chk_reg_id");
                            prov_amt = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' }).format($find("<%= rgEFTPayments.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("amt_chk"));
                            PageMethods.GetEFTDetails(chk_reg_id, getClaimSuccess, getClaimFailure);
                        }
                    }
                }

                function getClaimSuccess(result) {
                    var rgDetails = $find("<%= rgDetails.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            $find("<%= ralpEFTBatch.ClientID %>").hide("<%= tblEFTBatch.ClientID %>");
                            $find("<%=rwDetails.ClientID %>").show();
                            $find("<%= rwDetails.ClientID %>").set_title("Details - Payment# " + chk_reg_id + " Amount - " + prov_amt);
                            if (rgDetails != null) {
                                rgDetails.set_dataSource(result);
                                rgDetails.dataBind();
                            }
                            OnGridCreated($find("<%= rgDetails.ClientID %>"), '');
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                }

                function getClaimFailure(result) {
                    $find("<%= ralpEFTBatch.ClientID %>").hide("<%= tblEFTBatch.ClientID %>");
                    alert(result.get_message());
                }

                function rgDetails_oncommand(sender, args) {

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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblEFTBatch" runat="server" width="100%" style="table-layout: fixed" cellpadding="0" cellspacing="0">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgEFTPayments" runat="server" AutoGenerateColumns="false" PagerStyle-PageButtonCount="5"
                            AllowPaging="true" PageSize="50" PagerStyle-AlwaysVisible="true" Width="100%" AllowFilteringByColumn="false" GroupingSettings-CaseSensitive="false"
                            HeaderStyle-Font-Bold="true" ShowStatusBar="false" AllowSorting="true" DataSourceID="sdsViewEFTBatch" AllowAutomaticInserts="true"
                            AllowMultiRowSelection="false">
                            <ClientSettings>
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" FrozenColumnsCount="10" />
                                <ClientEvents OnGridCreated="OnGridCreated" />
                            </ClientSettings>
                            <MasterTableView ClientDataKeyNames="chk_reg_id, amt_chk" AllowMultiColumnSorting="true" DataKeyNames="chk_reg_id"
                                DataSourceID="sdsViewEFTBatch" AutoGenerateColumns="false" AllowSorting="true" CommandItemDisplay="Top">
                                <CommandItemSettings AddNewRecordText="" />
                                <CommandItemTemplate>
                                    <table width="100%">
                                        <tr>
                                            <td align="left">
                                                <asp:Label ID="lblCEFTPayments" runat="server" Text="EFT Payments"></asp:Label>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                    CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                    CommandName="ShowFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <NoRecordsTemplate>
                                    <div style="text-align: center">
                                        No records to display.
                                    </div>
                                </NoRecordsTemplate>
                                <ColumnGroups>
                                    <telerik:GridColumnGroup HeaderText="Issuer" Name="Issuer" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                    </telerik:GridColumnGroup>
                                    <telerik:GridColumnGroup HeaderText="Recipient" Name="Recipient" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                    </telerik:GridColumnGroup>
                                </ColumnGroups>
                                <Columns>
                                    <telerik:GridClientSelectColumn UniqueName="selColumn">
                                        <HeaderStyle HorizontalAlign="center" VerticalAlign="Middle" Font-Bold="true" Width="40px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="40px" />
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridTemplateColumn UniqueName="chk_reg_id" FilterControlWidth="60%" AllowFiltering="true"
                                        AutoPostBackOnFilter="true" FilterControlAltText="Filter chk_reg_id column" HeaderText="Payment#"
                                        SortExpression="chk_reg_id" DataField="chk_reg_id">
                                        <ItemTemplate>
                                            <asp:Label ID="lblssn1" runat="server" Text='<%# Eval("chk_reg_id") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Middle" />
                                        <ItemStyle HorizontalAlign="Left" Width="80px" VerticalAlign="Middle" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="grp_num" FilterControlWidth="65%" AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Group#" FilterControlAltText="Filter grp_num column" SortExpression="grp_num" DataField="grp_num"
                                        ColumnGroupName="Issuer">
                                        <ItemTemplate>
                                            <asp:Label ID="lblGrpID" runat="server" Text='<%# Eval("grp_num") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" Width="80px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="bank_name" FilterControlWidth="85%" AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Bank Name"
                                        FilterControlAltText="Filter bank_name column" SortExpression="bank_name" DataField="bank_name"
                                        ColumnGroupName="Issuer">
                                        <ItemTemplate>
                                            <asp:Label ID="lblBankAcc" runat="server" Text='<%# Eval("bank_name") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="180px" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" Width="180px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="bank_acc_num" FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Account#" FilterControlAltText="Filter bank_acc_num column" SortExpression="bank_acc_num" DataField="bank_acc_num"
                                        ColumnGroupName="Issuer">
                                        <ItemTemplate>
                                            <asp:Label ID="lblIssAcc" runat="server" Text='<%# Eval("bank_acc_num") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridNumericColumn UniqueName="amt_chk" DataType="System.Decimal" AllowFiltering="true"
                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" FilterControlAltText="Filter amt_chk column" HeaderText="Amount" SortExpression="amt_chk" DataField="amt_chk"
                                        DataFormatString="{0:n2}">
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Middle" />
                                        <ItemStyle HorizontalAlign="Right" Width="100px" VerticalAlign="Middle" />
                                    </telerik:GridNumericColumn>
                                    <telerik:GridTemplateColumn UniqueName="tin_num" HeaderText="SSN/TIN" AutoPostBackOnFilter="true"
                                        AllowFiltering="true" FilterControlWidth="65%" FilterControlAltText="Filter tin_num column" SortExpression="tin_num" DataField="tin_num"
                                        ColumnGroupName="Recipient">
                                        <ItemTemplate>
                                            <asp:Label ID="lblssn" runat="server" Text='<%# Eval("tin_num") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" Width="80px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="name" HeaderText="Name" AllowFiltering="true"
                                        AutoPostBackOnFilter="true" FilterControlWidth="92%" FilterControlAltText="Filter name column" SortExpression="name" DataField="name"
                                        ColumnGroupName="Recipient">
                                        <ItemTemplate>
                                            <asp:Label ID="lblFirstName" runat="server" Text='<%# Eval("name") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="300px" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" Width="300px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="prov_bank_name" FilterControlWidth="85%" AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Bank Name" FilterControlAltText="Filter prov_bank_name column" SortExpression="prov_bank_name" DataField="prov_bank_name"
                                        ColumnGroupName="Recipient">
                                        <ItemTemplate>
                                            <asp:Label ID="lblBankAccName" runat="server" Text='<%# Eval("prov_bank_name") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="180px" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" Width="180px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="prov_acc_num" FilterControlWidth="75%" AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Account#" FilterControlAltText="Filter prov_acc_num column" SortExpression="prov_acc_num" DataField="prov_acc_num"
                                        ColumnGroupName="Recipient">
                                        <ItemTemplate>
                                            <asp:Label ID="lblAccNum" runat="server" Text='<%# Eval("prov_acc_num") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" Width="120px" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="status" FilterControlWidth="65%" AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="EFT Status" FilterControlAltText="Filter status column" SortExpression="status" DataField="status">
                                        <ItemTemplate>
                                            <asp:Label ID="lblEFTStatus" runat="server" Text='<%# Eval("status") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Middle" />
                                        <ItemStyle HorizontalAlign="Left" Width="80px" VerticalAlign="Middle" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="ref_no" FilterControlWidth="60%"
                                        AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="EFT Ref#"
                                        FilterControlAltText="Filter ref_no column" SortExpression="ref_no" DataField="ref_no">
                                        <ItemTemplate>
                                            <asp:Label ID="lblEFTRef" runat="server" Text='<%# Eval("ref_no") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="70px" VerticalAlign="Middle" />
                                        <ItemStyle HorizontalAlign="Right" Width="70px" VerticalAlign="Middle" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridDateTimeColumn UniqueName="era_date" DataType="System.DateTime" AutoPostBackOnFilter="true" FilterDateFormat="MM-dd-yyyy" PickerType="None"
                                        AllowFiltering="true" FilterControlWidth="80%" HeaderText="EFT Date"
                                        FilterControlAltText="Filter era_date column" SortExpression="era_date" DataFormatString="{0:MM-dd-yyyy}" DataField="era_date">
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Middle" />
                                        <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Middle" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridTemplateColumn UniqueName="era_bat_id" FilterControlWidth="70%" AllowFiltering="true" AutoPostBackOnFilter="true"
                                        FilterControlAltText="Filter era_bat_id column" HeaderText="EFT Batch#" SortExpression="era_bat_id" DataField="era_bat_id">
                                        <ItemTemplate>
                                            <asp:Label ID="lblERAbatid" runat="server" Text='<%# Eval("era_bat_id") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Middle" />
                                        <ItemStyle HorizontalAlign="Right" Width="100px" VerticalAlign="Middle" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="print_status" FilterControlWidth="65%" AutoPostBackOnFilter="true" AllowFiltering="true"
                                        HeaderText="ERA Status" FilterControlAltText="Filter print_status column" SortExpression="print_status" DataField="print_status">
                                        <ItemTemplate>
                                            <asp:Label ID="lblERAprintStatus" runat="server" Text='<%# Eval("print_status") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Middle" />
                                        <ItemStyle HorizontalAlign="Left" Width="90px" VerticalAlign="Middle" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn UniqueName="ach_file_bch_id" FilterControlWidth="68%"
                                        AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="ACH Batch#" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                        FilterControlAltText="Filter ach_file_bch_id column" SortExpression="ach_file_bch_id" DataField="ach_file_bch_id">
                                        <ItemTemplate>
                                            <asp:Label ID="lblACHbatch" runat="server" Text='<%# Eval("ach_file_bch_id") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Middle" />
                                        <ItemStyle HorizontalAlign="Right" Width="90px" VerticalAlign="Middle" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridDateTimeColumn UniqueName="ach_file_bch_date" DataType="System.DateTime" AutoPostBackOnFilter="true" FilterDateFormat="MM-dd-yyyy" PickerType="None"
                                        AllowFiltering="true" FilterControlWidth="80%" HeaderText="ACH Batch Date" FilterControlAltText="Filter ach_file_bch_date column" SortExpression="ach_file_bch_date"
                                        DataFormatString="{0:MM-dd-yyyy}" DataField="ach_file_bch_date" CurrentFilterFunction="EqualTo">
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Middle" />
                                        <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Middle" />
                                    </telerik:GridDateTimeColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr align="right">
                    <td>
                        <br />
                        <telerik:RadButton ID="rbDetails" runat="server" Text="Details" AutoPostBack="false"
                            Style="text-align: left" Width="80px" OnClientClicking="rbDetails_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwDetails" runat="server" Modal="true" Title="Details" Behaviors="Move,Close"
                            Width="655px" Height="250px" VisibleStatusbar="false" OnClientShow="rwDetails_OnClientShow">
                            <ContentTemplate>
                                <table id="tblDetails" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgDetails" runat="server"
                                                AllowSorting="false" Width="630px">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="OnGridCreated" OnCommand="rgDetails_oncommand" />
                                                </ClientSettings>
                                                <MasterTableView ClientDataKeyNames="ChkRegId,AmountPaid" AutoGenerateColumns="false">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" />
                                                    <ItemStyle VerticalAlign="Top" />
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            There are no records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn HeaderText="Claim Ref#" DataField="ClaimRef"
                                                            HeaderStyle-Width="30px">
                                                            <ItemStyle Width="30px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Amount" DataType="System.Decimal" DataFormatString="{0:n2}" DataField="AmountPaid"
                                                            HeaderStyle-Width="40px">
                                                            <ItemStyle HorizontalAlign="Right" Width="40px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Patient Name " UniqueName="PatName" DataField="PatName"
                                                            HeaderStyle-Width="60px">
                                                            <ItemStyle Width="60px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="MemberID" UniqueName="MemberId" DataField="MemberId"
                                                            HeaderStyle-Width="30px">
                                                            <ItemStyle Width="30px" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <asp:SqlDataSource ID="sdsViewEFTBatch" runat="server" ConnectionString="<%$ ConnectionStrings:MyConnStr %>"
                ProviderName="<%$ ConnectionStrings:MyConnStr.ProviderName %>"
                SelectCommand=" SELECT
	                                cr.chk_reg_id				        chk_reg_id
	                                , et.prov_tin				        tin_num
	                                , et.prov_name				        name
	                                , et.prov_bank_name				    prov_bank_name
	                                , et.prov_acc_num				    prov_acc_num
	                                , et.era_amount				        amt_chk
	                                , et.cli_grp_num				    grp_num
	                                , et.cli_bank_name				    bank_name
	                                , et.cli_acc_num				    bank_acc_num
	                                , et.era_status                     status
   	                                , et.era_ref_no                     ref_no
  	                                , TRUNC(et.era_date)                era_date
  	                                , eb.era_bat_id                     era_bat_id
  	                                , eb.era_status                     era_status
   	                                , eb.era_print_status               print_status
   	                                , eb.era_bat_date                   era_bat_date
	                                , acfb.ach_clm_file_bch_id			ach_file_bch_id
	                                , TRUNC(acfb.ach_file_bch_date)		ach_file_bch_date	 
                               FROM
	                                era_transactions 			        et
	                                JOIN check_register 			    cr		ON 	( et.era_txn_id = cr.era_txn_id )
	                                JOIN era_batches 			        eb 		ON 	( et.era_bat_id = eb.era_bat_id )
	                                LEFT JOIN ach_claim_file_details    acfd    ON  ( et.era_txn_id = acfd.era_txn_id  AND acfd.db_cr_type = 'DB'  )
   	                                LEFT JOIN ach_claim_file_batches    acfb    ON  ( acfd.ach_clm_file_bch_id = acfb.ach_clm_file_bch_id )
                              ORDER BY
   	                                grp_num
  	                                , tin_num "></asp:SqlDataSource>
        </div>
    </form>
</body>
</html>