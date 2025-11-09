<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucImagingEra.ascx.vb"
    Inherits="Tools_ucImagingEra" %>
<telerik:RadAjaxLoadingPanel ID="ralpSelEra" runat="server" Skin="Vista">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow runat="server" ID="rwImagingEra" VisibleStatusbar="false" Width="790px"
    Height="200px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close, Resize"
    KeepInScreenBounds="true" OnClientClose="rwImagingEra_OnClientClose" OnClientShow="rwImagingEra_OnClientShow">
    <ContentTemplate>
        <table id="tblEra" runat="server">
            <tr>
                <td>
                    <table id="tblFields" runat="server">
                        <tr>
                            <td style="width: 80px">
                                <asp:Label ID="lblPayerName" runat="server" Text="Payer Name"></asp:Label>
                            </td>
                            <td style="width: 170px">
                                <telerik:RadTextBox ID="rtbPayerName" runat="server" onkeydown="return TextBoxKeyPress(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td nowrap="nowrap" style="width: 50px">
                                <asp:Label ID="lblPayerId" runat="server" Text="Payer ID"></asp:Label>
                            </td>
                            <td colspan="3">
                                <telerik:RadTextBox ID="rtbPayerId" runat="server" onkeydown="return TextBoxKeyPress(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblAmountFrom" runat="server" Text="Amount From"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbAmtFrom" runat="server" onkeydown="return TextBoxKeyPress(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblAmtTo" runat="server" Text="To"></asp:Label>
                            </td>
                            <td style="width: 170px;">
                                <telerik:RadTextBox ID="rtbAmtTo" runat="server" onkeydown="return TextBoxKeyPress(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblImagDocNum" runat="server" Text="Doc Num "></asp:Label>
                            </td>
                            <td style="width: 55px;">
                                <telerik:RadTextBox ID="rtbImagDocNum" runat="server" onkeydown="return TextBoxKeyPress(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="6" align="center">
                                <telerik:RadButton ID="rbEraFind" runat="server" OnClientClicked="rbEraFind_OnClientClicked"
                                    AutoPostBack="false" Text="Find">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td id="tdLinkERA" runat="server">
                    <telerik:RadGrid ID="rgImagingEra" runat="server" PageSize="100" AllowSorting="True"
                        AutoGenerateColumns="False" GridLines="None" HeaderStyle-HorizontalAlign="Center"
                        EnableViewState="false" ShowStatusBar="True" Width="736px">
                        <ClientSettings Selecting-AllowRowSelect="true">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgImagingEra_OnGridCreated" OnRowSelecting="rgImagingEra_OnRowSelecting"
                                OnRowSelected="rgImagingEra_OnRowSelected" OnCommand="rgImagingEra_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn UniqueName="SelectColumn">
                                    <HeaderStyle HorizontalAlign="center" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" Width="50px" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="EraID" FilterControlAltText="Filter EraID column"
                                    SortExpression="EraID" UniqueName="EraID" Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PayerID" FilterControlAltText="Filter PayerID column"
                                    HeaderText="Payer ID" SortExpression="PayerID" UniqueName="PayerID">
                                    <HeaderStyle Width="100px" Font-Bold="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PayerName" FilterControlAltText="Filter PayerName column"
                                    HeaderText="Payer Name" SortExpression="PayerName" UniqueName="PayerName">
                                    <HeaderStyle Width="170px" Font-Bold="true" />
                                    <ItemStyle Width="170px" HorizontalAlign="Left" VerticalAlign="top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                    HeaderText="Amount" SortExpression="Amount" UniqueName="Amount" DataFormatString="{0:n2}">
                                    <HeaderStyle Width="80px" Font-Bold="true" />
                                    <ItemStyle Width="80px" HorizontalAlign="Right" VerticalAlign="top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="DocNumber" FilterControlAltText="Filter DocNumber column"
                                    HeaderText="Doc Num" SortExpression="DocNumber" UniqueName="DocNumber">
                                    <HeaderStyle Width="120px" Font-Bold="true" />
                                    <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td id="tdDelinkERA" runat="server">
                    <telerik:RadGrid ID="rgDelinkERA" runat="server" PageSize="100" AllowSorting="True"
                        AutoGenerateColumns="False" GridLines="None" HeaderStyle-HorizontalAlign="Center"
                        EnableViewState="false" ShowStatusBar="True" Width="736px">
                        <ClientSettings Selecting-AllowRowSelect="true">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgDelinkERA_OnGridCreated" OnCommand="rgDelinkERA_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="EraID" FilterControlAltText="Filter EraID column"
                                    SortExpression="EraID" UniqueName="EraID" Display="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PayerID" FilterControlAltText="Filter PayerID column"
                                    HeaderText="Payer ID" SortExpression="PayerID" UniqueName="PayerID">
                                    <HeaderStyle Width="100px" Font-Bold="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PayerName" FilterControlAltText="Filter PayerName column"
                                    HeaderText="Payer Name" SortExpression="PayerName" UniqueName="PayerName">
                                    <HeaderStyle Width="170px" Font-Bold="true" />
                                    <ItemStyle Width="170px" HorizontalAlign="Left" VerticalAlign="top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                    HeaderText="Amount" SortExpression="Amount" UniqueName="Amount" DataFormatString="{0:n2}">
                                    <HeaderStyle Width="80px" Font-Bold="true" />
                                    <ItemStyle Width="80px" HorizontalAlign="Right" VerticalAlign="top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="DocNumber" FilterControlAltText="Filter DocNumber column"
                                    HeaderText="Doc Num" SortExpression="DocNumber" UniqueName="DocNumber">
                                    <HeaderStyle Width="120px" Font-Bold="true" />
                                    <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn HeaderText="" UniqueName="Delink">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkDelink" runat="server" Text="De-Link" ForeColor="Blue" OnClientClick="return lnkDelink_OnClientClick(this);"></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle Width="90px" />
                                    <ItemStyle Width="90px" HorizontalAlign="Center" VerticalAlign="top" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<asp:Button ID="btnImagingEra" runat="server" Style="display: none;" />
<asp:HiddenField ID="hfImagGrpID" runat="server" />
<asp:HiddenField ID="hfImagAmount" runat="server" />
<asp:HiddenField ID="hfImagCarrier" runat="server" />
<asp:HiddenField ID="hfImagSchool" runat="server" />
<asp:HiddenField ID="hfImagEdiERAId" runat="server" />
<asp:HiddenField ID="hfImagDocNum" runat="server" />
<asp:HiddenField ID="hfViewContextImaging" runat="server" />
<asp:Button ID="btnEraReceipt" runat="server" Style="display: none;" />
<div id="divScript" runat="server">
    <telerik:RadScriptBlock ID="rsbSelectReceipts" runat="server">
        <script type="text/javascript">

            var browserWinHeight;

            function rgDelinkERA_OnCommand(sender, args) {

            }

            function rgDelinkERA_OnGridCreated(sender, args) {
                var decidedHt = 300;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 25 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }

            }

            function TextBoxKeyPress(sender, event) {
                if (event.keyCode == 13 || event.keyCode == 10) {

                    if (sender.innerHTML != "") {
                        $find("<%=rbEraFind.ClientID %>").click();
                        sender.focus();
                    }
                    else {
                        EmptyReceiptsGrid();
                        sender.focus();
                    }
                }
            }

            function lnkDelink_OnClientClick(sender, args) {
                var ediERAID = document.getElementById("<%=hfImagEdiERAId.clientID %>").value;
                wsPMSystem.GetERADelink(ediERAID,
            function GetERADelinkSuccess(result) {
                if (result == "SUCCESS") {
                    document.getElementById("<%=hfImagEdiERAId.clientID %>").value = "";
                    $find("<%= ralpSelEra.ClientID %>").show("<%= rgDelinkERA.ClientID %>");
                    ucImagingEra();
                    return false;
                }
                else {
                    alert(result);
                }

            }, function GetERADelinkFailure(result) {
                alert("Problem while delink ERA.Please contact Adminstrator");
            });
                return false;

            }


            function ucImagingEra() {
                $find("<%= rtbAmtFrom.ClientID %>").set_value("0.00");
                $find("<%= rtbAmtTo.ClientID %>").set_value(document.getElementById("<%=hfImagAmount.clientID %>").value);
                $find("<%= rtbImagDocNum.ClientID %>").set_value(document.getElementById("<%=hfImagDocNum.clientID %>").value)
                BindEraGrid();
                return false;
            }

            function rgImagingEra_OnGridCreated(sender, args) {
                var decidedHt = 250;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 10 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }
            }

            function rgImagingEra_OnRowSelecting(sender, args) {
                if (document.getElementById("<%=hfViewContextImaging.ClientID %>").value == "View") {
                    args.set_cancel(true);
                }
            }

            function rgImagingEra_OnRowSelected(sender, args) {
                ucEraReturn(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndex()], "EraID").innerHTML);
                return false;
                $find("<%=rwImagingEra.ClientID %>").close();

            }
            function rbEraFind_OnClientClicked(sender, args) {
                BindEraGrid();
                $find("<%= ralpSelEra.ClientID %>").show("<%= rgImagingEra.ClientID %>");
                return false;
            }
            function BindEraGrid() {          
                var ImaGrpID = document.getElementById("<%=hfImagGrpID.clientID %>").value;
                var ImaAmount = document.getElementById("<%=hfImagAmount.clientID %>").value;
                var ImaCarrier = document.getElementById("<%=hfImagCarrier.clientID %>").value;
                var ImaSchool = document.getElementById("<%=hfImagSchool.clientID %>").value;
                var ImagEDIEraID = document.getElementById("<%=hfImagEdiERAId.clientID %>").value;

                if (ImagEDIEraID == "") {
                    document.getElementById("<%=tblFields.clientID %>").style.display = "";
                    document.getElementById("<%=tdDelinkERA.clientID %>").style.display = 'none';
                    document.getElementById("<%=tdLinkERA.clientID %>").style.display = "";
                }
                else {
                    document.getElementById("<%=tblFields.clientID %>").style.display = 'none';
                    document.getElementById("<%=tdLinkERA.clientID %>").style.display = 'none';
                    document.getElementById("<%=tdDelinkERA.clientID %>").style.display = "";
                }

                var filterCond = "";
                var masterTableView = $find("<%=rgImagingEra.ClientID  %>").get_masterTableView();             

                if ($find("<%= rtbPayerName.ClientID %>").get_value() != "") {
                    filterCond = filterCond + " AND payer_name like '" + $find("<%= rtbPayerName.ClientID %>").get_value() + "%'";
                }
                if ($find("<%= rtbPayerId.ClientID %>").get_value() != "") {
                    filterCond = filterCond + " AND payer_id like '" + $find("<%= rtbPayerId.ClientID %>").get_value() + "%'";
                }
                if ($find("<%= rtbImagDocNum.ClientID %>").get_value() != "") {
                    filterCond = filterCond + " AND CHECK_NUMBER like '" + $find("<%= rtbImagDocNum.ClientID %>").get_value() + "%'";
                }
                if (($find("<%= rtbAmtFrom.ClientID %>").get_value() != "") && ($find("<%= rtbAmtTo.ClientID %>").get_value() != "")) {
                    filterCond = filterCond + " AND total_payment_amt  between " + $find("<%= rtbAmtFrom.ClientID %>").get_value() + " and " + $find("<%= rtbAmtTo.ClientID %>").get_value() + "";
                }
                else if ($find("<%= rtbAmtFrom.ClientID %>").get_value() != "") {
                    filterCond = filterCond + " AND total_payment_amt  >= " + $find("<%= rtbAmtFrom.ClientID %>").get_value() + "";
                }
                else if ($find("<%= rtbAmtTo.ClientID %>").get_value() != "") {
                    filterCond = filterCond + " AND total_payment_amt  <= " + $find("<%= rtbAmtTo.ClientID %>").get_value() + "";
                }

                // Added EdiERAID as a additional parameter
                masterTableView.clearSelectedItems();
                if (ImaGrpID == "") {
                    alert("Please select School");
                    return false;
                }
                else {
                    if (filterCond != "") {
                        wsPMSystem.GetEraReceipts(masterTableView.get_sortExpressions().toString(), filterCond, ImaGrpID, ImagEDIEraID, ImaAmount, "Yes", GetEraListSuccess);
                    }

                    else if (filterCond == "") {
                        wsPMSystem.GetEraReceipts(masterTableView.get_sortExpressions().toString(), filterCond, ImaGrpID, ImagEDIEraID, ImaAmount, "No", GetEraListSuccess);
                    }

                    else {
                        EmptyEraGrid();
                        $find("<%= ralpSelEra.ClientID %>").hide("<%= rgImagingEra.ClientID %>");
                    }
                }

                return false;
            }
            function GetEraListSuccess(EraList) {
                var ImaGrpID = document.getElementById("<%=hfImagGrpID.clientID %>").value;
                var ImaAmount = document.getElementById("<%=hfImagAmount.clientID %>").value;
                var ImaCarrier = document.getElementById("<%=hfImagCarrier.clientID %>").value;
                var ImaSchool = document.getElementById("<%=hfImagSchool.clientID %>").value;
                var ImagEDIEraID = document.getElementById("ucImagingEra_hfImagEdiERAId").value;
                var rgImagingEra = $find("<%= rgImagingEra.ClientID %>").get_masterTableView();
                var rgDelinkERA = $find("<%= rgDelinkERA.ClientID %>").get_masterTableView();

                if (ImagEDIEraID == "") {

                    if (EraList.length > 0) {
                        if (EraList[0].ErrMsg == "SUCCESS") {
                            rgImagingEra.set_dataSource(EraList);
                            rgImagingEra.dataBind();

                        }
                        else {
                            alert(EraList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyEraGrid();
                    }

                    rgImagingEra_OnGridCreated($find("<%= rgImagingEra.ClientID %>"), '');
                    $find("<%=rwImagingEra.ClientID %>").set_title("Select ERA - Doc Num: " + document.getElementById("<%=hfImagDocNum.clientID %>").value + "; Amount: " +  ImaAmount + "; School: " + ImaSchool + "; Carrier: " + ImaCarrier);
                    $find("<%=rwImagingEra.ClientID %>").show();
                    $find("<%= rwImagingEra.ClientID %>").set_height(document.getElementById("<%= tdLinkERA.ClientID %>").clientHeight + 150);
                    $find("<%= ralpSelEra.ClientID %>").hide("<%= rgImagingEra.ClientID %>");
                    $find("<%= ralpSelEra.ClientID %>").hide("<%= rgDelinkERA.ClientID %>");

                }
                else {
                    if (EraList.length > 0) {
                        if (EraList[0].ErrMsg == "SUCCESS") {
                            rgDelinkERA.set_dataSource(EraList);
                            rgDelinkERA.dataBind();

                        }
                        else {
                            alert(EraList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyEraGrid();
                    }

                    rgDelinkERA_OnGridCreated($find("<%= rgDelinkERA.ClientID %>"), '');
                    $find("<%=rwImagingEra.ClientID %>").set_title("Matched ERA - Doc Num: " + document.getElementById("<%=hfImagDocNum.clientID %>").value + "; Amount: " + ImaAmount + "; School: " + ImaSchool + "; Carrier: " + ImaCarrier);
                    $find("<%=rwImagingEra.ClientID %>").show();
                    $find("<%= rwImagingEra.ClientID %>").set_height(document.getElementById("<%= tdDelinkERA.ClientID %>").clientHeight + 80);
                    $find("<%= ralpSelEra.ClientID %>").hide("<%= rgDelinkERA.ClientID %>");

                }

            }



            function EmptyEraGrid() {
                $find("<%= rgImagingEra.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%= rgImagingEra.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgImagingEra.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwImagingEra.ClientID %>").set_height(220);
                $find("<%= rgImagingEra.ClientID %>").GridDataDiv.style.height = "50px"
            }

            function rwImagingEra_OnClientClose(sender, args) {
                $find("<%= rtbPayerName.ClientID %>").set_value("");
                $find("<%= rtbPayerId.ClientID %>").set_value("");
                $find("<%= rtbAmtFrom.ClientID %>").set_value("");
                $find("<%= rtbAmtTo.ClientID %>").set_value("");
                if (typeof ucImagingERAClose == 'function')
                    ucImagingERAClose();
            }


            function rwImagingEra_OnClientShow(sender, args) {
                rgImagingEra_OnGridCreated($find("<%= rgImagingEra.ClientID %>"), '');
            }
            function rgImagingEra_OnCommand(sender, args) {
            }

        </script>
    </telerik:RadScriptBlock>
</div>
