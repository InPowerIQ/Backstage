<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucSelectStudentName.ascx.vb" Inherits="Tools_ucSelectStudentName" %>


<div id="divScript" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpStudentsList" runat="server" Skin="Vista">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbStudentsList" runat="server">
        <script type="text/javascript">
            function pageLoad() {
                $(document).ready(function () {
                    $("input").attr("autocomplete", "off");
                });
            }
            
             function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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
           

            function ucSelectStudentName(grpID) {
                document.getElementById("<%= hfGrpID.ClientID %>").value = grpID
                $find("<%= rwStudentsList.ClientID %>").show();
                EmptyStudentsNameGrid();
                rgStudentsList_OnGridCreated($find("<%= rgStudentsList.ClientID %>"), "");
                $find("<%= rwStudentsList.ClientID %>").set_height(document.getElementById("<%= tblStudents.ClientID %>").clientHeight + 60);
                $find("<%= rtbLastName.ClientID %>").focus()
            }

            // To bind Student grid after paging, sorting
            function rgStudentsList_OnCommand(sender, args) {
                if (args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize") {
                    BindStudentsNameGrid();
                    args.set_cancel(true)
                }
            }

            function BindStudentsNameGrid() {
                $find("<%= ralpStudentsList.ClientID %>").show("<%= rgStudentsList.ClientID %>");
                var filterCond = "";

                var masterTableView = $find("<%= rgStudentsList.ClientID %>").get_masterTableView();
                if ($find("<%= rtbLastName.ClientID %>").get_value() != "") {
                    var LastName = $find("<%= rtbLastName.ClientID %>").get_value();
                    LastName=LastName.toString().replace("'", "''");
                    filterCond = filterCond + " AND LastName like '" + LastName + "%'";
                }
                if ($find("<%= rtbFirstName.ClientID %>").get_value() != "") {
                    var FirstName = $find("<%= rtbFirstName.ClientID %>").get_value();
                    FirstName=FirstName.toString().replace("'", "''");
                    filterCond = filterCond + " AND FirstName like '" + FirstName + "%'";
                }
                if ($find("<%= rtbStudID.ClientID %>").get_value() != "") {
                    filterCond = filterCond + " AND StudentID like '" + $find("<%= rtbStudID.ClientID %>").get_value() + "%'";
                }

                if (document.getElementById("<%= hfGrpID.ClientID %>").value != "") {
                    filterCond = filterCond + " AND GrpID = " + document.getElementById("<%= hfGrpID.ClientID %>").value;
                }
                masterTableView.clearSelectedItems();
                if ((filterCond != "")) {
                    wsBackStage.GetStudentNameList(masterTableView.get_currentPageIndex(), masterTableView.get_sortExpressions().toString(), filterCond, true, masterTableView.get_pageSize(), GetStudentNameListSuccess, GetStudentNameListFailure);
                }
                else {
                    EmptyStudentsNameGrid();
                    $find("<%= ralpStudentsList.ClientID %>").hide("<%= rgStudentsList.ClientID %>");
                }
                return false;
            }

            // To bind students record in grid
            function GetStudentNameListSuccess(studList) {
                var rgStudentsList = $find("<%= rgStudentsList.ClientID %>").get_masterTableView();
                if (studList.length > 0) {
                    if (studList[0].ErrMsg == "SUCCESS") {
                        rgStudentsList.set_virtualItemCount(studList[0].RowCount);
                        rgStudentsList.set_dataSource(studList)
                        rgStudentsList.dataBind();
                        rgStudentsList_OnGridCreated($find("<%= rgStudentsList.ClientID %>"), "");
                    }
                    else {
                        alert(studList[0].ErrMsg);
                    }
                }
                else {
                    EmptyStudentsNameGrid();
                }

                rgStudentsList_OnGridCreated($find("<%= rgStudentsList.ClientID %>"), "");
                $find("<%= rwStudentsList.ClientID %>").set_height(document.getElementById("<%= tblStudents.ClientID %>").clientHeight + 50);

                $find("<%= rtbLastName.ClientID %>").focus();
                $find("<%= ralpStudentsList.ClientID %>").hide("<%= rgStudentsList.ClientID %>")
            }

            function GetStudentNameListFailure(result) {
                alert(result.get_message());
            }

            function EmptyStudentsNameGrid() {
                $find("<%= rgStudentsList.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%= rgStudentsList.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgStudentsList.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwStudentsList.ClientID %>").set_height(300);
            }

            function rgStudentsList_OnGridCreated(sender, args) {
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

            function lnkFind_ClientClick(sender, args) {
                var lastName = $find("<%= rtbLastName.ClientID%>").get_value();
                var firstName = $find("<%= rtbFirstName.ClientID%>").get_value();
                var studentId = $find("<%= rtbStudID.ClientID%>").get_value();
                if (lastName == "" && firstName == "") {
                    if (studentId == "") {
                        alert("Please enter either Last Name and First Name or Student ID");
                        return false;
                    }
                }
                else if (lastName != "" && firstName == "") {
                    alert("Please enter either Last Name and First Name or Student ID");
                    return false;
                }
                else if (lastName == "" && firstName != "") {
                    alert("Please enter either Last Name and First Name or Student ID");
                    return false;
                }
                BindStudentsNameGrid();
                return false;
            }

            // After selecting the student in grid, show that student in combobox
            function rgStudentsList_OnRowSelected(sender, args) {
                ucSelectedStudentDetails(args.get_item().get_dataItem()["StuID"]);
                $find("<%= rwStudentsList.ClientID %>").close();
                return false;
            }

            //To close student radwindow
            function rwStudentsList_OnClientClose(sender, args) {
                $find("<%= rtbLastName.ClientID %>").set_value("");
                $find("<%= rtbFirstName.ClientID %>").set_value("");
                $find("<%= rtbStudID.ClientID %>").set_value("");
                $find("<%= rgStudentsList.ClientID %>").get_masterTableView().set_currentPageIndex(0, true);
                $find("<%= rwStudentsList.ClientID %>").close();
                $find("<%= ralpStudentsList.ClientID %>").hide("<%= rgStudentsList.ClientID %>");
            }
        </script>
    </telerik:RadScriptBlock>
</div>
<telerik:RadWindow runat="server" ID="rwStudentsList" Title="Select Student" VisibleStatusbar="false"
    Width="640px" Height="220px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
    KeepInScreenBounds="true" OnClientClose="rwStudentsList_OnClientClose">
    <ContentTemplate>
        <table id="tblStudents" runat="server">
            <tr>
                <td colspan="4" align="center" style="font-weight: bold; font-size: 14px; color: White; font-family: 'segoe ui' ,Verdana, Arial, Helvetica, sans-serif; background-color: #17375D;">
                    <asp:Label ID="lblSearchStudent" runat="server" Text="Search Student"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblLastName" runat="server" Text="Last Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbLastName" runat="server" Width="125px" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                    <asp:Label ID="lblLastNameMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
                <td>
                    <asp:Label ID="lblFirstName" runat="server" Text="First Name : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="125px" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                    <asp:Label ID="lblFirstNameMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblStuID" runat="server" Text="Student ID : "></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbStudID" runat="server" Width="125px" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                    <asp:Label ID="lblStuIDMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
            </tr>
            <tr>
                <td align="center" colspan="4">
                    <asp:LinkButton ID="lnkFind" runat="server" Width="50px" Text="Find" TabIndex="8" OnClientClick="return lnkFind_ClientClick(this);"
                     Style="width: 73px !important; height: 21px !important; text-align: center !important; line-height: 21px !important; background-repeat: no-repeat !important; background-image: url('../Picture/Button.png') !important; color: #000000 !important; text-decoration: none !important; cursor: pointer !important;"></asp:LinkButton>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadGrid ID="rgStudentsList" runat="server" AllowSorting="true" AllowPaging="true" AutoGenerateColumns="false"
                        Width="600px" Font-Size="8pt" PageSize="10">
                        <PagerStyle AlwaysVisible="true" />
                        <ClientSettings ClientEvents-OnCommand="rgStudentsList_OnCommand" Selecting-AllowRowSelect="true"
                            ClientEvents-OnRowSelected="rgStudentsList_OnRowSelected" ClientEvents-OnGridCreated="rgStudentsList_OnGridCreated">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="200px" />
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true" CommandItemDisplay="None" Width="100%">
                            <NoRecordsTemplate>
                                <center>
                                    No Student records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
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
                                <telerik:GridBoundColumn HeaderText="Middle Initial" DataField="MiddleInitial" SortExpression="MiddleInitial"
                                    UniqueName="MiddleInitial" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false">
                                    <HeaderStyle Width="70px" />
                                    <ItemStyle Width="70px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Suffix" DataField="Suffix" SortExpression="Suffix"
                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top"
                                    HeaderStyle-Wrap="false">
                                    <HeaderStyle Width="70px" />
                                    <ItemStyle Width="70px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="DOB" DataField="BirthDate" SortExpression="BirthDate"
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
<asp:HiddenField ID="hfGrpID" runat="server" />



