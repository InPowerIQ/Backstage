<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucClaimsEDILines.ascx.vb" Inherits="Tools_ucClaimsEDILines" %>

<telerik:RadAjaxLoadingPanel ID="ralpClaimsEDILines" runat="server"></telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbEDILines" runat="server">
    <script type="text/javascript">
        var ucClmEdiClmHdrId, ucClmEdiFrmTypCode, ucClmEdiSource;

        function ucClaimsEDILines(ClmHdrId, EdiSource, EdiFrmTypCode) {
            ucClmEdiClmHdrId = ClmHdrId;
            ucClmEdiFrmTypCode = EdiFrmTypCode;
            ucClmEdiSource = EdiSource;

            wsClaims.GetEDILines(ucClmEdiClmHdrId, GetEDILinesSuccess, GetEDILinesFailure);
            //EDI and UB92 claims
            if (ucClmEdiSource != "" && ucClmEdiFrmTypCode == "UB92") {
                document.getElementById("<%=tblPaper.ClientID %>").style.display = "none";
                $find("<%= rwEDILines.ClientID%>").set_title("EDI Lines");
            }

            //UB92 Claims
            else if (ucClmEdiFrmTypCode == "UB92") {
                document.getElementById("<%=tblPaper.ClientID %>").style.display = "inline";
                $find("<%= rtbRevCode.ClientID %>").set_value("");
                var rgEDILines = $find("<%=rgEDILines.ClientID %>").get_masterTableView();
                $find("<%= rwEDILines.ClientID%>").set_title("Rev Codes");
                rgEDILines.hideColumn(rgEDILines.getColumnByUniqueName("svc_line").get_element().cellIndex);
                rgEDILines.hideColumn(rgEDILines.getColumnByUniqueName("dos").get_element().cellIndex);
                rgEDILines.hideColumn(rgEDILines.getColumnByUniqueName("line_chg_amt").get_element().cellIndex);
                rgEDILines.hideColumn(rgEDILines.getColumnByUniqueName("repriced_amt").get_element().cellIndex);
            }
        }

        function GetEDILinesSuccess(EDILineResult) {
            //EDI and UB92 claims
            if (ucClmEdiSource != "" && ucClmEdiFrmTypCode == "UB92") {
                var rgEDILines = $find("<%= rgEDILines.ClientID %>").get_masterTableView();
                if (EDILineResult.length > 0) {
                    if (EDILineResult[0].ErrMsg == "SUCCESS") {
                        rgEDILines.set_dataSource(EDILineResult);
                        rgEDILines.dataBind();
                    }
                    else {
                        alert(EDILineResult[0].ErrMsg);
                    }
                }
                else {
                    EdiLineEmptyGrid();
                }
            }

            //UB92 Claims
            else if (ucClmEdiSource == "" && ucClmEdiFrmTypCode == "UB92") {
                EdiLineEmptyGrid();
            }
            $find("<%= rwEDILines.ClientID%>").show();

            if (ucClmEdiSource == "" && ucClmEdiFrmTypCode == "UB92") {
                $find("<%= rtbRevCode.ClientID %>").focus();
            }
            $find("<%= ralpClaimsEDILines.ClientID %>").hide("<%= divEDILines.ClientID %>");
        }

        function GetEDILinesFailure(EDILineResult) {
            $find("<%= ralpClaimsEDILines.ClientID %>").hide("<%= divEDILines.ClientID %>");
            alert(EDILineResult.get_message());
        }

        function EdiLineEmptyGrid() {
            var rgEDILines = $find("<%= rgEDILines.ClientID %>").get_masterTableView();
            rgEDILines.set_virtualItemCount(0);
            rgEDILines.set_dataSource(new Array());
            rgEDILines.dataBind();
            $find("<%= rwEDILines.ClientID %>").set_height(document.getElementById("<%= tblEDILines.ClientID %>").clientHeight + 90);
        }

        function rbRevCode_OnClientClicked(sender, args) {
            $find("<%= ralpClaimsEDILines.ClientID %>").show("<%= tblEDILines.ClientID %>");
            var filterCond = "";
            var convertedRevCode = parseInt($find("<%= rtbRevCode.ClientID %>").get_value());
            if ($find("<%= rtbRevCode.ClientID %>").get_value() != "") {
                if (convertedRevCode.toString() == "NaN") {
                    filterCond = filterCond + " upper(rev_code) like '" + $find("<%= rtbRevCode.ClientID %>").get_value() + "%'";
                }
                else {
                    filterCond = filterCond + " upper(rev_code) like '" + convertedRevCode + "%'";
                }
            }
            wsClaims.GetRevCodeGrid(filterCond, GetRevCodeGridsSuccess, GetRevCodeGridFailure);
        }

        function GetRevCodeGridsSuccess(RevCodeList) {
            if (RevCodeList.length > 0) {
                if (RevCodeList[0].ErrMsg == "SUCCESS") {
                    $find("<%= rgEDILines.ClientID %>").get_masterTableView().set_dataSource(RevCodeList);
                    $find("<%= rgEDILines.ClientID %>").get_masterTableView().dataBind();
                }
                else {
                    alert(RevCodeList[0].ErrMsg);
                }
            }
            else {
                EdiLineEmptyGrid();
            }
            $find("<%= ralpClaimsEDILines.ClientID %>").hide("<%= tblEDILines.ClientID %>");
            $find("<%= rwEDILines.ClientID %>").show();
        }

        function GetRevCodeGridFailure(RevCodeList) {
            $find("<%= ralpClaimsEDILines.ClientID %>").hide("<%= tblEDILines.ClientID %>");
            alert(RevCodeList.get_message());
        }

        function rwEDILines_OnClientShow(sender, args) {
            rgEDILines_OnGridCreated($find("<%= rgEDILines.ClientID %>"), '');
        }

        function rgEDILines_OnGridCreated(sender, args) {

            var decidedHt = 260;
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (scrollArea != null) {
                if (decidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgEDILines.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgEDILines.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = decidedHt + "px";
                    $find("<%= rgEDILines.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgEDILines.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }
            if ($find("<%= rwEDILines.ClientID %>") != null) {
                $find("<%= rwEDILines.ClientID %>").set_height(document.getElementById("<%= tblEDILines.ClientID %>").clientHeight + 100);
            }

        }

        function rgEDILines_OnCommand(sender, args) {
            args.set_cancel(true);
        }

        function rwEDILines_OnClientClose(sender, args) {
            if (typeof ucClaimsEDILinesRWClose == 'function')
                ucClaimsEDILinesRWClose();
        }
    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow ID="rwEDILines" EnableShadow="true" Behaviors="Move,Close,Resize"
    Width="850px" Height="570px" Top="20" Title="EDI Lines" Modal="true" VisibleStatusbar="false"
    OnClientShow="rwEDILines_OnClientShow" OnClientClose="rwEDILines_OnClientClose" KeepInScreenBounds="true" runat="server">
    <Shortcuts>
        <telerik:WindowShortcut CommandName="Close" Shortcut="Esc" />
    </Shortcuts>
    <ContentTemplate>
        <div id="divEDILines" runat="server">
            <table id="tblPaper" runat="server" width="100%" style="table-layout: fixed; display: none">
                <tr>
                    <td style="width: 80px">
                        <asp:Label ID="lblRevCode" runat="server" Text="Rev Code"></asp:Label>
                    </td>
                    <td style="width: 200px">
                        <telerik:RadTextBox ID="rtbRevCode" runat="server">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <telerik:RadButton ID="rbRevCode" runat="server" Text="Get Codes" AutoPostBack="false"
                            OnClientClicked="rbRevCode_OnClientClicked">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <table id="tblEDILines" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td colspan="3" valign="top">
                        <telerik:RadGrid ID="rgEDILines" GroupPanelPosition="Top" runat="server" AllowSorting="false"
                            AutoGenerateColumns="false" Width="100%">
                            <ClientSettings EnablePostBackOnRowClick="false">
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnCommand="rgEDILines_OnCommand" OnGridCreated="rgEDILines_OnGridCreated" />
                            </ClientSettings>
                            <MasterTableView HeaderStyle-HorizontalAlign="Center" AllowMultiColumnSorting="true"
                                HeaderStyle-Font-Bold="true" AutoGenerateColumns="false">
                                <Columns>
                                    <telerik:GridBoundColumn HeaderText="Line #" DataField="svc_line" SortExpression="svc_line"
                                        ItemStyle-HorizontalAlign="Right" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="50px"
                                        ItemStyle-Width="50px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="DOS" DataField="dos" SortExpression="dos" ItemStyle-HorizontalAlign="Center"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="true" HeaderStyle-Width="90px" ItemStyle-Width="90px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Charge Amt" DataField="line_chg_amt" SortExpression="line_chg_amt"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Right"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="70px"
                                        ItemStyle-Width="70px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Repriced Amt" DataField="repriced_amt" ItemStyle-HorizontalAlign="Right"
                                        SortExpression="repriced_amt" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="70px"
                                        ItemStyle-Width="70px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Rev Code" DataField="revCode" ItemStyle-HorizontalAlign="Left"
                                        SortExpression="revCode" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                        ItemStyle-Width="80px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Description" DataField="description" SortExpression="description"
                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="180px"
                                        ItemStyle-Width="180px">
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </div>
    </ContentTemplate>
</telerik:RadWindow>
