<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPatientInfo.ascx.vb"
    Inherits="Tools_ucPatientInfo" %>
<telerik:RadAjaxLoadingPanel ID="ralpSelFind" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow ID="rwFindAndUpdate" runat="server" Width="650px" Height="300px"
    Behaviors="Close,Resize,Move" VisibleStatusbar="false" Title="Accident">
    <ContentTemplate>
        <table id="tblPatientInfo" runat="server" width="100%">
            <tr>
                <td>
                    <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbSSN" runat="server" TabIndex="1"   ClientEvents-OnKeyPress="OnKeyPress">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblAcdtDate" runat="server" Text="Accident Date"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpAcdtDate" runat="server" TabIndex="2">
                        <DateInput DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy" runat="server"
                            ClientEvents-OnKeyPress="OnKeyPress">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbName" runat="server" TabIndex="3" ClientEvents-OnKeyPress="OnKeyPress">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblFirstName" Text="FirstName" runat="server"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbFirstName" runat="server" TabIndex="4" ClientEvents-OnKeyPress="OnKeyPress">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td align="center" colspan="4">
                    <telerik:RadButton ID="rbtnSearch" Text="Search" runat="server" AutoPostBack="false"
                        OnClientClicked="rbtnSearch_OnClientClicked" TabIndex="5">
                    </telerik:RadButton>
                    <asp:Label ID="lbl" runat="server" Text=""></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgFind" runat="server" AllowSorting="true" AllowPaging="false"
                        Font-Size="8pt" Width="620px" TabIndex="4">
                        <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="selAccidents"
                            Selecting-AllowRowSelect="true" ClientEvents-OnGridCreated="rgFind_OnGridCreated"
                            ClientEvents-OnCommand="rgFind_OnCommand">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true">
                            <NoRecordsTemplate>
                                <center>
                                    No Accident records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="SSN" DataField="fid_ssn" SortExpression="fid_ssn"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Name" DataField="name" SortExpression="name"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Middle Initial" DataField="middle_initial" SortExpression="middle_initial"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px" Visible="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="First Name" DataField="First_Name" SortExpression="First_Name"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Accident Date" DataField="acdt_date" SortExpression="acdt_date"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" DataFormatString="{0:d}" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Accident Code" DataField="acdt_code" SortExpression="acdt_code"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Description" DataField="description" SortExpression="description"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock runat="server" ID="rsbPatientInfo">
    <script type="text/javascript">

        var pageIndex = "", startPos = "", endPos = "", scrollPos = "";
        function ucPatientInfo() {
            $find("<%= rtbSSN.ClientID %>").set_value("");
            $find("<%= rtbName.ClientID %>").set_value("");
            $find("<%= rtbFirstName.ClientID %>").set_value("");
            $find("<%= rwFindAndUpdate.ClientID %>").show();
            EmptyPatientGrid();
        }

        function EmptyPatientGrid() {
            $find("<%= rgFind.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgFind.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwFindAndUpdate.ClientID %>").set_height(document.getElementById("<%= tblPatientInfo.ClientID %>").clientHeight + 50);
            $find("<%= rtbSSN.ClientID %>").focus();
            
        }

        function rgFind_OnCommand(sender, args) {
            BindFindGrid();
            args.set_cancel(true);
        }


        function BindFindGrid() {
            $find("<%= ralpSelFind.ClientID %>").show("<%= rgFind.ClientID %>");
            var filterCond = "";
            var masterTableView = $find("<%= rgFind.ClientID %>").get_masterTableView();
            if ($find("<%= rtbName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND name like '" + $find("<%= rtbName.ClientID %>").get_value() + "%'";
            }

            if ($find("<%= rtbFirstName.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND First_Name like '" + $find("<%= rtbFirstName.ClientID %>").get_value() + "%'";
            }

            if ($find("<%= rtbSSN.ClientID %>").get_value() != "") {
                filterCond = filterCond + " AND fid_ssn like '" + $find("<%= rtbSSN.ClientID %>").get_value() + "%'";
            }

            if ($find("<%= rdpAcdtDate.ClientID %>").get_selectedDate() != null) {
                filterCond = filterCond + " AND acdt_date = '" + $find("<%= rdpAcdtDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
            }
            pageIndex = masterTableView.get_currentPageIndex();
            wsClaims.GetAccidentList(masterTableView.get_sortExpressions().toString(), filterCond, GetFindListSuccess, GetFindListFailure);
        }

        function GetFindListSuccess(FindList) {
            var rgFind = $find("<%=  rgFind.ClientID %>").get_masterTableView();
            if (FindList.length > 0) {
                if (FindList[0].ErrMsg == "SUCCESS") {
                    rgFind.set_virtualItemCount(FindList[0].RowCount);
                    rgFind.set_dataSource(FindList);
                    rgFind.dataBind();
                }
                else {
                    alert(FindList[0].ErrMsg);
                }
            }
            else {
                EmptyPatientGrid();
            }
            $find("<%= rwFindAndUpdate.ClientID %>").set_height(document.getElementById("<%= tblPatientInfo.ClientID %>").clientHeight + 50);
            $find("<%= rtbSSN.ClientID %>").focus();
            $find("<%= ralpSelFind.ClientID %>").hide("<%= rgFind.ClientID %>");
            return false;
        }

        function GetFindListFailure(result) {
            $find("<%= ralpSelFind.ClientID %>").hide("<%= rgFind.ClientID %>");
            alert("Problem in getting party list. Please contact administrator.");
        }

        function rgFind_OnScroll(sender, args) {
            scrollPos = args.scrollTop;
            var perRecHeight = 25;
            startPos = Math.floor(args.scrollTop / perRecHeight) + 1;
            endPos = startPos + 10;
            document.getElementById("<%= lbl.ClientID %>").innerHTML = "";
            document.getElementById("<%= lbl.ClientID %>").innerHTML = "Scroll Top - " + scrollPos + " | Start - " + startPos + "End - " + endPos;
        }

        function rbtnSearch_OnClientClicked(sender, event) {
            BindFindGrid();
        }

        function selAccidents(sender, args) {
            $find("<%= rwFindAndUpdate.ClientID %>").close();
            ucPatientInfoReturn(args.get_item().get_dataItem()["Pty_ID"], args.get_item().get_dataItem()["fid_ssn"], args.get_item().get_dataItem()["name"], args.get_item().get_dataItem()["First_Name"], args.get_item().get_dataItem()["middle_initial"], args.get_item().get_dataItem()["acdt_code"], args.get_item().get_dataItem()["acdt_date"], args.get_item().get_dataItem()["description"]);
        }

        function rgFind_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
        }

        function OnKeyPress(sender, args) {
            if (args.get_domEvent() != null) {
                // when the keybord event is Enter key event             
                if (args._keyCode == 13) {
                    $find("<%= rbtnSearch.ClientID %>").click();
                }
            }
        }

    </script>
</telerik:RadScriptBlock>
