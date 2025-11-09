<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucSelectStudent.ascx.vb"
    Inherits="ucSelectStudent" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="GroupSearch" TagPrefix="UC" %>
<asp:HiddenField ID="hfCellSearch" runat="server" Value="No" />
<asp:HiddenField ID="hfGrpID" runat="server" />
<telerik:RadAjaxLoadingPanel ID="ralpSelStudent" runat="server" Skin="Vista">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow runat="server" ID="rwStudents" Title="Select Student" VisibleStatusbar="false"
    Width="640px" Height="220px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
    KeepInScreenBounds="true" OnClientClose="CloseStudentWindow">
    <ContentTemplate>
        <table id="tblStudents" runat="server">
            <tr>
                <td colspan="4" style="padding-bottom: 5px;">
                    <table width="100%" style="border-right: #cbdff2 1px solid; border-top: #cbdff2 1px solid;
                        border-left: #cbdff2 1px solid; border-bottom: #cbdff2 1px solid;">
                        <tr>
                            <td colspan="3" align="center" style="font-weight: bold; font-size: 14px; color: White;
                                font-family: 'segoe ui' ,Verdana, Arial, Helvetica, sans-serif; background-color: #17375D;">
                                <asp:Label ID="lblQuickSearch" runat="server" Text="Quick Search"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td align="right" style="padding-left: 32px;">
                                <asp:Label ID="lblQuickStudent" runat="server" Text="Student : ">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbSearchStudents" runat="server" AppendDataBoundItems="true" TabIndex="0"
                                    EmptyMessage="Select" DataTextField="name" DataValueField="ptyStuID" Width="270px"
                                    EnableLoadOnDemand="true" OnClientItemsRequesting="rcbSearchStudents_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbSearchStudents_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbSearchStudents_OnClientSelectedIndexChanged">
                                    <WebServiceSettings Path="../wsBackStage.asmx" Method="GetStudents">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <asp:CheckBox ID="chkShowAll" runat="server" Text="Show All?" TabIndex="1" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td colspan="4" align="center" style="font-weight: bold; font-size: 14px; color: White;
                    font-family: 'segoe ui' ,Verdana, Arial, Helvetica, sans-serif; background-color: #17375D;">
                    <asp:Label ID="lblSearchStudent" runat="server" Text="Search Student"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblLastName" runat="server" Text="Last Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbLastName" runat="server" Width="125px" TabIndex="3">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblFirstName" runat="server" Text="First Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="125px" TabIndex="4">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblStuID" runat="server" Text="Student ID : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbStudID" runat="server" Width="125px" TabIndex="5">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblGroup" runat="server" Text="Group : "></asp:Label>
                </td>
                <td>
                    <UC:GroupSearch ID="ucGroupForGrid" runat="server" />
                </td>
            </tr>
            <tr id="trCellSearch" runat="server">
                <td>
                    <asp:Label ID="lblStudentCell" runat="server" Text="Cell : "></asp:Label>
                </td>
                <td colspan="2">
                    <telerik:RadMaskedTextBox ID="rmtStudentCell" runat="server" Mask="###-###-####"
                        PromptChar=" " Width="125px" TabIndex="7">
                    </telerik:RadMaskedTextBox>
                </td>
            </tr>
            <tr>
                <td align="center" colspan="4">
                    <asp:LinkButton ID="lnkFind" runat="server" Width="50px" Text="Find" TabIndex="8" OnClientClick="return lnkFind_ClientClick(this);"
                        Style="width: 73px !important; height: 21px !important; text-align: center !important;
                        line-height: 21px !important; background-repeat: no-repeat !important; background-image: url('../Picture/Button.png') !important;
                        color: #000000 !important; text-decoration: none !important; cursor: pointer !important;"></asp:LinkButton>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgStudents" runat="server" AllowSorting="true" AllowPaging="true"
                        Width="600px" Font-Size="8pt" EnableViewState="false" PageSize="100">
                        <ClientSettings ClientEvents-OnCommand="rgStudents_OnCommand" Selecting-AllowRowSelect="true"
                            ClientEvents-OnRowSelected="selStudent" ClientEvents-OnGridCreated="rgStudents_OnGridCreated">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="200px" />
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true" CommandItemDisplay="None" Width="100%">
                            <NoRecordsTemplate>
                                <center>
                                    No Student records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn>
                                    <HeaderStyle Width="25px" />
                                    <ItemStyle Width="25px" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="Student ID" DataField="StudentID" SortExpression="StudentID"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                    <HeaderStyle Width="100px" />
                                    <ItemStyle Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Last Name" DataField="LastName" SortExpression="LastName"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                    <HeaderStyle Width="100px" />
                                    <ItemStyle Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="First Name" DataField="FirstName" SortExpression="FirstName"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                    <HeaderStyle Width="100px" />
                                    <ItemStyle Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Cell" DataField="Cell" SortExpression="Cell"
                                    UniqueName="Cell" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false">
                                    <HeaderStyle Width="70px" />
                                    <ItemStyle Width="70px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Group" DataField="GrpNum" SortExpression="GrpNum"
                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top"
                                    HeaderStyle-Wrap="false">
                                    <HeaderStyle Width="70px" />
                                    <ItemStyle Width="70px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="ptyStuID" Visible="false" DataField="StuID">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<div id="divScript" runat="server">
    <telerik:RadScriptBlock ID="rsbSelectStudent" runat="server">
        <script type="text/javascript">
            var alertFlag = "YES";
            function ucSelectStudents(grpID) {
                document.getElementById("<%= hfGrpID.ClientID %>").value = grpID;
                EmptyStudentGrid();
                $find("<%= rwStudents.ClientID %>").show();
                rgStudents_OnGridCreated($find("<%= rgStudents.ClientID %>"), "");
                if (grpID != "") {
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_element().style.display = "none";
                    document.getElementById("<%= lblGroup.ClientID %>").style.display = "none";
                }
                else {
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_element().style.display = "";
                    document.getElementById("<%= lblGroup.ClientID %>").style.display = "";
                }
                $find("<%= rcbSearchStudents.ClientID %>").get_inputDomElement().focus()
            }

            function lnkFind_ClientClick(sender, args) {
                BindStudentsGrid();
                return false;
            }

            // To bind Student grid after paging, sorting
            function rgStudents_OnCommand(sender, args) {
                if (args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize") {
                    BindStudentsGrid();
                    args.set_cancel(true)
                }
            }

            var RadwindowClose = "";
            // After selecting the student in grid, show that student in combobox
            function selStudent(sender, args) {
                ucSelectedStudentDetails(args.get_item().get_dataItem()["StuID"]);
                $find("<%= rwStudents.ClientID %>").close();

                return false;
            }

            function AssignStudentSessionValuesSuccess(result) {
                ucSelectedStudentDetails(result);
                RadwindowClose = "True";
                $find("<%= rwStudents.ClientID %>").close();
            }

            //To close student radwindow
            function CloseStudentWindow(sender, args) {
                $find("<%= rtbLastName.ClientID %>").set_value("");
                $find("<%= rtbFirstName.ClientID %>").set_value("");
                $find("<%= rtbStudID.ClientID %>").set_value("");
                $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearSelection();
                $find("<%= rgStudents.ClientID %>").get_masterTableView().set_currentPageIndex(0, true);
                $find("<%= rcbSearchStudents.ClientID %>").get_items().clear();
                $find("<%= rcbSearchStudents.ClientID %>").clearSelection();
                $find("<%= rcbSearchStudents.ClientID %>").hideDropDown();
                document.getElementById("<%= chkShowAll.ClientID %>").checked = false;
                if (RadwindowClose != "True") {
                    ucSelStudentWindowClose();
                }
                RadwindowClose = "";
            }

            // To display students based on filter conditions
            function BindStudentsGrid() {
                $find("<%= ralpSelStudent.ClientID %>").show("<%= rgStudents.ClientID %>");
                var filterCond = "";
                var cellCond = "";
                var masterTableView = $find("<%= rgStudents.ClientID %>").get_masterTableView();
                if ($find("<%= rtbLastName.ClientID %>").get_value() != "") {
                    var LastName = $find("<%= rtbLastName.ClientID %>").get_value();
                    LastName = LastName.toString().replace("'", "''");
                    filterCond = filterCond + " AND LastName like '" + LastName + "%'";
                }
                if ($find("<%= rtbFirstName.ClientID %>").get_value() != "") {
                    var FirstName = $find("<%= rtbFirstName.ClientID %>").get_value();
                    FirstName = FirstName.toString().replace("'", "''");
                    filterCond = filterCond + " AND FirstName like '" + FirstName + "%'";
                }
                if ($find("<%= rtbStudID.ClientID %>").get_value() != "") {
                    filterCond = filterCond + " AND StudentID like '" + $find("<%= rtbStudID.ClientID %>").get_value() + "%'";
                }
                if ($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() != "") {
                    filterCond = filterCond + " AND GrpID = " + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                }
                if ($find("<%= rmtStudentCell.ClientID %>") != null) {
                    if ($find("<%= rmtStudentCell.ClientID %>").get_value() != "") {
                        cellCond = $find("<%= rmtStudentCell.ClientID %>").get_value() + "|" + $find("<%= rmtStudentCell.ClientID %>").get_validationText();
                    }
                }
                if (document.getElementById("<%= hfGrpID.ClientID %>").value != "") {
                    filterCond = filterCond + " AND GrpID = " + document.getElementById("<%= hfGrpID.ClientID %>").value;
                }

                masterTableView.clearSelectedItems();
                if ((filterCond != "") || (cellCond != "")) {
                    $find("<%= rcbSearchStudents.ClientID %>").set_text("");
                    $find("<%= rcbSearchStudents.ClientID %>").get_items().clear();
                    $find("<%= rcbSearchStudents.ClientID %>").clearSelection();
                    $find("<%= rcbSearchStudents.ClientID %>").set_emptyMessage("Select");
                    wsBackStage.GetStudentList(masterTableView.get_currentPageIndex(), masterTableView.get_sortExpressions().toString(), filterCond, document.getElementById("<%= chkShowAll.ClientID %>").checked, cellCond, GetStudentsListSuccess, GetStudentsListFailure);
                }
                else {
                    EmptyStudentGrid();
                    $find("<%= ralpSelStudent.ClientID %>").hide("<%= rgStudents.ClientID %>");
                }

                return false;
            }

            // To bind students record in grid
            function GetStudentsListSuccess(studList) {
                var rgStudents = $find("<%= rgStudents.ClientID %>").get_masterTableView();
                if (studList.length > 0) {
                    if (studList[0].ErrMsg == "SUCCESS") {
                        rgStudents.set_dataSource(studList)
                        rgStudents.dataBind();
                    }
                    else {
                        alert(studList[0].ErrMsg);
                    }
                }
                else {
                    EmptyStudentGrid();
                }

                rgStudents_OnGridCreated($find("<%= rgStudents.ClientID %>"), "");
                $find("<%= rwStudents.ClientID %>").set_height(document.getElementById("<%= tblStudents.ClientID %>").clientHeight + 50);

                $find("<%= rtbLastName.ClientID %>").focus();
                $find("<%= ralpSelStudent.ClientID %>").hide("<%= rgStudents.ClientID %>")
            }

            function GetStudentsListFailure(result) {
                alert(result.get_message());
            }

            function TextBoxKeyEvent(sender, event, NextCtrl, PrevCtrl) {
                if (event.keyCode == 13 || event.keyCode == 10) { // While Pressing Enter Key

                    if ($find(sender) != null) {
                        $find(sender).set_value($find(sender).get_textBoxValue());
                    }
                    BindStudentsGrid();
                    return false;
                }
                else if ((event.shiftKey) && (event.keyCode == 9)) { // While Pressing Shift and Tab Key
                    if (PrevCtrl == $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_id()) {
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_inputDomElement().focus();
                    } else if (PrevCtrl == document.getElementById("<%= lnkFind.ClientID %>").id) {
                        document.getElementById("<%= lnkFind.ClientID %>").focus();
                    }
                    else {
                        $find(PrevCtrl).focus();
                    }
                    return false;
                }
                else if (event.keyCode == 9) { // While Pressing Tab Key
                    if (NextCtrl == $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_id()) {
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_inputDomElement().focus();
                    }
                    else if (NextCtrl == document.getElementById("<%= lnkFind.ClientID %>").id) {
                        document.getElementById("<%= lnkFind.ClientID %>").focus();
                    }
                    else {
                        $find(NextCtrl).focus();
                    }
                    return false;
                }
            }

            function LoadStudentsDate(sender, event, NextCtrl, PrevCtrl) {
                if (event.keyCode == 13 || event.keyCode == 10) { // While Pressing Enter Key
                    BindStudentsGrid();
                    return false;
                }
                else if ((event.shiftKey) && (event.keyCode == 9)) { // While Pressing Shift + Tab Key
                    $find(PrevCtrl).focus();
                    return false;
                }
                else if (event.keyCode == 9) { // While Pressing Tab Key
                    if (NextCtrl == document.getElementById("<%= lnkFind.ClientID %>").id) {
                        document.getElementById("<%= lnkFind.ClientID %>").focus();
                    } else {
                        $find(NextCtrl).focus();
                    }
                    return false;
                }
            }

            function rdpBirthDate_OnClientDateChanged(sender, args) {
                BindStudentsGrid();
            }

            function EmptyStudentGrid() {
                $find("<%= rgStudents.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%= rgStudents.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgStudents.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwStudents.ClientID %>").set_height(300);
            }

            function rcbSearchStudents_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["ShowAll"] = document.getElementById("<%= chkShowAll.ClientID %>").checked;
                args.get_context()["GrpID"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
            }

            function rcbSearchStudents_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        var item = sender.get_items().getItem(0);
                        //                    if (item != null) {
                        //                        item.select();
                        //                    }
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
                                alert("Problem in getting students. Please contact administrator");
                                return false;
                            }
                        }
                    }
                }

            }

            function rcbSearchStudents_OnClientSelectedIndexChanged(sender, args) {
                ucSelectedStudentDetails($find("<%= rcbSearchStudents.ClientID %>").get_value());
                $find("<%= rwStudents.ClientID %>").close();
            }

            function rgStudents_OnGridCreated(sender, args) {

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (200 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = 200 + "px";
                    }
                }
            }
                                
        </script>
    </telerik:RadScriptBlock>
</div>
