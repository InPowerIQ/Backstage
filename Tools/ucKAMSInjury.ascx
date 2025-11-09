<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucKAMSInjury.ascx.vb" Inherits="Tools_ucKAMSInjury" %>
<asp:HiddenField ID="hfSelectedGrpID" runat="server" />
<asp:HiddenField ID="hfBillStuId" runat="server" />
<asp:HiddenField ID="hfStudentName" runat="server" />
<asp:HiddenField ID="hfStuInsInfoID" runat="server" />
<telerik:RadAjaxLoadingPanel ID="ralpKAMSInjDet" runat="server">
</telerik:RadAjaxLoadingPanel>
<div id="divInsInfo" runat="server">
    <telerik:RadScriptBlock ID="rsbSupBillFiles" runat="server">
        <script type="text/javascript" language="javascript">
            var studentName = "";
            function ucKAMSInjDetailsLoad(hfStudentName) {
                studentName = hfStudentName;
                $find("<%= ralpKAMSInjDet.ClientID%>").show("<%= tblInjDetails.ClientID%>");
                clearInjuryControls();
                $find("<%= rcbInjury.ClientID %>").set_text("");
                $find("<%= rcbInjury.ClientID %>").set_value("");
                $find("<%= rcbInjury.ClientID %>").clearSelection();
                $find("<%= rcbInjury.ClientID %>").clearItems(); 
                $find("<%= rcbInjury.ClientID %>").requestItems();
                BindInjuryDetEmptyGrid();
                rgInj_OnGridCreated($find("<%= rgInjDet.ClientID %>"), '');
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

            function rgInj_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var gridMaxHt = 150;
                if (sender == $find("<%= rgInjDet.ClientID %>")) {
                    gridMaxHt = 100;
                }
                else {
                    gridMaxHt = 250;
                }
                if (sender.get_masterTableView() != null) {
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                }
                if (scrollArea != null && dataHeight != null) {
                    if (gridMaxHt > dataHeight) {
                        scrollArea.style.height = dataHeight + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = gridMaxHt + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function BindInjuryDetEmptyGrid() {
                var rgInjDet = $find("<%= rgInjDet.ClientID %>").get_masterTableView();
                rgInjDet.set_virtualItemCount(0);
                rgInjDet.set_dataSource(new Array());
                rgInjDet.dataBind();
                rgInjDet.get_element().style.height = "17" + "px";
            }

            function rcbInjury_OnClientItemsRequesting(sender, args) {
                args.get_context()["stuid"] = document.getElementById("<%=hfBillStuId.ClientID%>").value;
            }

            function rcbInjury_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                            return false;
                        }
                    }
                    else if (sender.get_items().getItem(0).get_text() == "Error") {
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                            sender.get_items().clear();
                            return false;
                        }
                    }
                    else if (sender.get_items().get_count() == 1) {
                        sender.get_items().getItem(0).select();
                        sender.hideDropDown();
                    }
                }
                else if (sender.get_items().get_count() == 0) {
                    alert("No Injury details available for " + studentName);
                }
                $find("<%= ralpKAMSInjDet.ClientID%>").hide("<%= tblInjDetails.ClientID%>");
            }

            function rcbInjury_OnClientSelectedIndexChanged(sender) {
                    $find("<%= ralpKAMSInjDet.ClientID%>").show("<%= tblInjDetails.ClientID%>");
                    wsPMSystem.GetIncidentInfo($find("<%=rcbInjury.ClientID%>").get_value(), GetInjIncidentInfoSuccess, GetInjuryDetFailure);
                    return false;
            }

            function GetInjIncidentInfoSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%= rtbInjuryDate.ClientID %>").set_value(result.split("|")[1]);
                    $find("<%= rtbSport.ClientID %>").set_value(result.split("|")[2]);
                    $find("<%= rtbAthTrainer.ClientID %>").set_value(result.split("|")[3]);
                    $find("<%= rtbSuperPhys.ClientID %>").set_value(result.split("|")[4]);
                    $find("<%= rtbBodyArea.ClientID %>").set_value(result.split("|")[5]);
                    $find("<%= rtbBodyPart.ClientID %>").set_value(result.split("|")[6]);
                    $find("<%= rtbSide.ClientID %>").set_value(result.split("|")[7]);
                    $find("<%= rtbStatus.ClientID %>").set_value(result.split("|")[8]);
                    $find("<%= rtbPlayStatus.ClientID %>").set_value(result.split("|")[9]);

                    if (result.split("|")[8] == "CLOSED") {
                        document.getElementById("<%= lblClosedDate.ClientID %>").style.color = "#000000";
                        document.getElementById("<%= rtbClosedDate.ClientID %>").disabled = false;
                        $find("<%= rtbClosedDate.ClientID %>").set_value(result.split("|")[10]);
                    }
                    else {
                        document.getElementById("<%= rtbClosedDate.ClientID %>").disabled = true;
                        document.getElementById("<%= lblClosedDate.ClientID %>").style.color = "#D3D3D3";
                        $find("<%= rtbClosedDate.ClientID %>").set_value("");
                    }

                    $find("<%= rtbEnteredBy.ClientID %>").set_value(result.split("|")[11]);
                    if (result.split("|")[12] == "Y")
                        document.getElementById("<%= cbMaintenance.ClientID %>").checked = true;
                    else
                        document.getElementById("<%= cbMaintenance.ClientID %>").checked = false;


                    $find("<%= rtbIntATEval.ClientID %>").set_value(result.split("|")[13]);

                    if (result.split("|")[14] == "Y")
                        document.getElementById("<%= cbAthletRelatInjFlag.ClientID %>").checked = true;
                    else
                        document.getElementById("<%= cbAthletRelatInjFlag.ClientID %>").checked = false;

                    $find("<%= rtbNotes.ClientID %>").set_value(result.split("|")[15]);

                    if (result.split("|")[16] == "Y") {
                        document.getElementById("<%= cbHighRiskView.ClientID %>").checked = true;
                    }
                    else {
                        document.getElementById("<%= cbHighRiskView.ClientID %>").checked = false;
                    }
                    $find("<%= rtbIncidentType.ClientID %>").set_value(result.split("|")[17]);
                }
                else {
                    alert(result.split("|")[1]);
                }
                wsPMSystem.GetInjDet($find("<%=rcbInjury.ClientID%>").get_value(), GetInjuryDetSuccess, GetInjuryDetFailure);
            }


            function GetInjuryDetSuccess(Result) {
                var rgInjDet = $find("<%= rgInjDet.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgInjDet.set_virtualItemCount(Result.length);
                            rgInjDet.set_dataSource(Result);
                            rgInjDet.dataBind();
                            rgInj_OnGridCreated($find("<%= rgInjDet.ClientID %>"), '');
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindInjuryDetEmptyGrid();
                    }
                    $find("<%= ralpKAMSInjDet.ClientID%>").hide("<%= tblInjDetails.ClientID%>");
            }

            function GetInjuryDetFailure(result) {
                $find("<%= ralpKAMSInjDet.ClientID%>").hide("<%= tblInjDetails.ClientID%>");
                alert(result.get_message());
            }

            function clearInjuryControls() {
                $find("<%= rtbIncidentType.ClientID %>").set_value("");
                $find("<%= rtbInjuryDate.ClientID %>").set_value("");
                $find("<%= rtbSport.ClientID %>").set_value("");
                $find("<%= rtbAthTrainer.ClientID %>").set_value("");
                $find("<%= rtbSuperPhys.ClientID %>").set_value("");
                $find("<%= rtbBodyArea.ClientID %>").set_value("");
                $find("<%= rtbBodyPart.ClientID %>").set_value("");
                $find("<%= rtbSide.ClientID %>").set_value("");
                $find("<%= rtbStatus.ClientID %>").set_value("");
                $find("<%= rtbPlayStatus.ClientID %>").set_value("");
                $find("<%= rtbClosedDate.ClientID %>").set_value("");
                $find("<%= rtbEnteredBy.ClientID %>").set_value("");
                document.getElementById("<%= cbMaintenance.ClientID %>").checked = false;
                $find("<%= rtbIntATEval.ClientID %>").set_value("");
                document.getElementById("<%= cbAthletRelatInjFlag.ClientID %>").checked = false;
                document.getElementById("<%= cbHighRiskView.ClientID %>").checked = false;
                $find("<%= rtbNotes.ClientID %>").set_value("");
            }
        </script>
    </telerik:RadScriptBlock>
    <table id="tblInjDetails" runat="server">
        <tr>
            <td>
                <asp:Label ID="lblInjury" runat="server" Text="Injury ID:"></asp:Label>
            </td>
            <td>
                <telerik:RadComboBox ID="rcbInjury" runat="server"
                    ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true" AutoPostBack="false"
                    TabIndex="4" DataTextField="injury_desc" Width="250px" EmptyMessage="Select" OnClientItemsRequesting="rcbInjury_OnClientItemsRequesting"
                    DataValueField="inj_inc_id" HighlightTemplatedItems="true" OnClientItemsRequested="rcbInjury_OnClientItemsRequested"
                    OnClientSelectedIndexChanged="rcbInjury_OnClientSelectedIndexChanged">
                    <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetInjury">
                    </WebServiceSettings>
                </telerik:RadComboBox>
            </td>
            <td>
                <asp:Label ID="lblIncidentType" runat="server" Text="Type:"></asp:Label>
            </td>
            <td>
                <telerik:RadTextBox ID="rtbIncidentType" runat="server" Width="150px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                    ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
        </tr>
        <tr>
            <td colspan="4">
                <hr />
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblInjuryDate" runat="server" Text="Injury Date:"></asp:Label>
            </td>
            <td>
                <telerik:RadTextBox ID="rtbInjuryDate" runat="server" Width="250px" ReadOnly="true"
                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
            <td>
                <asp:Label ID="lblSport" runat="server" Text="Sport:"></asp:Label>
            </td>
            <td>
                <telerik:RadTextBox ID="rtbSport" runat="server" Width="250px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                    ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblAthTrainer" runat="server" Text="Athletic Trainer:" EnableViewState="False"></asp:Label>
            </td>
            <td>
                <telerik:RadTextBox ID="rtbAthTrainer" runat="server" Width="250px" ReadOnly="true"
                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
            <td>
                <asp:Label ID="lblSupervising" runat="server" Text="Supervising Provider:"></asp:Label>
            </td>
            <td>
                <telerik:RadTextBox ID="rtbSuperPhys" runat="server" Width="250px" ReadOnly="true"
                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblBodyArea" runat="server" Text="Body Area:"></asp:Label>
            </td>
            <td>
                <telerik:RadTextBox ID="rtbBodyArea" runat="server" Width="250px" ReadOnly="true"
                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
            <td>
                <asp:Label ID="lblBodyPart" runat="server" Text="Body Part:"></asp:Label>
            </td>
            <td>
                <telerik:RadTextBox ID="rtbBodyPart" runat="server" Width="250px" ReadOnly="true"
                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblSide" runat="server" Text="Side:" EnableViewState="False"></asp:Label>
            </td>
            <td>
                <telerik:RadTextBox ID="rtbSide" runat="server" Width="250px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                    ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
            <td>
                <asp:Label ID="lblStatus" runat="server" Text="Status:"></asp:Label>
            </td>
            <td>
                <telerik:RadTextBox ID="rtbStatus" runat="server" Width="250px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                    ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblPlayStatus" runat="server" Text="Play Status:"></asp:Label>
            </td>
            <td>
                <telerik:RadTextBox ID="rtbPlayStatus" runat="server" Width="250px" ReadOnly="true"
                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
            <td>
                <asp:Label ID="lblClosedDate" runat="server" Text="Closed Date:"></asp:Label>
            </td>
            <td>
                <telerik:RadTextBox ID="rtbClosedDate" runat="server" Width="250px" ReadOnly="true"
                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblEnteredBy" runat="server" Text=" Entered By:"></asp:Label>
            </td>
            <td>
                <telerik:RadTextBox ID="rtbEnteredBy" runat="server" Width="250px" ReadOnly="true"
                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
            <td>
                <asp:Label ID="lblMaintenance" runat="server" Text="Maintenance Only?"></asp:Label>
            </td>
            <td>
                <asp:CheckBox ID="cbMaintenance" runat="server" Style="text-align: left; height: 14px;"
                    Enabled="false" />
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblInitATEval" runat="server" Text="Initial AT Evaluation:"></asp:Label>
            </td>
            <td>
                <telerik:RadTextBox ID="rtbIntATEval" runat="server" Width="250px" ReadOnly="true"
                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                </telerik:RadTextBox>
            </td>
            <td>
                <asp:Label ID="lblAthleticRelatedInjuryFlag" runat="server" Text="Athletic Related Injury?"></asp:Label>
            </td>
            <td>
                <asp:CheckBox ID="cbAthletRelatInjFlag" runat="server" Style="text-align: left; height: 14px;"
                    Enabled="false" />
            </td>
        </tr>
        <tr>
            <td colspan="2"></td>
            <td>
                <asp:Label ID="lblHighRisk" runat="server" Text="High Risk?"></asp:Label>
            </td>
            <td>
                <asp:CheckBox ID="cbHighRiskView" runat="server" Style="text-align: left; height: 14px;"
                    Enabled="false" />
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblNotes" runat="server" Text=" Initial Trainer Note:"></asp:Label>
            </td>
        </tr>
        <tr>
            <td align="center" colspan="5">
                <telerik:RadTextBox ID="rtbNotes" runat="server" Width="99%" Height="60px" TextMode="MultiLine"
                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                    EnableViewState="true" MaxLength="4000">
                </telerik:RadTextBox>
            </td>
        </tr>
        <tr>
            <td colspan="4">
                <asp:Label ID="lblInjDet" runat="server" Text="Injury Details">
                </asp:Label>
            </td>
        </tr>
        <tr>
            <td colspan="4">
                <telerik:RadGrid ID="rgInjDet" runat="server" AllowSorting="true" Width="1070px" GridLines="None">
                    <ClientSettings Selecting-AllowRowSelect="true" ClientEvents-OnCommand="function(){}"
                        ClientEvents-OnGridCreated="rgInj_OnGridCreated">
                        <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" />
                    </ClientSettings>
                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                        AllowMultiColumnSorting="true">
                        <NoRecordsTemplate>
                            <center>
                                No records to display.</center>
                        </NoRecordsTemplate>
                        <Columns>
                            <telerik:GridBoundColumn HeaderText="Injury" DataField="injury" SortExpression="injury"
                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                ItemStyle-Wrap="false" HeaderStyle-Width="200px" ItemStyle-Width="200px">
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn HeaderText="Site" DataField="site" SortExpression="site"
                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                ItemStyle-Wrap="false" HeaderStyle-Width="120px" ItemStyle-Width="120px">
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn HeaderText="Dx Code" DataField="dx_code" SortExpression="dx_code"
                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                ItemStyle-Wrap="false" HeaderStyle-Width="120px" ItemStyle-Width="120px">
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn HeaderText="Severity" DataField="severity" SortExpression="severity"
                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                ItemStyle-Wrap="false" HeaderStyle-Width="90px" ItemStyle-Width="90px">
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn HeaderText="ICD-10 Initial" DataField="enc_initial_def"
                                SortExpression="ICD-10 Initial" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="70px"
                                ItemStyle-Width="70px">
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn HeaderText="ICD10 Subsequent" DataField="enc_subsequent_def"
                                SortExpression="ICD10 Subsequent" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                ItemStyle-Width="90px">
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn HeaderText="Description" DataField="sev_long_desc" SortExpression="sev_long_desc"
                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                ItemStyle-Wrap="false" HeaderStyle-Width="220px" ItemStyle-Width="220px">
                            </telerik:GridBoundColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
            </td>
        </tr>
    </table>
</div>
