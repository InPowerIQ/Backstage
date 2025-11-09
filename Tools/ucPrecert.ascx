<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPrecert.ascx.vb" Inherits="Tools_ucPrecert" %>
<telerik:RadAjaxLoadingPanel ID="ralpPrecert" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow ID="rwPrecert" runat="server" Title="Pre-Certs" VisibleStatusbar="false"
    Width="725px" Height="320px" Modal="true" Opacity="100" Behaviors="Move,Close"
    KeepInScreenBounds="true">
    <ContentTemplate>
        <table id="tblPrecert" runat="server">
            <tr>
                <td>
                    <asp:Label ID="lblPatient" runat="server" Width="70px" Text="Patient:"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbPatient" runat="server" Width="120px" TabIndex="1" onkeydown="return PrecertTextBoxKeyPress(this,event);">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblCode" runat="server" Width="70px" Text="Code: "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbCode" runat="server" Width="120px" TabIndex="2" onkeydown="return PrecertTextBoxKeyPress(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblSchAuthDate" runat="server" Width="95px" Text="Sch Auth Date:"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpSchAuthDate" runat="server" Width="100px">
                        <DateInput ID="diSchAuthDate" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            TabIndex="3" runat="server" onkeydown="return PrecertTextBoxKeyPress(this, event);">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td>
                    <asp:Label ID="lblSchSurgDate" runat="server" Width="95px" Text="Sch Surg Date:"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpSchSurgDate" runat="server" Width="100px">
                        <DateInput ID="diSchSurgDate" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            TabIndex="4" runat="server" onkeydown="return PrecertTextBoxKeyPress(this, event);">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblDescription" runat="server" Width="70px" Text="Description:"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbDescription" runat="server" Width="150px" TabIndex="5" onkeydown="return PrecertTextBoxKeyPress(this,event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center">
                    <telerik:RadButton ID="rbPrecertFind" runat="server" Text="Find" AutoPostBack="false"
                        TabIndex="6" OnClientClicked="rbPrecertFind_OnClientClicked">
                    </telerik:RadButton>
                    <asp:Label ID="lbl" runat="server" Text=""></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgPrecert" runat="server" AllowPaging="false" Width="700px"
                        Font-Size="8pt" EnableViewState="false" AllowSorting="true">
                        <ClientSettings ClientEvents-OnCommand="rgPrecert_OnCommand" Selecting-AllowRowSelect="true"
                            Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnGridCreated="rgPrecert_OnGridCreated"
                            ClientEvents-OnRowSelected="selPrecert">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            CommandItemDisplay="None" AllowMultiColumnSorting="true">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="Patient" DataField="fid_ssn" SortExpression="fid_ssn"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="80px" ItemStyle-Width="80px" UniqueName="fid_ssn">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Member ID" DataField="member_id" SortExpression="member_id"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px" UniqueName="member_id">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Code" DataField="pre_cert_code" HeaderStyle-Font-Bold="true"
                                    SortExpression="pre_cert_code" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    HeaderStyle-Width="60px" ItemStyle-Width="60px" UniqueName="pre_cert_code">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Sch Auth Date" DataField="sch_auth_date" SortExpression="sch_auth_date"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                    UniqueName="sch_auth_date" HeaderStyle-Width="100px" ItemStyle-HorizontalAlign="Center">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Sch Surg Date" DataField="sch_surgery_date"
                                    SortExpression="sch_surgery_date" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false" HeaderStyle-Width="100px" UniqueName="sch_surgery_date"
                                    HeaderStyle-Wrap="false" ItemStyle-HorizontalAlign="Center">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Description" UniqueName="description" DataField="description"
                                    SortExpression="description" HeaderStyle-Width="230px" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left" ItemStyle-Wrap="true">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadScriptBlock ID="rsbPrecert" runat="server">
    <script type="text/javascript">
        function ucPrecertSearch() {
            $find("<%= rtbCode.ClientID %>").set_value("");
            $find("<%= rtbPatient.ClientID %>").set_value("");
            $find("<%= rdpSchAuthDate.ClientId %>").set_selectedDate("");
            $find("<%= rdpSchSurgDate.ClientID %>").set_selectedDate("");
            $find("<%= rtbDescription.ClientID %>").set_value("");
            $find("<%= rwPrecert.ClientID %>").show();
            PrecertEmptyGrid();
        }
        function rgPrecert_OnCommand(sender, args) {
            BindPreCertGrid();
            args.set_cancel(true);
        }
        function rgPrecert_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
        }
        var startPos = "";
        var endPos = "";
        var scrollPos = "";
        function rgPrecert_OnScroll(sender, args) {
            scrollPos = args.scrollTop;
            var perRecHeight = 25;
            startPos = Math.floor(args.scrollTop / perRecHeight) + 1;
            endPos = startPos + 10;
            document.getElementById("<%= lbl.ClientID %>").innerHTML = "";
            document.getElementById("<%= lbl.ClientID %>").innerHTML = "Scroll Top - " + scrollPos + " | Start - " + startPos + "End - " + endPos;

        }
        function selPrecert(sender, args) {
            ucPrecertSearchReturn(args.get_item().get_dataItem()["pre_cert_id"], args.get_item().get_dataItem()["patient_pty_id"], args.get_item().get_dataItem()["fid_ssn"],args.get_item().get_dataItem()["member_id"], args.get_item().get_dataItem()["facility_pty_id"], args.get_item().get_dataItem()["provider_pty_id"], args.get_item().get_dataItem()["ptyName"], args.get_item().get_dataItem()["ref_provider_pty_id"], args.get_item().get_dataItem()["sso_provider_pty_id"], args.get_item().get_dataItem()["pre_con_typ_id"], args.get_item().get_dataItem()["ben_id"], args.get_item().get_dataItem()["pre_adm_id"], args.get_item().get_dataItem()["pre_acu_id"], args.get_item().get_dataItem()["pre_rea_id"], args.get_item().get_dataItem()["ine_id"], args.get_item().get_dataItem()["rev_cod_id"]);

            $find("<%= rwPreCert.ClientID %>").close();
        }
        function rbPrecertFind_OnClientClicked(sender, args) {
            BindPreCertGrid();
        }
        function BindPreCertGrid() {
            if ($find("<%= rtbPatient.ClientID %>").get_value() != "") {
                if ($find("<%= rtbPatient.ClientID %>").get_value().length < 4) {
                    alert("Please enter more than three Characters");
                    PrecertEmptyGrid();
                    return false;
                }
            }
            $find("<%= ralpPreCert.ClientID %>").show("<%= rgPrecert.ClientID %>");
            var filterCond = "";
            var masterTableView = $find("<%= rgPrecert.ClientID %>").get_masterTableView();
            if ($find("<%= rtbPatient.ClientID %>").get_value() != "") {
                var rtbPatientValue = $find("<%= rtbPatient.ClientID %>").get_value().trim();
                if (rtbPatientValue.charAt(0) == "%" || rtbPatientValue.charAt(rtbPatientValue.length - 1) == "%") {
                    //If user enters % as first character, it will list out the records starts with that entered string
                    //If user enters % as last character, it will list out the records ends with that entered string
                    filterCond = filterCond + " ( fid_ssn like '" + $find("<%= rtbPatient.ClientID %>").get_value().trim() + "' OR member_id like '" + $find("<%= rtbPatient.ClientID %>").get_value().trim() + "')";
                } else {
                    //It will list out the records contains the entered string
                    filterCond = filterCond + " ( fid_ssn like '%" + $find("<%= rtbPatient.ClientID %>").get_value().trim() + "%' OR member_id like '%" + $find("<%= rtbPatient.ClientID %>").get_value().trim() + "%')";
                }
            }
            if ($find("<%= rtbCode.ClientID %>").get_value() != "") {

                if (filterCond != "") {filterCond = filterCond + " AND ";}
                filterCond = filterCond + " pre_cert_code like '" + $find("<%= rtbCode.ClientID %>").get_value() + "%'";
            }
            if ($find("<%= rtbDescription.ClientID %>").get_value() != "") {

                if (filterCond != "") { filterCond = filterCond + " AND "; }
                filterCond = filterCond + " upper(description) like '" + $find("<%= rtbDescription.ClientID %>").get_value() + "%'";

            }
            if ($find("<%= rdpSchAuthDate.ClientID %>").get_selectedDate() != null) {

                if (filterCond != "") { filterCond = filterCond + " AND "; }
                filterCond = filterCond + " sch_auth_date = '" + $find("<%= rdpSchAuthDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "'";
            }

            if ($find("<%= rdpSchSurgDate.ClientID %>").get_selectedDate() != null) {

                if (filterCond != "") { filterCond = filterCond + " AND "; }
                filterCond = filterCond + " sch_surgery_date = '" + $find("<%= rdpSchSurgDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "'";

            }
            masterTableView.clearSelectedItems();
            if (filterCond != "") {
                wsClaims.GetPrecertList(masterTableView.get_sortExpressions().toString(), filterCond, GetPrecertListSuccess, GetPrecertListFailure);
            }
            else {
                PrecertEmptyGrid();
                $find("<%= ralpPreCert.ClientID %>").hide("<%= rgPrecert.ClientID %>");
            }
            pageIndex = masterTableView.get_currentPageIndex();

        }
        var pageIndex = "";
        function GetPrecertListSuccess(PrecertList) {
            var rgPrecert = $find("<%= rgPrecert.ClientID %>").get_masterTableView();
            if (PrecertList.length > 0) {
                if (PrecertList[0].ErrMsg == "SUCCESS") {
                    rgPrecert.set_virtualItemCount(PrecertList[0].RowCount);
                    rgPrecert.set_dataSource(PrecertList);

                    rgPrecert.dataBind();

                }
                else {
                    alert(PrecertList[0].ErrMsg);
                }
            }
            else {
                PrecertEmptyGrid();
            }
            $find("<%= rwPreCert.ClientID %>").set_height(document.getElementById("<%= tblPreCert.ClientID %>").clientHeight + 50);
            $find("<%= rtbCode.ClientID %>").focus();
            $find("<%= ralpPreCert.ClientID %>").hide("<%= rgPrecert.ClientID %>");
            return false;
        }

        function GetPrecertListFailure(result) {
            $find("<%= ralpPreCert.ClientID %>").hide("<%= rgPrecert.ClientID %>");
            alert(result.get_message());
        }

        function PrecertEmptyGrid() {
            $find("<%= rgPrecert.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgPrecert.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwPreCert.ClientID %>").set_height(document.getElementById("<%= tblPreCert.ClientID %>").clientHeight + 50);
            $find("<%= rtbPatient.ClientID %>").focus();
        }
        function PrecertTextBoxKeyPress(sender, event) {             
            if (event.keyCode == 13 || event.keyCode == 10) {
                if (navigator.userAgent.indexOf("Chrome") != -1) {
                    $find("<%= rbPrecertFind.ClientID %>").focus();
                    rbPrecertFind_OnClientClicked();
                    return false;
                }
            }
        }
    </script>
</telerik:RadScriptBlock>
