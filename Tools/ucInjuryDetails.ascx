<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucInjuryDetails.ascx.vb"
    Inherits="Tools_ucInjuryDetails" %>
<telerik:RadWindow ID="rwInjury" EnableShadow="true" Behaviors="Move,Close" OnClientShow="rwInjury_OnClientShow"
    Width="700px" Height="575px" Top="20" Title="Injury Details" Modal="true" Opacity="100" OnClientClose="rwInjury_OnClientClose"
    VisibleStatusbar="false" KeepInScreenBounds="true" runat="server">
    <ContentTemplate>
        <table id="tblInjuryRefAttach" runat="server" width="100%">
            <tr>
                <td align="left" style="width: 10%;">&nbsp;
                    <asp:Label ID="lblInjuryID" runat="server" Text="Injury ID: "></asp:Label>
                    <telerik:RadComboBox ID="rcbInjuryID" runat="server" DataValueField="INJ_INC_ID" EnableLoadOnDemand="true" DataTextField="INJ_INC_ID" OnClientItemsRequesting="rcbInjuryID_OnClientItemsRequesting"
                        Width="100px" EmptyMessage="" DropDownWidth="850px" MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbInjuryID_OnClientSelectedIndexChanged"
                        ChangeTextOnKeyBoardNavigation="true" OnClientItemDataBound="rcbInjuryID_OnClientItemDataBound">
                        <HeaderTemplate>
                            <table width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td align="left" style="width: 10%;">
                                        <asp:Label ID="lblInjID" runat="server" Text="Inj ID">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 14%;">
                                        <asp:Label ID="lblInjuryDate" runat="server" Text="Injury Date">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 20%;">
                                        <asp:Label ID="lblBodyArea" runat="server" Text="Body Area">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 20%;">
                                        <asp:Label ID="lblBodyPart" runat="server" Text="Body Part">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 15%;">
                                        <asp:Label ID="lblSide" runat="server" Text="Side">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 19%;">
                                        <asp:Label ID="lblInjury" runat="server" Text="Injuries">
                                        </asp:Label>
                                    </td>
                                    <td align="center" style="width: 19%;">
                                        <asp:Label ID="lblAthRelInjHdr" runat="server" Text="Athletic Related Injury">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 9%;">
                                        <asp:Label ID="lblStatus" runat="server" Text="Status">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 14%;">
                                        <asp:Label ID="lblClosedDate" runat="server" Text="Closed Date">
                                        </asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                        <table width="100%" style="table-layout:fixed;">
                                <tr>
                                    <td align="left" style="width: 10%; vertical-align:top">
                                        #= Text #
                                    </td>                                                                    
                                    <td align="left" style="width: 14%; vertical-align:top">
                                        #= Attributes.injury_date #
                                    </td>
                                    <td align="left" style="width: 20%; vertical-align:top">
                                        #= Attributes.body_area #
                                    </td>
                                    <td align="left" style="width: 20%; vertical-align:top">
                                        #= Attributes.body_part #
                                    </td>
                                    <td align="left" style="width: 15%; vertical-align:top">
                                        #= Attributes.side #
                                    </td>
                                    <td align="left" style="width: 19%; vertical-align:top">
                                        #= Attributes.injuries #
                                    </td>
                                    <td align="center" style="width: 19%; vertical-align:top">
                                    </td>
                                    <td align="left" style="width: 9%; vertical-align:top">
                                        #= Attributes.status #
                                    </td>
                                    <td align="left" style="width: 14%; vertical-align:top">
                                        #= Attributes.closed_date #
                                    </td>
                                 </tr>
                            </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetInjuryIncident">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsInjuryInfo" runat="server" MultiPageID="InjuryInfo" AutoPostBack="false"
                        SelectedIndex="0" Width="100%" OnClientTabSelected="rtsInjuryInfo_OnClientTabSelected">
                        <Tabs>
                            <telerik:RadTab Text="Injury Details" Value="InjuryDetails" runat="server" PageViewID="rpvInjuryDetails"
                                Selected="true">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Referrals" Value="Referrals" runat="server" PageViewID="rpvReferrals">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Notes" Value="Notes" runat="server" PageViewID="rpvNotes">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Attachments" Value="Attachments" runat="server" PageViewID="rpvAttachments">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="InjuryInfo" runat="server" SelectedIndex="0" Width="100%">
                        <telerik:RadPageView ID="rpvInjuryDetails" runat="server">
                            <table runat="server" width="100%" id="tblInjuryDetail" style="table-layout: fixed;">
                                <tr>
                                    <td align="left" style="padding-left: 2px; width: 50%">
                                        <asp:Label ID="lblInjuryDate" runat="server" Text="Injury Date:"></asp:Label>
                                    </td>
                                    <td align="left" style="padding-left: 2px; width: 50%">
                                        <telerik:RadTextBox ID="rtbInjuryDate" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td align="left" style="padding-left: 2px; width: 50%">
                                        <asp:Label ID="lblSport" runat="server" Text="Sport:"></asp:Label>
                                    </td>
                                    <td align="left" style="padding-left: 2px; width: 50%;">
                                        <telerik:RadTextBox ID="rtbSport" runat="server" Width="150px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblAthTrainer" runat="server" Text="Athletic Trainer:" EnableViewState="False"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbAthTrainer" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblSupervising" runat="server" Text="Supervising Provider:"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbSuperPhys" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblBodyArea" runat="server" Text="Body Area:"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbBodyArea" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblBodyPart" runat="server" Text="Body Part:"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbBodyPart" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblSide" runat="server" Text="Side:" EnableViewState="False"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbSide" runat="server" Width="150px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblStatus" runat="server" Text="Status:"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbStatus" runat="server" Width="150px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblPlayStatus" runat="server" Text="Play Status:"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbPlayStatus" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td id="tdClosedDate" align="left" style="padding-left: 2px; width: 50%">
                                        <asp:Label ID="lblClosedDate" runat="server" Text="Closed Date:"></asp:Label>
                                    </td>
                                    <td id="tdClosedDateText" align="left" style="padding-left: 2px; width: 50%">
                                        <telerik:RadTextBox ID="rtbClosedDate" runat="server" Width="150px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblEnteredBy" runat="server" Text=" Entered By:"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbEnteredBy" runat="server" Width="150px" ReadOnly="true"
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
                                        <telerik:RadTextBox ID="rtbIntATEval" runat="server" Width="150px" ReadOnly="true"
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
                                     <td>
                                     </td>
                                     <td>
                                     </td>
                                     <td >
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
                                            <asp:HiddenField ID="hfInjID" runat="server" />
                                            <asp:HiddenField ID="hfDOSFrom" runat="server" />
                                            <asp:HiddenField ID="hfDOSTo" runat="server" />
                                        </asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="4">
                                        <telerik:RadGrid ID="rgInjDet" runat="server" AllowSorting="true" Width="650px" GridLines="None">
                                            <ClientSettings Selecting-AllowRowSelect="true" ClientEvents-OnCommand="function(){}"
                                                ClientEvents-OnGridCreated="rgInj_OnGridCreated" ClientEvents-OnRowDataBound="rgInjDet_OnRowDataBound">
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
                                                        ItemStyle-Wrap="false" HeaderStyle-Width="150px" ItemStyle-Width="150px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Site" DataField="site" SortExpression="site"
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
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvReferrals" runat="server" Width="100%" Style="table-layout: fixed;">
                            <table id="tblReferral" runat="server" width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgReferral" runat="server" Width="100%" AutoGenerateColumns="false">
                                            <ClientSettings Selecting-AllowRowSelect="true" ClientEvents-OnCommand="function(){}"
                                                ClientEvents-OnGridCreated="rgInj_OnGridCreated" ClientEvents-OnRowDataBound="rgReferral_OnRowDataBound">
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <MasterTableView Width="100%" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                ClientDataKeyNames="iri_id">
                                                <NoRecordsTemplate>
                                                    <div style="text-align: center">
                                                        There are no records to display
                                                    </div>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="ref_date" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                        HeaderText="Referral Date" ItemStyle-HorizontalAlign="Center" ReadOnly="true"
                                                        DataFormatString="{0:MM-dd-yyyy}" ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top"
                                                        SortExpression="ref_date" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ref_time" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                        HeaderText="Referral Time" ItemStyle-HorizontalAlign="Center" ReadOnly="true"
                                                        ItemStyle-Width="100px" ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top"
                                                        SortExpression="ref_time_24h" HeaderStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="ReferredTo" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                        HeaderText="Referred To" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="false"
                                                        ItemStyle-VerticalAlign="Top" SortExpression="ReferredTo">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn HeaderStyle-HorizontalAlign="Center" UniqueName="ReferralView"
                                                        HeaderStyle-VerticalAlign="Top" HeaderStyle-Wrap="false" HeaderStyle-Font-Bold="true"
                                                        AllowFiltering="false" HeaderStyle-Width="40px" ItemStyle-HorizontalAlign="Center"
                                                        ItemStyle-VerticalAlign="Top" ItemStyle-Width="40px" ItemStyle-Wrap="false" />
                                                    <telerik:GridBoundColumn DataField="ref_reason" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                        HeaderText="Reason for" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="true"
                                                        ItemStyle-VerticalAlign="Top" SortExpression="ref_reason">
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvNotes" runat="server" Width="100%" Style="table-layout: fixed;">
                            <table id="tblInjNotes" runat="server" width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgInjNotes" runat="server" Width="100%" AutoGenerateColumns="false">
                                            <ClientSettings Selecting-AllowRowSelect="true" ClientEvents-OnCommand="function(){}"
                                                ClientEvents-OnGridCreated="rgInj_OnGridCreated">
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <MasterTableView Width="100%" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                ClientDataKeyNames="iri_id">
                                                <NoRecordsTemplate>
                                                    <div style="text-align: center">
                                                        There are no records to display
                                                    </div>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="description" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                        HeaderText="Type" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="false"
                                                        HeaderStyle-Width="150px" ItemStyle-VerticalAlign="Top" SortExpression="description">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="MedNotesDate" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                        HeaderText="Date" ItemStyle-HorizontalAlign="Center" ReadOnly="true" DataFormatString="{0:MM-dd-yyyy}"
                                                        ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top" SortExpression="MedNotesDate"
                                                        HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="MedNotes" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                        HeaderText="Notes" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="true"
                                                        ItemStyle-VerticalAlign="Top" SortExpression="MedNotes">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="TrainerName" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                        HeaderText="Trainer" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="true"
                                                        HeaderStyle-Width="150px" ItemStyle-VerticalAlign="Top" SortExpression="TrainerName">
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvAttachments" runat="server" Width="100%" Style="table-layout: fixed;">
                            <table id="tblAttachments" runat="server" width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgAttachments" runat="server" Width="100%" AutoGenerateColumns="False">
                                            <ClientSettings Selecting-AllowRowSelect="true" ClientEvents-OnCommand="function(){}"
                                                ClientEvents-OnGridCreated="rgInj_OnGridCreated" ClientEvents-OnRowDataBound="rgAttachments_OnRowDataBound">
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                ClientDataKeyNames="att_id,file_name">
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No Attachments available
                                                    </center>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="type_code" UniqueName="type_code" SortExpression="type_code"
                                                        HeaderText="Type" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" ItemStyle-HorizontalAlign="Left"
                                                        ReadOnly="true" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="description" UniqueName="description" SortExpression="description"
                                                        HeaderText="Attachments" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="Left" ReadOnly="true">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="creation_date" UniqueName="creation_date" SortExpression="creation_date"
                                                        HeaderText="Attached Date" ReadOnly="true" ItemStyle-HorizontalAlign="Center">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn UniqueName="ViewAttach" HeaderStyle-HorizontalAlign="Center"
                                                        HeaderStyle-VerticalAlign="Top" HeaderStyle-Wrap="false" HeaderStyle-Font-Bold="true"
                                                        AllowFiltering="false" HeaderStyle-Width="40px" ItemStyle-HorizontalAlign="Center"
                                                        ItemStyle-VerticalAlign="Top" ItemStyle-Width="40px" ItemStyle-Wrap="false" />
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <telerik:RadButton ID="rbInjSelect" runat="server" Text="Select" OnClientClicked="rbInjSelect_OnClientClicked" AutoPostBack="false">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<asp:Button ID="btnAttachment" runat="server" Style="display: none" />
<asp:HiddenField ID="hfFileName" runat="server" />
<asp:HiddenField ID="hfPatientPtyID" runat="server" />
<asp:HiddenField ID="hfEditable" runat="server" />
<asp:HiddenField ID="hfclmDetID" runat="server" />
<telerik:RadAjaxLoadingPanel ID="ralpInjuryDetail" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbInjuryDetails" runat="server">
    <script type="text/javascript">
        var MemberName = "";
        var btninjflag = "Y";
        function getInjuryDetails(InjIncId, member_name, DOSFrom, DOSTo, clmDetID) {
            btninjflag = 'Y';
            MemberName = member_name;
            document.getElementById("<%=hfInjID.ClientID %>").value = InjIncId;
            document.getElementById("<%=hfDOSFrom.ClientID %>").value = DOSFrom;
            document.getElementById("<%=hfDOSTo.ClientID %>").value = DOSTo;
            document.getElementById("<%=hfclmDetID.ClientID %>").value = clmDetID;
            $find("<%= rcbInjuryID.ClientID %>").set_value(InjIncId);
            $find("<%= rcbInjuryID.ClientID %>").set_text(InjIncId);
            $find("<%= rcbInjuryID.ClientID%>").requestItems();
            $find("<%= rwInjury.ClientID %>").show();
            $find("<%= rtsInjuryInfo.ClientID %>").findTabByValue("InjuryDetails").select();
            rtsInjuryInfo_OnClientTabSelected($find("<%= rtsInjuryInfo.ClientID %>"), '');
             if(document.getElementById("<%=hfEditable.ClientID %>").value == "FALSE")
            $find("<%= rbInjSelect.ClientID %>").set_enabled(false);
        }

        function viewInjuryDetails(member_name, DOSFrom, clmDetID) { 
            btninjflag = 'N';
            MemberName = member_name;
            DosInjFrom = DOSFrom;
            document.getElementById("<%=hfDOSFrom.ClientID %>").value = DOSFrom;
            document.getElementById("<%=hfclmDetID.ClientID %>").value = clmDetID;
            $find("<%= rcbInjuryID.ClientID %>").set_value("");
            $find("<%= rcbInjuryID.ClientID %>").set_text("");
            $find("<%= rwInjury.ClientID %>").show();
            $find("<%= rtsInjuryInfo.ClientID %>").findTabByValue("InjuryDetails").select();
            rtsInjuryInfo_OnClientTabSelected($find("<%= rtsInjuryInfo.ClientID %>"), '');
            $find("<%= rwInjury.ClientID %>").set_title("Injury Details");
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
            $find("<%= rtbNotes.ClientID %>").set_value("");
            document.getElementById("<%=hfInjID.ClientID %>").value = "";
            if(document.getElementById("<%=hfEditable.ClientID %>").value == "FALSE")
            $find("<%= rbInjSelect.ClientID %>").set_enabled(false);
            
        }

        function rwInjury_OnClientShow(sender, args) {
            rgInj_OnGridCreated($find("<%= rgInjDet.ClientID %>"), '');
            rgInj_OnGridCreated($find("<%= rgReferral.ClientID %>"), '');
            rgInj_OnGridCreated($find("<%= rgAttachments.ClientID %>"), '');
            rgInj_OnGridCreated($find("<%= rgInjNotes.ClientID %>"), '');
        }

        //-----Radwindow containing Injury Details, Referral and Attachment tabs----Begin //
        function rtsInjuryInfo_OnClientTabSelected(sender, args) {
            if (sender.get_selectedTab().get_value() == "InjuryDetails") {
                if (btninjflag == "N" && $find("<%= rcbInjuryID.ClientID %>").get_text() == "") {
                    BindInjDetEmptyGrid();
                    rgInj_OnGridCreated($find("<%= rgInjDet.ClientID %>"), '');
                }
                else {
                    BindInjDetEmptyGrid();
                    BindInjDetGrid();
                }
            }
            else if (sender.get_selectedTab().get_value() == "Referrals") {
                if (btninjflag == "N" && $find("<%= rcbInjuryID.ClientID %>").get_text() == "")
                    BindReferralEmptyGrid();
                else
                    BindReferral();

            }
            else if (sender.get_selectedTab().get_value() == "Notes") {
                if (btninjflag == "N" && $find("<%= rcbInjuryID.ClientID %>").get_text() == "")
                    BindNotesEmptyGrid();
                else
                    BindInjNotes();
            }
            else if (sender.get_selectedTab().get_value() == "Attachments") {
                if (btninjflag == "N" && $find("<%= rcbInjuryID.ClientID %>").get_text() == "")
                    BindAttachmentsEmptyGrid();
                else BindAttachments();
            }
        }

        // Injury Details tab - Begin //
        function BindInjDetEmptyGrid() {
            var rgInjDet = $find("<%= rgInjDet.ClientID %>").get_masterTableView();
            rgInjDet.set_virtualItemCount(0);
            rgInjDet.set_dataSource(new Array());
            rgInjDet.dataBind();
            rgInjDet.get_element().style.height = "17" + "px";
        }

        function BindInjDetGrid() {
            $find("<%= ralpInjuryDetail.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
            var inj_inc_id = document.getElementById("<%=hfInjID.ClientID %>").value;
            wsClaims.GetInjDet(inj_inc_id, GetInjDetSuccess, GetInjDetFailure);
            wsClaims.GetIncidentInfo(inj_inc_id, GetIncidentInfoSuccess, GetIncidentInfoFailure);
        }

        function GetInjDetSuccess(Result) {
            var rgInjDet = $find("<%= rgInjDet.ClientID %>").get_masterTableView();

            if (Result.length > 0) {
                if (Result[0].ErrMsg == "SUCCESS") {
                    rgInjDet.set_dataSource(Result)
                    rgInjDet.dataBind();
                    rgInj_OnGridCreated($find("<%= rgInjDet.ClientID %>"), '');
                }
                else {
                    alert(Result[0].ErrMsg);
                }
            }
            else {
                BindInjDetEmptyGrid();
            }
            $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
        }

        function GetInjDetFailure(result) {
            alert(result.get_message());
            $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
        }

        // Common Grid Created for Injury Details, Referrals, Attachments girds
        function rgInj_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var rwInjury = $find("<%= rwInjury.ClientID%>");
            var gridMaxHt = 150;
            var SelectedTable;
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
            if (sender == $find("<%= rgInjDet.ClientID %>")) {
                SelectedTable = document.getElementById("<%= tblInjuryDetail.ClientID %>");
            } else if (sender == $find("<%= rgReferral.ClientID %>")) {
                SelectedTable = document.getElementById("<%= tblReferral.ClientID %>");
            }
            else if (sender == $find("<%= rgInjNotes.ClientID %>")) {
                SelectedTable = document.getElementById("<%= tblInjNotes.ClientID %>");
            }
            else if (sender == $find("<%= rgAttachments.ClientID %>")) {
                SelectedTable = document.getElementById("<%= tblAttachments.ClientID %>");
            }
            if (rwInjury != null) {
                rwInjury.set_height(SelectedTable.clientHeight + 140 + "px");
            }
        }

        function GetIncidentInfoSuccess(result) {
            if (result.split("|")[0] == "SUCCESS") {
                $find("<%= rwInjury.ClientID %>").set_title("Injury ID: " + document.getElementById("<%=hfInjID.ClientID %>").value + "/" + " " + "Student: " + MemberName + "/" + " " + "Injury Date: " + result.split("|")[1]);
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

            }
            else {
                alert(result.split("|")[1]);
            }
            $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
        }

        function GetIncidentInfoFailure(result) {
            alert(result.get_message());
            $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
        }

        function rgInjDet_OnRowDataBound(sender, args) {
            args.get_item().get_cell("injury").title = args.get_dataItem()["injury"];
            args.get_item().get_cell("severity").title = args.get_dataItem()["sev_long_desc"];
        }
        // Injury Details tab - End //

        // Referral tab - Begin //
        function BindReferral() {
            $find("<%= ralpInjuryDetail.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
            wsClaims.GetReferral(document.getElementById("<%=hfInjID.ClientID %>").value, GetReferralSuccess, GetReferralFailure);
        }

        function BindReferralEmptyGrid() {
            var rgReferral = $find("<%= rgReferral.ClientID%>").get_masterTableView();
            rgReferral.set_virtualItemCount(0);
            rgReferral.set_dataSource(new Array());
            rgReferral.dataBind();
            rgInj_OnGridCreated($find("<%= rgReferral.ClientID %>"), '');
        }

        function GetReferralSuccess(Result) {
            var rgReferral = $find("<%= rgReferral.ClientID %>").get_masterTableView();
            if (Result.length > 0) {
                if (Result[0].ErrMsg == "SUCCESS") {
                    rgReferral.set_dataSource(Result)
                    rgReferral.dataBind();
                    rgInj_OnGridCreated($find("<%= rgReferral.ClientID %>"), '');
                }
                else {
                    alert(Result[0].ErrMsg);
                }
            }
            else {
                BindReferralEmptyGrid();
            }
            $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
        }

        function GetReferralFailure(result) {
            $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
            alert(result.get_message());
        }

        function rgReferral_OnRowDataBound(sender, args) {
            var imgRefView = document.createElement("input");
            imgRefView.src = "../Picture/ViewIcon.png";
            imgRefView.type = "image";
            imgRefView.style.height = '18px';
            imgRefView.style.width = '18px';
            imgRefView.title = "View";
            imgRefView.setAttribute("onclick", "return imgRefView_OnClientClick(this); return false;");
            if (args.get_item().get_cell("ReferralView").children.length >= 1) {
                args.get_item().get_cell("ReferralView").removeChild(args.get_item().get_cell("ReferralView").childNodes[1]);
            }
            args.get_item().get_cell("ReferralView").appendChild(imgRefView);
        }

        function imgRefView_OnClientClick(sender) {
            $find("<%= ralpInjuryDetail.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
            var ItemIndex = sender.parentElement.parentElement.rowIndex - 1;
            var rgReferral = $find("<%= rgReferral.ClientID%>");
            rgReferral.get_masterTableView().clearSelectedItems();
            rgReferral.get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
            var paramlist = "+P_IRI_ID=" + rgReferral.get_masterTableView().get_dataItems()[ItemIndex].getDataKeyValue("iri_id") + "+P_ADD_PATH=Y";
            var trdxReportName = "ADSInjuryReferral";
            wsClaims.RunInjuryReferralReport(paramlist,trdxReportName, RunInjuryReferralReportSuccess, RunInjuryReferralReportFailure);
            return false;
        }

        function RunInjuryReferralReportSuccess(retval) {
            if (retval.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfFileName.ClientID %>").value = retval.split("|")[1];
                $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                document.getElementById("<%= btnAttachment.ClientID %>").click();
            }
            else {
                $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                alert(retval.split("|")[1]);
            }
        }

        function RunInjuryReferralReportFailure(retval) {
            $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
            alert(retval.get_message());
        }

        // Referral tab - End //

        // Notes tab - Begin //
        function BindInjNotes() {
            $find("<%= ralpInjuryDetail.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
            wsClaims.GetInjuryNote(document.getElementById("<%=hfInjID.ClientID %>").value, GetInjuryNoteSuccess, GetInjuryNoteFailure);
        }

        function BindNotesEmptyGrid() {
            var rgInjNotes = $find("<%= rgInjNotes.ClientID%>").get_masterTableView();
            rgInjNotes.set_virtualItemCount(0);
            rgInjNotes.set_dataSource(new Array());
            rgInjNotes.dataBind();
            rgInj_OnGridCreated($find("<%= rgInjNotes.ClientID %>"), '');
        }

        function GetInjuryNoteSuccess(Result) {
            var rgInjNotes = $find("<%= rgInjNotes.ClientID %>").get_masterTableView();
            if (Result.length > 0) {
                if (Result[0].ErrMsg == "SUCCESS") {
                    rgInjNotes.set_dataSource(Result)
                    rgInjNotes.dataBind();
                    rgInj_OnGridCreated($find("<%= rgInjNotes.ClientID %>"), '');
                }
                else {
                    alert(Result[0].ErrMsg);
                }
            }
            else {
                BindNotesEmptyGrid();
            }
            $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
        }

        function GetInjuryNoteFailure(result) {
            $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
            alert(result.get_message());
        }


        // Attachment tab- Begin //

        function rgAttachments_OnRowDataBound(sender, args) {
            var imgAttchView = document.createElement("input");
            imgAttchView.src = "../Picture/ViewIcon.png";
            imgAttchView.type = "image";
            imgAttchView.style.height = '18px';
            imgAttchView.style.width = '18px';
            imgAttchView.title = "View";
            imgAttchView.setAttribute("onclick", "return imgAttchView_OnClientClick(this); return false;");
            if (args.get_item().get_cell("ViewAttach").children.length >= 1) {
                args.get_item().get_cell("ViewAttach").removeChild(args.get_item().get_cell("ViewAttach").childNodes[1]);
            }
            args.get_item().get_cell("ViewAttach").appendChild(imgAttchView);
        }

        function BindAttachments() {
            $find("<%= ralpInjuryDetail.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
            wsClaims.GetAttachments(document.getElementById("<%=hfInjID.ClientID %>").value, GetAttachmentsSuccess, GetAttachmentsFailure);
        }

        function BindAttachmentsEmptyGrid() {
            var rgAttachments = $find("<%= rgAttachments.ClientID%>").get_masterTableView();
            rgAttachments.set_virtualItemCount(0);
            rgAttachments.set_dataSource(new Array());
            rgAttachments.dataBind();
            rgInj_OnGridCreated($find("<%= rgAttachments.ClientID %>"), '');
        }

        function GetAttachmentsSuccess(Result) {
            var rgAttachments = $find("<%= rgAttachments.ClientID %>").get_masterTableView();
            if (Result.length > 0) {
                if (Result[0].ErrMsg == "SUCCESS") {
                    rgAttachments.set_dataSource(Result)
                    rgAttachments.dataBind();
                    rgInj_OnGridCreated($find("<%= rgAttachments.ClientID %>"), '');
                }
                else {
                    alert(Result[0].ErrMsg);
                }
            }
            else {
                BindAttachmentsEmptyGrid();
            }
            $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
        }

        function GetAttachmentsFailure(result) {
            $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
            alert(result.get_message());
        }
        // Showing Attachment file //
        function imgAttchView_OnClientClick(sender) {
            $find("<%= ralpInjuryDetail.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
            var rgAttachments = $find("<%= rgAttachments.ClientID %>");
            var ItemIndex = sender.parentElement.parentElement.rowIndex - 1;
            rgAttachments.get_masterTableView().clearSelectedItems();
            rgAttachments.get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
            wsClaims.GetAttachmentImage(rgAttachments.get_masterTableView().get_dataItems()[ItemIndex].getDataKeyValue("att_id"), RunInjAttachmentSuccess, RunInjAttachmentFailure);
            return false;
        }

        function RunInjAttachmentSuccess(retval) {
            if (retval.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfFileName.ClientID %>").value = retval.split("|")[1];
                document.getElementById("<%= btnAttachment.ClientID %>").click();
            }
            else {
                alert(retval.split("|")[0]);
            }
            $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
            return false;
        }

        function RunInjAttachmentFailure(retval) {
            $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
            alert(retval.get_message());
        }

        function rwInjury_OnClientClose(sender, args) {
            if (typeof ucInujuryDetailsClose == 'function')
                ucInujuryDetailsClose();
        }
        // rcbInjuryID functions //
        function rcbInjuryID_OnClientItemsRequesting(sender, args) {
            args.get_context()["pty_id"] = document.getElementById("<%=hfPatientPtyID.ClientID %>").value;
            args.get_context()["DOSFrom"] = new Date(document.getElementById("<%=hfDOSFrom.ClientID %>").value).format("dd-MMM-yyyy");
            args.get_context()["DOSTo"] = new Date(document.getElementById("<%=hfDOSTo.ClientID %>").value).format("dd-MMM-yyyy");
        }

        function rcbInjuryID_OnClientSelectedIndexChanged(sender, args) {
            document.getElementById("<%=hfInjID.ClientID %>").value = sender.get_value();

            if (sender.get_value() != "") {
                if (sender.get_highlightedItem().get_attributes().getAttribute("closed_date") != "") {
                    var closed_date = new Date(sender.get_highlightedItem().get_attributes().getAttribute("closed_date")).format("MM-dd-yyyy");
                    var DOSFrom = new Date(document.getElementById("<%= hfDOSFrom.ClientID %>").value);
                    var DOSTo = new Date(document.getElementById("<%= hfDOSTo.ClientID %>").value);
                    if (new Date(DOSFrom) >= new Date(closed_date) ||  new Date(DOSTo) >= new Date(closed_date)) {
                        alert("Warning! DOS is later than the closed date : " + new Date(sender.get_highlightedItem().get_attributes().getAttribute("closed_date")).format("MM-dd-yyyy"));
                    }
                }

                rtsInjuryInfo_OnClientTabSelected($find("<%= rtsInjuryInfo.ClientID %>"), '');
            }
            else {
                viewInjuryDetails();
            }
           
        }
        function rcbInjuryID_OnClientItemDataBound(sender, args) {
            var ItemCount = sender.get_items().get_count();
            var AthRelInjFlag = "";
            if (ItemCount > 0) {
                AthRelInjFlag = args.get_dataItem().Attributes.athletic_related_inj_flag;
                if (AthRelInjFlag == "Y") AthRelInjFlag = true;
                else AthRelInjFlag = false;
                var checkbox = document.createElement('input');
                checkbox.type = 'checkbox';
                checkbox.disabled = true;
                checkbox.checked = AthRelInjFlag;
                args.get_item().get_element().children[0].getElementsByTagName('td')[6].appendChild(checkbox);
            }
        }
        function rbInjSelect_OnClientClicked(sender, args) {
            var InjuryID = document.getElementById("<%=hfInjID.ClientID %>").value;
            var clmDetID = document.getElementById("<%=hfclmDetID.ClientID %>").value;
            if (InjuryID == "") {
                alert("No Injury found to be selected ");
            }
            else {
                $find("<%= ralpInjuryDetail.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
                if (InjuryID != "" && clmDetID != "") {
                    wsClaims.UpdClmDetinjID(InjuryID, clmDetID, UpdClmDetinjIDSuccess, UpdClmDetinjIDFailure);
                }
            }
        }
        function UpdClmDetinjIDSuccess(result) {
            $find("<%= ralpInjuryDetail.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
            if (result == "SUCCESS") {
                $find("<%= rwInjury.ClientID %>").close();
                GetInjuryID();
            }
            else {
                alert(result);
                return false;
            }
        }
       function UpdClmDetinjIDFailure(result) {
                alert(result.get_message());
            }
    </script>
</telerik:RadScriptBlock>
