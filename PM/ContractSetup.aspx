<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ContractSetup.aspx.vb" Inherits="PM_PMContract" %>

<%@ Register Src="~/Tools/ucGroupwithHealthcenter.ascx" TagName="ucGroupwithHealthcenter"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucPMContract.ascx" TagName="Contract" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucRevenueShare.ascx" TagName="ucRevenueShare" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucMiscCharges.ascx" TagName="ucMiscCharges" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCommission.ascx" TagName="ucCommission" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
   <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmContract" runat="server">
    <telerik:RadScriptManager ID="rsmCallFire" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPMContract" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramPMContract" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="PMContract">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="PMContract" LoadingPanelID="ralpPMContract" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <asp:HiddenField ID="hfHCId" runat="server" />
    <asp:HiddenField ID="hfHealthCenter" runat="server" />
    <telerik:RadScriptBlock ID="rcbErrCode" runat="server">
        <script type="text/javascript" language="javascript">

            function pageLoad() {
                GridCreated();
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }
            window.onresize = function () {
                GridCreated();
            }

            function GridCreated(sender, args) {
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
                var otherCtrolHt = 160;

                var decidedheight = browserWinHeight - otherCtrolHt;

                var tabStrip = $find("<%= rtsPMContractSetup.ClientID %>");
                if (tabStrip != null) {
                    if (tabStrip.get_selectedTab().get_text() == "Contract") {
                        var rgContract = $find("<%= ucPMContract.ClientID %>" + "_rgContract");
                        var scrollArea = rgContract.GridDataDiv;
                        var dataHeight = rgContract.get_masterTableView().get_element().clientHeight;
                        var contractHgt = (decidedheight * 0.35);

                        if (contractHgt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= ucPMContract.ClientID %>" + "_rgContract").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= ucPMContract.ClientID %>" + "_rgContract").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = contractHgt + "px";
                            $find("<%= ucPMContract.ClientID %>" + "_rgContract").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        if ($find("<%= ucPMContract.ClientID %>" + "_rgContract").get_masterTableView().get_selectedItems().length > 0) {

                            scrollArea.scrollTop = $find("<%= ucPMContract.ClientID %>" + "_rgContract").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }

                        var RevSharetab = $find("<%= rtbRevShare.ClientID %>");
                        if (RevSharetab != null) {


                            if (RevSharetab.get_selectedTab().get_text() == "Commission") {
                                var rgCommission = $find("<%= ucCommission.ClientID %>" + "_rgCommission")
                                var CommScrollArea = rgCommission.GridDataDiv;
                                var CommdataHeight = rgCommission.get_masterTableView().get_element().clientHeight;
                                var CommissionHgt = (decidedheight * 0.50);

                                if (CommScrollArea != null) {
                                    if (CommissionHgt > CommdataHeight) {
                                        CommScrollArea.style.height = CommdataHeight + 17 + "px";
                                        $find("<%= ucCommission.ClientID %>" + "_rgCommission").GridHeaderDiv.style.marginRight = "0px";
                                        $find("<%= ucCommission.ClientID %>" + "_rgCommission").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        CommScrollArea.style.height = CommdataHeight + "px";

                                        $find("<%= ucCommission.ClientID %>" + "_rgCommission").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                }
                            }


                            if (RevSharetab.get_selectedTab().get_text() == "Revenue Share") {

                                var rgRevShare = $find("<%= ucRevenueShare.ClientID %>" + "_rgRevenueShare")
                                var RevscrollArea = rgRevShare.GridDataDiv;
                                var RevdataHeight = rgRevShare.get_masterTableView().get_element().clientHeight;
                                var contractHgt = (decidedheight * 0.30);

                                if (RevscrollArea != null) {
                                    if (contractHgt > RevdataHeight) {
                                        RevscrollArea.style.height = RevdataHeight + 17 + "px";
                                        $find("<%= ucRevenueShare.ClientID %>" + "_rgRevenueShare").GridHeaderDiv.style.marginRight = "0px";
                                        $find("<%= ucRevenueShare.ClientID %>" + "_rgRevenueShare").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        RevscrollArea.style.height = contractHgt + "px";
                                        $find("<%= ucRevenueShare.ClientID %>" + "_rgRevenueShare").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }

                                    if ($find("<%= ucRevenueShare.ClientID %>" + "_rgRevenueShare").get_masterTableView().get_selectedItems().length > 0) {

                                        RevscrollArea.scrollTop = $find("<%= ucRevenueShare.ClientID %>" + "_rgRevenueShare").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                                    }
                                }

                                var rgRanges = $find("<%= ucRevenueShare.ClientID %>" + "_rgRanges")
                                var RangescrollArea = rgRanges.GridDataDiv;
                                var RangedataHeight = rgRanges.get_masterTableView().get_element().clientHeight;
                                var RangeHgt = (decidedheight * 0.30);

                                if (RangeHgt > RangedataHeight) {
                                    RangescrollArea.style.height = RangedataHeight + 17 + "px";
                                    $find("<%= ucRevenueShare.ClientID %>" + "_rgRanges").GridHeaderDiv.style.marginRight = "0px";
                                    $find("<%= ucRevenueShare.ClientID %>" + "_rgRanges").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    RangescrollArea.style.height = RangeHgt + "px";
                                    $find("<%= ucRevenueShare.ClientID %>" + "_rgRanges").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                if ($find("<%= ucRevenueShare.ClientID %>" + "_rgRanges").get_masterTableView().get_selectedItems().length > 0) {

                                    RangescrollArea.scrollTop = $find("<%= ucRevenueShare.ClientID %>" + "_rgRanges").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                                }

                                var rgProcGroup = $find("<%= ucRevenueShare.ClientID %>" + "_rgProcGroup")
                                var ProcscrollArea = rgProcGroup.GridDataDiv;

                                var ProcdataHeight = rgProcGroup.get_masterTableView().get_element().clientHeight;
                                var ProcHgt = (decidedheight * 0.30);
                                if (ProcHgt > ProcdataHeight) {
                                    ProcscrollArea.style.height = ProcdataHeight + 17 + "px";
                                    $find("<%= ucRevenueShare.ClientID %>" + "_rgProcGroup").GridHeaderDiv.style.marginRight = "0px";
                                    $find("<%= ucRevenueShare.ClientID %>" + "_rgProcGroup").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    ProcscrollArea.style.height = ProcHgt + "px";

                                    $find("<%= ucRevenueShare.ClientID %>" + "_rgProcGroup").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }


                                if ($find("<%= ucRevenueShare.ClientID %>" + "_rgProcGroup").get_masterTableView().get_selectedItems().length > 0) {

                                    ProcscrollArea.scrollTop = $find("<%= ucRevenueShare.ClientID %>" + "_rgProcGroup").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;

                                }
                            }

                        }

                    }
                    if (tabStrip.get_selectedTab().get_text() == "Misc Charges") {


                        var rgMiscCharges = $find("<%= ucMiscCharges.ClientID %>" + "_rgMiscCharges")
                        if (rgMiscCharges != null) {
                            var scrollArea = rgMiscCharges.GridDataDiv;
                            var dataHeight = rgMiscCharges.get_masterTableView().get_element().clientHeight;

                            if (scrollArea != null) {
                                if (decidedheight > dataHeight) {
                                    scrollArea.style.height = dataHeight + 17 + "px";
                                }
                                else {
                                    scrollArea.style.height = decidedheight + "px";
                                }
                            }
                        }
                    }

                }

            }


            function rbFind_OnClientClicked(sender, args) {
                ucSearchGroupWithHC();
                return false;
            }

            function ucSearchGroupWithHCResult(GrpNum, GrpID, hc_id, ACA_REPORT_BASIS, grpname, context) {
                document.getElementById("<%= hfGroupId.ClientID %>").value = GrpID;
                document.getElementById("<%= hfHCId.ClientID %>").value = hc_id;
                document.getElementById("<%= btnGroupSelect.ClientID %>").click();

            }
            function SelectedIndexChanged(sender, args) {

                var rtbGroupName = $find("<%= rtbGrpName.ClientID %>");
                var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                rtbGroupName.set_value(grpname);
                document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                document.getElementById("<%= btnGrpNumSelect.ClientID %>").click();

            }

            function Contract_OnClientTabSelected(sender, args) {
                GridCreated();
            }


            function RevShare_OnClientTabSelected(sender, args) {
                GridCreated();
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



            function rcbGroupWithHC_OnClientItemsRequesting(sender, args) {
                args.get_context()["MatchStr"] = sender.get_text();
            }


            var alertFlag = "YES";

            function rcbGroupWithHC_OnClientItemsRequested(sender, args) {

                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        var item = sender.findItemByValue(sender.get_value());
                        if (item != null) {
                            // item.select();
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

            function rcbGroupWithHC_OnClientSelectedIndexChanged(sender, args) {

                if (args.get_item() != null) {
                    document.getElementById("<%= hfGroupId.ClientID %>").value = args.get_item().get_attributes().getAttribute("GrpID");
                    $find("<%= rtbGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("GrpName"));
                    $find("rcbHealthCenter").set_value(args.get_item().get_value("hc_id"));
                    $find("rcbHealthCenter").set_text(sender.get_selectedItem().get_attributes().getAttribute("HCName"));
                    document.getElementById("<%= hfHealthCenter.ClientID %>").value = args.get_item().get_value("hc_id");

                }

            }

            // when tab select 
            function rcbGroupWithHC_OnClientKeyPressing(sender, args) {

                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {

                        sender.set_text(sender.get_highlightedItem().get_text());
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());


                    }
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <div id="divPMContract" runat="server">
        <table id="PMContract" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table id="tblContract" runat="server">
                        <tr>
                            <td>
                                <fieldset>
                                    <table>
                                        <tr>
                                            <td>
                                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                                    ToolTip="Search Groups" OnClientClick="return rbFind_OnClientClicked(this);" />
                                            </td>
                                            <td>
                                                <asp:Label ID="lblGrpName" Text="Group Num" runat="server"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadComboBox ID="rcbGroupWithHC" runat="server" Width="200px" Filter="Contains"
                                                    ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select" HighlightTemplatedItems="true"
                                                    EnableLoadOnDemand="true" DropDownWidth="760px" AppendDataBoundItems="true" MarkFirstMatch="true"
                                                    OnClientSelectedIndexChanged="rcbGroupWithHC_OnClientSelectedIndexChanged" AutoPostBack="true"
                                                    OnClientKeyPressing="rcbGroupWithHC_OnClientKeyPressing" OnClientItemsRequesting="rcbGroupWithHC_OnClientItemsRequesting"
                                                    OnClientItemsRequested="rcbGroupWithHC_OnClientItemsRequested">
                                                    <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetGroupsWithHC">
                                                    </WebServiceSettings>
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 80px;">
                                                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group #">
                                                                    </asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 230px">
                                                                    <asp:Label ID="lblName" runat="server" Text="Group Name">
                                                                    </asp:Label>
                                                                </td>   
                                                                <td align="left" style="width: 150px">
                                                                    <asp:Label ID="hcCode" runat="server" Text="HC Code">
                                                                    </asp:Label>
                                                                </td>   
                                                                <td align="left" style="width: 250px;">
                                                                    <asp:Label ID="lblHCName" runat="server" Text="Health Center">
                                                                    </asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 80px;">
                                            #= Text #
                                        </td>
                                        <td align="left" valign="top" style="width: 230px; white-space: normal;">
                                            #= Attributes.GrpName #
                                        </td>
                                        <td align="left" valign="top" style="width: 150px; white-space: normal;">
                                            #= Attributes.HCCode #
                                        </td>
                                        <td align="left" valign="top" style="width: 250px; white-space: normal;">
                                            #= Attributes.HCName #
                                        </td>
                                    </tr>
                                </table>
                                                    </ClientItemTemplate>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td>
                                                <asp:Label ID="lblGroupName" Text="Group Name" runat="server" />
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="250px"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td>
                                                <asp:Label ID="lblHeathCenter" runat="server" Text="Health Center"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadComboBox ID="rcbHealthCenter" runat="server" DataSourceID="sdsHealthCenter"
                                                    Width="230px" EmptyMessage="Select" DropDownWidth="400px" AutoPostBack="true" DataTextField="hc_name"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                    Filter="StartsWith" MarkFirstMatch="true" HighlightTemplatedItems="true" DataValueField="hc_id">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 140px">
                                                                    <asp:Label ID="lblHCCode" runat="server" Text="HC Code">
                                                                    </asp:Label>
                                                                </td> 
                                                                <td align="left" style="width: 250px;">
                                                                    <asp:Label ID="lblHHCName" runat="server" Text="Health Center">
                                                                    </asp:Label>
                                                                </td>  
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                    <table id="tblHealthCenter" runat="server" style="table-layout: fixed">
                                                        <tr>  
                                                            <td align="left" valign="top" style="width: 150px; white-space: normal;">   
                                                                <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Text='<%# Eval("amd_facility_code") %>'></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="width: 250px; white-space: normal;"> 
                                                                <asp:Label ID="lblHcName" runat="server" SkinID="NoBold" Text='<%# Eval("hc_name") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <UC:ucGroupwithHealthcenter ID="ucGroupwithHealthcenter" runat="server" />
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Button ID="btnGroupSelect" runat="server" Text="Hidden" Style="display: none;" />
                            </td>
                            <td>
                                <asp:Button ID="btnGrpNumSelect" runat="server" Text="Hidden" Style="display: none;" />
                            </td>
                        </tr>
                    </table>
                    <table id="tblBtnSelest" runat="server">
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfGroupId" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsPMContractSetup" runat="server" MultiPageID="rmpPMContract"
                        SelectedIndex="0" AutoPostBack="false" OnClientTabSelected="Contract_OnClientTabSelected">
                        <Tabs>
                            <telerik:RadTab Text="Contract" runat="server" PageViewID="rpvContract">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Misc Charges" runat="server" PageViewID="rpvMiscCharges" Value="MiscCharges">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmpPMContract" runat="server" SelectedIndex="0">
                        <telerik:RadPageView ID="rpvContract" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <UC:Contract ID="ucPMContract" runat="server" />
                                    </td>
                                </tr>
                            </table>
                            <telerik:RadTabStrip ID="rtbRevShare" runat="server" MultiPageID="rmpRevShare" SelectedIndex="0"
                                AutoPostBack="false" OnClientTabSelected="RevShare_OnClientTabSelected">
                                <Tabs>
                                    <telerik:RadTab Text="Revenue Share" runat="server" PageViewID="rpvRevenueShare">
                                    </telerik:RadTab>
                                    <telerik:RadTab Text="Commission" runat="server" PageViewID="rpvCommission">
                                    </telerik:RadTab>
                                </Tabs>
                            </telerik:RadTabStrip>
                            <telerik:RadMultiPage ID="rmpRevShare" runat="server" SelectedIndex="0" Width="100%">
                                <telerik:RadPageView ID="rpvRevenueShare" runat="server" Width="100%">
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <UC:ucRevenueShare ID="ucRevenueShare" runat="server" />
                                            </td>
                                        </tr>
                                    </table>
                                </telerik:RadPageView>
                                <telerik:RadPageView ID="rpvCommission" runat="server" Width="100%">
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <UC:ucCommission ID="ucCommission" runat="server" />
                                            </td>
                                        </tr>
                                    </table>
                                </telerik:RadPageView>
                            </telerik:RadMultiPage>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvMiscCharges" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <UC:ucMiscCharges ID="ucMiscCharges" runat="server" />
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
        <asp:SqlDataSource ID="sdsHealthCenter" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
                hc.hc_name
                , g.name
                , hc.hc_id
                , hc.amd_facility_code
FROM
                health_centers hc
                JOIN groups g  ON (g.grp_id=hc.grp_id)
WHERE
                g.grp_id=:P_GRP_ID
ORDER BY
                g.name, hc.hc_name">
            <SelectParameters>
                <asp:ControlParameter Name="P_GRP_ID" ControlID="hfGroupId" />
            </SelectParameters>
        </asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
