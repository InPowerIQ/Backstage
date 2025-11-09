<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucOnboardAthTraInfo.ascx.vb"
    Inherits="Tools_ucOnboardAthTraInfo" %>
    <%@ Register Src="~/Tools/ucOnboardCredNotes.ascx" TagName="ucOnboardCredNotes"
    TagPrefix="UC" %>
<table>
    <tr>
        <td>
            <telerik:RadWindow ID="rwAthTraInfo" runat="server" Modal="true" CenterIfModal="true"
                VisibleStatusbar="false" DestroyOnClose="true" Width="1250px" EnableShadow="true"
                Height="400px" Opacity="100" Behaviors="Close" KeepInScreenBounds="true"
                Title="Onboard Information" OnClientBeforeClose ="rwAthTraInfo_OnClientBeforeClose" OnClientShow ="rwAthTraInfo_OnClientShow">
                <ContentTemplate>
                    <table id="tblAthTraInfo" runat="server">
                        <tr>
                        <td>
                            <table width="100%">
                                <tr>
                                    <td>                                        
                                        <fieldset class="fieldsetborder">
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 50px" valign="top">
                                                            <asp:Label ID="lblAthSchoolContext" Text="School:" runat="server"></asp:Label>
                                                        </td>
                                                    <td style="width: 530px">
                                                            <telerik:RadTextBox ID="rtbAthSchoolContext" runat="server" ReadOnly="true" Width="510px">
                                                            </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 50px" valign="top">
                                                        <asp:Label ID="lblAthFacilityContext" Text="Facility:" runat="server"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbAthFacilityContext" runat="server" ReadOnly="true" Width="520px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>                                                
                                            </table>
                                        </fieldset>                                        
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                        <tr id="trTrainerControls" runat="server">
                            <td>
                                <table>
                                   <tr id="trrcbTrainer" runat ="server" >
                                        <td valign="top">
                                            <asp:Label ID="lblTrainerName" runat ="server" Text ="Trainer Name: "></asp:Label>
                                        </td>
                                        <td valign="top" colspan="5">
                                            <telerik:RadComboBox ID="rcbTrainer" runat="server" EnableLoadOnDemand="true"
                                                   DataValueField="ath_trainer_id" MarkFirstMatch="true" DataTextField="ath_train_name" Width="300px" DropDownWidth="520px"
                                                   TabIndex="1" HighlightTemplatedItems="true" EmptyMessage="Select" OnClientDropDownClosed="rcbTrainer_OnClientDropDownClosed"
                                                   OnClientSelectedIndexChanged="rcbTrainer_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                   OnClientItemsRequesting ="rcbTrainer_OnClientItemsRequesting" OnClientDropDownOpening ="rcbTrainer_OnClientDropDownOpening">
                                                   <HeaderTemplate>
                                                        <table width="500px">
                                                            <tr>
                                                                <td align="left" style="width: 100px;" valign="top">
                                                                    <asp:Label ID="lblCBFirstName" runat="server" Text="Last Name" />
                                                                </td>
                                                                <td align="left" style="width: 100px;" valign="top">
                                                                    <asp:Label ID="lblCBLastName" runat="server" Text="First Name" />
                                                                </td> 
                                                                <td align="left" style="width: 80px;" valign="top">
                                                                    <asp:Label ID="lblCBNpi" runat="server" Text="NPI" />
                                                                </td>
                                                                <td align="left" style="width: 200px;" valign="top">
                                                                    <asp:Label ID="lblCBTrainerType" runat="server" Text="Trainer Type" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                   </HeaderTemplate>
                                                   <ClientItemTemplate>
                                                        <table width="500px">
                                                            <tr>
                                                                <td align="left" style="width: 100px;" valign="top">
                                                                    #= Attributes.last_name #
                                                                </td>
                                                                <td align="left" style="width: 100px;" valign="top">
                                                                    #= Attributes.first_name #
                                                                </td>
                                                                <td align="left" style="width: 80px;" valign="top">
                                                                    #= Attributes.npi_number #
                                                                </td>
                                                                <td align="left" style="width: 200px;" valign="top">
                                                                    #= Attributes.description #
                                                                </td>
                                                            </tr>
                                                       </table>
                                                   </ClientItemTemplate>
                                                   <WebServiceSettings Path="../wsOnboarding.asmx" Method="GetTrainer">
                                                   </WebServiceSettings>
                                               </telerik:RadComboBox>
                                               <asp:Label ID="lblMandTrainer" runat="server" Text="*" ForeColor="Red" />
                                               <asp:RequiredFieldValidator ID="rfvTrainer" runat="server" ControlToValidate="rcbTrainer"
                                                    Font-Size="8pt" Font-Names="Verdana" Display="Dynamic" ErrorMessage="<br/>Please select Trainer"
                                                    ValidationGroup="vgTrainer" ForeColor="Red">
                                               </asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblLastName" runat="server" Text="Last Name: "></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 320px">
                                            <telerik:RadTextBox ID="rtbLastName" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="rtbLastName_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblLastNameMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            </br>
                                            <asp:RequiredFieldValidator ID="rfvLastName" runat="server" Display="Dynamic" ValidationGroup="vgAthTraInfo"
                                                ControlToValidate="rtbLastName" ErrorMessage="Please enter Last Name" ForeColor="Red">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblFirstName" runat="server" Text="First Name: "></asp:Label>
                                        </td>
                                        <td valign="top" colspan="3">
                                            <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="310px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="rtbFirstName_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblFirstNameMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            </br>
                                            <asp:RequiredFieldValidator ID="rfvFirstName" runat="server" Display="Dynamic" ValidationGroup="vgAthTraInfo"
                                                ControlToValidate="rtbFirstName" ErrorMessage="Please enter First Name" ForeColor="Red">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblTitle" runat="server" Text="Title : "></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 230px">
                                            <telerik:RadTextBox ID="rtbTitle" runat="server" Width="220px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="rtbTitle_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblTrnSpecialty" runat="server" Text="Specialty: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbTrnSpecialty" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="rtbTrnSpecialty_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblNPI" runat="server" Text="NPI: "></asp:Label>
                                        </td>
                                        <td valign="top" colspan="3">
                                            <telerik:RadTextBox ID="rtbNPI" runat="server" Width="310px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="rtbNPI_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblTrainerLicence" runat="server" Text="Licence #: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbTrainerLicence" runat="server" Width="220px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rtbTrainerLicence_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 150px;">
                                            <asp:Label ID="lblSoftCareDetailReport" runat="server" Text="Softcare TIN Extension : "></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbSoftCareDetailReport" runat="server" Width="300px" MaxLength="100"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rtbSoftCareDetailReport_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                            </telerik:RadTextBox> 
                                            
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblTrnDateAdded" runat="server" Text="Date Added: "></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 125px">
                                            <telerik:RadDatePicker ID="rdpDateAdded" runat="server" Width="120px" SkinID="clsPreAuthrtbFont"
                                                DateInput-DateFormat="MM-dd-yyyy">
                                                <DateInput ID="diDateAdded" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rdpDateAdded_onkeydown(this,event);">
                                                <ClientEvents OnValueChanged="raddatepicker_OnValueChanged" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td valign="top" >
                                            <asp:Label ID="lblTrainerTermDate" runat="server" Text="Term Date: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpTrainerTermDate" runat="server" Width="120px" SkinID="clsPreAuthrtbFont"
                                                DateInput-DateFormat="MM-dd-yyyy">
                                                <DateInput ID="diTrainerTermDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rdpTrainerTermDate_onkeydown(this,event);" >
                                                <ClientEvents OnValueChanged="raddatepicker_OnValueChanged" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                         </td>
                                        <td valign="top" style="width: 80px;">
                                            <asp:Label ID="lblTrainerExpDate" runat="server" Text="Expiry Date: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpTrainerExpiryDate" runat="server" Width="120px" SkinID="clsPreAuthrtbFont"
                                                DateInput-DateFormat="MM-dd-yyyy">
                                                <DateInput ID="diTrainerExpiryDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rdpTrainerExpiryDate_onkeydown(this,event);" >
                                                <ClientEvents OnValueChanged="raddatepicker_OnValueChanged" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                                                 <tr>
                            <td colspan="6">
                                <fieldset class="fieldsetborder">
                                    <legend>
                                        <asp:Label ID="lblAthCAQH" runat="server" Text="[CAQH Info]"></asp:Label>
                                    </legend>
                                    <table>
                                        <tr>
                                            <td valign="top" style="width: 50px;">
                                                <asp:Label ID="lblAthCAQHId" runat="server" Text="ID"></asp:Label>
                                            </td>
                                            <td valign="top" style="width: 280px;">
                                                <telerik:RadTextBox ID="rtbAthCAQHId" runat="server" Width="265px" MaxLength="40" onkeydown="rtbAthCAQHId_onkeydown(this,event);">
                                                 <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                                </telerik:RadTextBox>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblAthCAQHUsername" runat="server" Text="Username:"></asp:Label>
                                            </td>
                                            <td valign="top" style="width: 250px;">
                                                <telerik:RadTextBox ID="rtbAthCAQHUsername" runat="server" Width="240px" MaxLength="40" onkeydown="rtbAthCAQHUsername_onkeydown(this,event);">
                                                 <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                                </telerik:RadTextBox>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblAthCAQHPassword" runat="server" Text="Password"></asp:Label>
                                            </td>
                                            <td valign="top" style="width: 300px;">
                                                <telerik:RadTextBox ID="rtbAthCAQHPassword" runat="server" Width="265px" MaxLength="40" onkeydown="rtbAthCAQHPassword_onkeydown(this,event);">
                                                 <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                                </telerik:RadTextBox>
                                            </td>
                                         </tr>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblAthStatus" runat="server" Text="Status:"></asp:Label>
                                            </td>
                                            <td valign="top" style="width: 350px;">
                                                <telerik:RadTextBox ID="rtbAthStatus" runat="server" Width="265px" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="rtbAthStatus_onkeydown(this,event);">
                                                 <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                                </telerik:RadTextBox>
                                            </td>
                                            <td valign="top" style="width: 150px;">
                                                <asp:Label ID="lblAthCAQHReattesDate" runat="server" Text="Reattestation Date:"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpAthCAQHReattesDate" runat="server" Width="100px" SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy"> 
                                                    <DateInput ID="DateInput3" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" ClientEvents-OnValueChanged="raddatepicker_OnValueChanged"
                                                    onkeydown="rdpAthCAQHReattesDate_onkeydown(this,event);">
                                                        </DateInput>
                                                 </telerik:RadDatePicker>
                                            </td>
                                            <td valign="top" style="width: 200px;">
                                                <asp:Label ID="lblNxtReattesDate" runat="server" Text="Next Reattestation Date: "></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpAthNxtReattestation" runat="server" Width="100px" SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy">
                                                    <DateInput ID="DateInput4" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" ClientEvents-OnValueChanged="raddatepicker_OnValueChanged" onkeydown="rdpAthNxtReattestation_onkeydown(this,event);">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblNotes" runat="server" Text="Notes:"></asp:Label>
                                        </td>
                                        <td colspan="5" valign="top">
                                            <telerik:RadTextBox ID="rtbNotes" runat="server" TextMode="MultiLine" Height="60px"
                                                Width="1150px" onkeydown="rtbNotes_onkeydown(this,event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged"  />
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr id="trTrainerNetworkControls" runat="server">
                            <td>
                            <fieldset class="fieldsetborder">
                                    <legend>
                                        <asp:Label ID="lblTrainernetwork" runat="server" Text="[ Add Network ]"></asp:Label>
                                    </legend>
                                <table>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblTrainerCarrierName" runat="server" Text="Carrier Name: "></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 195px;" >
                                                            <telerik:RadComboBox ID="rcbTrainerNetwork" runat="server" AppendDataBoundItems="true" EmptyMessage="Select"
                                                                Width="180px" DropDownWidth="400px" TabIndex="6" AutoPostBack="false" EnableLoadOnDemand="true"
                                                                DataValueField="wf_carr_id" DataTextField="wf_carr_code" EnableTextSelection="true"
                                                                MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" OnClientItemsRequesting ="rcbTrainerNetwork_OnClientItemsRequesting"
                                                                onkeydown="rcbTrainerNetwork_onkeydown(this,event);" OnClientDropDownOpening ="rcbTrainer_OnClientDropDownOpening">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td align="left" style="width: 150px;">
                                                                                <asp:Label ID="lblTracarrcode" runat="server" Text="Code">
                                                                                </asp:Label>
                                                                            </td>
                                                                                <td align="left" style="width: 200px;">
                                                                                    <asp:Label ID="lblTraCarrName" runat="server" Text="Name">
                                                                                    </asp:Label>
                                                                                </td>
                                                                         </tr>
                                                                     </table>
                                                                 </HeaderTemplate>
                                                                 <ClientItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td align="left" style="width: 150px;">
                                                                                #= Text #
                                                                            </td>
                                                                            <td align="left" style="width: 200px;">
                                                                                #= Attributes.wf_carr_name #
                                                                            </td>
                                                                        </tr>
                                                                            </table>
                                                                            </ClientItemTemplate>
                                                                            <WebServiceSettings Path="../wsOnboarding.asmx" Method="GetNetworkCarrier">
                                                                            </WebServiceSettings>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblTraReqCarr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        </br>
                                                                        <asp:RequiredFieldValidator ID="rfvTranetwork" runat="server" Display="Dynamic" ValidationGroup="vgTraNetworkInfo"
                                                                            ControlToValidate="rcbTrainerNetwork" ErrorMessage="Please select Network" ForeColor="Red">
                                                                        </asp:RequiredFieldValidator>
                                                                    </td>
                                        <td valign="top">
                                            <asp:Label ID="lblTraNetworkStatus" runat="server" Text="Network Status : "></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbTraNetworkStatus" runat="server" Width="300px" MaxLength="40"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rtbTraNetworkStatus_onkeydown(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 120px;">
                                            <asp:Label ID="lblTraEffectiveDate" runat="server" Text="Effective Date: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpTraEffectivedate" runat="server" Width="100px" SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy">
                                            <DateInput ID="DateInput5" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rdpTraEffectivedate_onkeydown(this,event);">
                                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td valign="top" style="width: 120px;">
                                            <asp:Label ID="lblTraNwTermDate" runat="server" Text="Term Date: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpTraNetTermDate" runat="server" Width="100px" SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy">                                            
                                            <DateInput ID="DateInput6" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rdpTraNetTermDate_onkeydown(this,event);">
                                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                </table>
                             </fieldset>
                            </td>
                        </tr>
                        <tr>
                            <td align="center">
                                <table>
                                    <tr>
                                        <td style="float: right;" id="tdAthSaveCancel" runat="server">
                                            <telerik:RadButton ID="rbSave" runat="server" Text="Save" AutoPostBack="false" OnClientClicking="rbSave_OnClientClicking"
                                                OnClientClicked="rbSave_OnClientClicked" onkeydown="rbSave_onkeydown(this,event);">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbTraCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                OnClientClicked="rbTraCancel_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td id="tdAthOK" runat="server" style="display: none;">
                                            <telerik:RadButton ID="rbAthOk" runat="server" Text="OK" AutoPostBack="false" OnClientClicked="rbAthOk_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr id="trTranetworkgrid" runat="server">
                            <td>
                                <table>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgTrainerCarrier" runat="server" GridLines="None" AllowFilteringByColumn="false"
                                                AllowSorting="false">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                    <ClientEvents OnGridCreated="rgTrainerCarrier_OnGridCreated" OnRowDataBound="rgTrainerCarrier_OnRowDataBound" OnCommand="rgTrainerCarrier_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" TableLayout="Fixed"
                                                    AllowMultiColumnSorting="false" ClientDataKeyNames="prov_carr_cred_info_id,effective_date,term_date,network_status,wf_carr_name,wf_carr_code,wf_carr_id, ath_notes_cnt">
                                                    <CommandItemTemplate>
                                                        <table id="tblnetworkInfo" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px" valign="top">
                                                                    <asp:ImageButton ID="imgAddTraNetwork" runat="server" ToolTip="Add Trainer Network" ImageUrl="~/Picture/AddRecord.gif"
                                                                        OnClientClick="return imgAddTraNetwork_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap" valign="top">
                                                                    <asp:LinkButton ID="lnkAddTranetwork" runat="server" Text="Add Network" OnClientClick="return imgAddTraNetwork_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                 <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                                    <asp:ImageButton ID="imgucTrainerRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                        OnClientClick="return imgucTrainerRefresh_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: left">
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="AddEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                        </telerik:GridEditCommandColumn>
                                                           <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                            AllowFiltering="false" AllowSorting="false" UniqueName="imgTrainerNetworkucCredNotes">
                                                            <ItemTemplate>
                                                            <asp:ImageButton ID="imgTrainerNetworkucCredNotes" style="vertical-align: top" runat="server" ImageUrl="~/Picture/Notes.png" Width="18px" 
                                                            ToolTip="Notes" Height="18px" OnClientClick="return imgucTraCredNotes_OnClientClick(this);" />        
                                                            </ItemTemplate>
                                                            <HeaderStyle Width="35px" HorizontalAlign="Center"></HeaderStyle>
                                                            <ItemStyle Width="35px" HorizontalAlign="Center" />
                                                         </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="wf_carr_name" FilterControlAltText="Filter wf_carr_name  column"
                                                            AllowSorting="false" HeaderText="Carrier Name" SortExpression="wf_carr_name"
                                                            UniqueName="wf_carr_name" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                                            AllowFiltering="false">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"/>
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top"
                                                                Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="network_status" FilterControlAltText="Filter network_status  column"
                                                            AllowSorting="false" HeaderText="Network Status" SortExpression="network_status"
                                                            UniqueName="network_status" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                                            AllowFiltering="false">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"/>
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top"
                                                                Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="effective_date" FilterControlAltText="Filter effective_date  column"
                                                            AllowSorting="false" HeaderText="Effective Date" SortExpression="effective_date"
                                                            UniqueName="effective_date" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                                            AllowFiltering="false">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true"/>
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top"
                                                                Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="term_date" FilterControlAltText="Filter term_date  column"
                                                            AllowSorting="false" HeaderText="Term Date" SortExpression="term_date" UniqueName="term_date"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowFiltering="false">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true"/>
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true"  VerticalAlign="Top"
                                                                Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                            UniqueName="DeleteNetwork">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
    <tr>
        <asp:HiddenField ID="hfAthTraId" runat ="server" />
        <asp:HiddenField ID="hfGrpId" runat ="server" />  
         <asp:HiddenField ID="hfHcCredInfoId" runat ="server" />
         <asp:HiddenField ID="hfHcId" runat ="server" />
         <asp:HiddenField ID="hfAthTraCredInfoId" runat ="server" />
         <asp:HiddenField ID="hfTraCarrCredInfoId" runat="server" />
          <asp:HiddenField ID="hfContext" runat ="server" />
          <asp:HiddenField ID="hfathBilFlag" runat="server" />
        <UC:ucOnboardCredNotes ID="ucOnboardCredNotes" runat="server" />      
    </tr>
</table>
<telerik:RadAjaxLoadingPanel ID="ralpAthTraInfo" runat ="server" >
</telerik:RadAjaxLoadingPanel>
<style type="text/css">
.fieldsetborder
        {
            border-right: black 1px solid;
            border-top: black 1px solid;
            border-left: black 1px solid;
            border-bottom: black 1px solid;
        }
        
        .RadButton .rbDecorated
        {
            width: 70px;
            padding-left: 8px;
            padding-right: 12px;
        }
</style>
<telerik:RadScriptBlock ID="rsbEntityinfo" runat="server">
    <script type="text/javascript" language="javascript">
        var mode = "";
        var ath_tra_id = "";
        var grp_name = "";
        var ath_tra_cred_info_id = "";
        var clickedOk = "N";
        var TrainerSave = "Y";
        var NetMode = "";
        var ActiveFlag;

        function rbSave_OnClientClicking(sender, args) {            
            if (document.getElementById("<%= hfHcCredInfoId.ClientID %>").value == "") {
                alert("Please save Facility Credential Information for - " + $find("<%= rtbAthFacilityContext.ClientID %>").get_value());
                args.set_cancel(true);
                return false;
            }
            if (TrainerSave == "Y") {
                var rfvLastName = document.getElementById($find("<%= rtbLastName.ClientID%>").get_id().replace("rtbLastName", "rfvLastName"));
                var rfvFirstName = document.getElementById($find("<%= rtbFirstName.ClientID%>").get_id().replace("rtbFirstName", "rfvFirstName"));
                var rfvTrainer = document.getElementById($find("<%= rcbTrainer.ClientID%>").get_id().replace("rcbTrainer", "rfvTrainer"));
                ValidatorEnable(rfvLastName, false);
                ValidatorEnable(rfvFirstName, false);
                ValidatorEnable(rfvTrainer, false);
                if ($find("<%= rtbLastName.ClientID %>").get_value() == "" || $find("<%= rtbFirstName.ClientID %>").get_value() == "") {
                    ValidatorEnable(rfvLastName, true);
                    ValidatorEnable(rfvFirstName, true);
                    args.set_cancel(true);
                }
                if (ath_tra_id == "") {
                    var rfvTrainer = document.getElementById($find("<%= rcbTrainer.ClientID%>").get_id().replace("rcbTrainer", "rfvTrainer"));
                    ValidatorEnable(rfvTrainer, true);
                    args.set_cancel(true);
                }
            }
            else {
                var rfvTranetwork = document.getElementById($find("<%= rcbTrainerNetwork.ClientID%>").get_id().replace("rcbTrainerNetwork", "rfvTranetwork"));
                ValidatorEnable(rfvTranetwork, false);
                if ($find("<%= rcbTrainerNetwork.ClientID%>").get_value() == "") {
                    ValidatorEnable(rfvTranetwork, true);
                    args.set_cancel(true);
                }
            }
        }
       

         function rbSave_OnClientClicked(sender, args) {             
             if (TrainerSave == "Y") {
                 $find('<%= ralpAthTraInfo.ClientID %>').show('<%= tblAthTraInfo.ClientID %>');
                 var rdpDateAdded = "";
                 var rdpTrainerExpiryDate = "";
                 var rdpAthCAQHReattesDate = "";
                 var rdpAthNxtReattestation = "";
                 var rdpTrainerTermDate = "";
                 if ($find("<%= rdpDateAdded.ClientID %>").get_selectedDate() != null)
                     rdpDateAdded = $find("<%= rdpDateAdded.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                 if ($find("<%= rdpTrainerExpiryDate.ClientID %>").get_selectedDate() != null)
                     rdpTrainerExpiryDate = $find("<%= rdpTrainerExpiryDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                 if ($find("<%= rdpAthCAQHReattesDate.ClientID %>").get_selectedDate() != null)
                     rdpAthCAQHReattesDate = $find("<%= rdpAthCAQHReattesDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                 if ($find("<%= rdpAthNxtReattestation.ClientID %>").get_selectedDate() != null)
                     rdpAthNxtReattestation = $find("<%= rdpAthNxtReattestation.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                 if ($find("<%= rdpTrainerTermDate.ClientID %>").get_selectedDate() != null)
                     rdpTrainerTermDate = $find("<%= rdpTrainerTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                 wsOnboarding.SaveAthTrainfo(mode, ath_tra_cred_info_id, ath_tra_id, $find("<%= rtbLastName.ClientID %>").get_value(), $find("<%= rtbFirstName.ClientID %>").get_value(),
                                        $find("<%= rtbTitle.ClientID %>").get_value(), $find("<%= rtbTrnSpecialty.ClientID %>").get_value(), $find("<%= rtbNPI.ClientID %>").get_value(), rdpDateAdded,
                                        $find("<%= rtbSoftCareDetailReport.ClientID %>").get_value(), document.getElementById("<%= hfHcCredInfoId.ClientID%>").value, rdpTrainerExpiryDate, $find("<%= rtbTrainerLicence.ClientID %>").get_value(),
                                        $find("<%= rtbAthCAQHId.ClientID %>").get_value(), $find("<%= rtbAthCAQHUsername.ClientID %>").get_value(), $find("<%= rtbAthCAQHPassword.ClientID %>").get_value(), $find("<%= rtbAthStatus.ClientID %>").get_value(), rdpAthCAQHReattesDate, rdpAthNxtReattestation, rdpTrainerTermDate, $find("<%= rtbNotes.ClientID %>").get_value(), SaveAthTrainfoSuccess, SaveAthTrainfoFailure);

             }
             else {
                 var effDate = "", termdate = "";
                 if ($find("<%= rdpTraEffectivedate.ClientID %>").get_selectedDate() != null)
                     effDate = $find("<%= rdpTraEffectivedate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                 if ($find("<%= rdpTraNetTermDate.ClientID %>").get_selectedDate() != null)
                     termdate = $find("<%= rdpTraNetTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                 if (NetMode == "INSERT")
                     TrainernetworkCredId = "";
                 $find('<%= ralpAthTraInfo.ClientID %>').show('<%= tblAthTraInfo.ClientID %>');
                 wsOnboarding.SaveNetworkInfo(NetMode, TrainernetworkCredId, "", $find("<%= rcbTrainerNetwork.ClientID %>").get_value(), $find("<%= rtbTraNetworkStatus.ClientID %>").get_value(),
                                effDate, termdate, ath_tra_cred_info_id, SaveAthNetworkInfoSuccess, SaveAthNetworkInfoFailure);
             }          
        }
       

        function SaveAthNetworkInfoSuccess(result){
         if (result.split("|")[0] == "SUCCESS") {
                alert("Saved Successfully");
                 document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.display = "none";
                document.getElementById("<%= trTranetworkgrid.ClientID %>").style.display = "";
                TrainerSave = "Y";
                document.getElementById("<%= hfTraCarrCredInfoId.ClientID %>").value = result.split("|")[1];
                document.getElementById("<%= hfAthTraCredInfoId.ClientID %>").value = ath_tra_cred_info_id;
                wsOnboarding.GetNetwork("", ath_tra_cred_info_id, GetTrainerNetworkSuccess);
                 $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
                }
                else {
                $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
                alert(result.split("|")[1]);
            }
        }

        function SaveAthNetworkInfoFailure(result){
         $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
            alert(result.get_message());
        }

        function SaveAthTrainfoSuccess(result) {
            if (result.split("|")[0] == "SUCCESS") {
                alert("Saved Successfully");
                document.getElementById("<%= hfAthTraId.ClientID %>").value = result.split("|")[2];
                $find("<%= rcbTrainer.ClientID %>").disable();
                wsOnboarding.GetTrainerInfo(document.getElementById("<%= hfAthTraId.ClientID %>").value, document.getElementById("<%= hfHcId.ClientID %>").value, GetTrainerInfoSuccess, GetTrainerInfoFailure);
                $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
                ath_tra_id = "";
                ath_tra_cred_info_id = "";
                document.getElementById("<%= hfAthTraCredInfoId.ClientID %>").value = result.split("|")[1];
                document.getElementById("<%= hfHcCredInfoId.ClientID%>").value = "";
                document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.display = "none";
                document.getElementById("<%= trTranetworkgrid.ClientID %>").style.display = "";
            }
            else {
                $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
                alert(result.split("|")[1]);
            }
        }

        function SaveAthTrainfoFailure(result) {
            $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
            alert(result.get_message());
        }

        function GetTrainerNetworkSuccess(result) {
            var rgTrainerCarrier = $find("<%= rgTrainerCarrier.ClientID%>").get_masterTableView();
            if (result.length > 0) {
                if (result[0].ErrMsg == "SUCCESS") {                    
                    rgTrainerCarrier.set_virtualItemCount(result[0].RowCount);
                    rgTrainerCarrier.set_dataSource(result);
                    rgTrainerCarrier.clearSelectedItems();
                    rgTrainerCarrier.dataBind();
                    rgTrainerCarrier_OnGridCreated($find("<%= rgTrainerCarrier.ClientID %>"), '');
                    if (rgTrainerCarrier.get_selectedItems().length == 0)
                        rgTrainerCarrier.selectItem(rgTrainerCarrier.get_dataItems()[0].get_element());                    
                }
                else {
                     $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
                    alert(result[0].ErrMsg);
                }
            }
            else {
                $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
                BindEmptyTrainerCarrier();
                return false;
            }
            $find("<%= rwAthTraInfo.ClientID %>").set_height(document.getElementById("<%= tblAthTraInfo.ClientID %>").clientHeight + 90 + "px");
            $find("<%= rtbLastName.ClientID %>").focus();
          $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
        
        }        

        function BindEmptyTrainerCarrier(){
         $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
           var rgTrainerCarrier = $find("<%= rgTrainerCarrier.ClientID%>").get_masterTableView();
            rgTrainerCarrier.clearSelectedItems();
            rgTrainerCarrier.set_dataSource(new Array());
            rgTrainerCarrier.dataBind();
            rgTrainerCarrier_OnGridCreated($find("<%= rgTrainerCarrier.ClientID %>"), '');
            $find("<%= rwAthTraInfo.ClientID %>").set_height(document.getElementById("<%= tblAthTraInfo.ClientID %>").clientHeight + 90 + "px");
        }

        function rbTraCancel_OnClientClicked(sender, args) {
            if (TrainerSave == "Y") {
                if (document.getElementById("<%= hfAthTraId.ClientID %>").value != "") {
                    wsOnboarding.GetTrainerInfo(document.getElementById("<%= hfAthTraId.ClientID %>").value, document.getElementById("<%= hfHcId.ClientID %>").value, GetTrainerInfoSuccess, GetTrainerInfoFailure);
                }
                else {
                    $find("<%= rcbTrainer.ClientID %>").enable();
                    $find("<%= rcbTrainer.ClientID %>").set_text("");
                    $find("<%= rcbTrainer.ClientID %>").set_value("");
                    $find("<%= rtbLastName.ClientID %>").set_value("");
                    $find("<%= rtbFirstName.ClientID %>").set_value("");
                    $find("<%= rtbTitle.ClientID %>").set_value("");
                    $find("<%= rtbTrnSpecialty.ClientID %>").set_value("");
                    $find("<%= rtbNPI.ClientID %>").set_value("");
                    $find("<%= rdpDateAdded.ClientID %>").set_selectedDate(null);
                    $find("<%= rtbSoftCareDetailReport.ClientID %>").set_value("");
                    $find("<%= rtbTrainerLicence.ClientID %>").set_value("");
                    $find("<%= rdpTrainerExpiryDate.ClientID %>").set_selectedDate(null);
                    $find("<%= rtbAthCAQHId.ClientID %>").set_value("");
                    $find("<%= rtbAthCAQHUsername.ClientID %>").set_value("");
                    $find("<%= rtbAthCAQHPassword.ClientID %>").set_value("");
                    $find("<%= rtbAthStatus.ClientID %>").set_value("");
                    $find("<%= rdpAthCAQHReattesDate.ClientID %>").set_selectedDate(null);
                    $find("<%= rdpAthNxtReattestation.ClientID %>").set_selectedDate(null);
                    $find("<%= rdpTrainerTermDate.ClientID %>").set_selectedDate(null);
                    $find("<%= rtbNotes.ClientID %>").set_value("");
                }
            }
            else {
                document.getElementById("<%= trTranetworkgrid.ClientID %>").style.display = "";
                document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.display = "none";
                TrainerControlsReadonlyFalse();
                NetMode = "";
                TrainerSave = "";
                document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.backgroundColor = "";
                rgTrainerCarrier_OnGridCreated($find("<%= rgTrainerCarrier.ClientID %>"), '');
            }
             $find("<%= rwAthTraInfo.ClientID %>").set_height(document.getElementById("<%= tblAthTraInfo.ClientID %>").clientHeight + 90 + "px");
        }

        function rbAthOk_OnClientClicked(sender, args) {
            clickedOk = "Y";
            $find("<%= rwAthTraInfo.ClientID %>").close();
        }        

        function rtbLastName_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbLastName", "rtbFirstName")).focus();
                }, 10);
            }
        }

        function rtbFirstName_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbFirstName", "rtbTitle")).focus();
                }, 10);
            }
        }

        function rtbTitle_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbTitle", "rtbTrnSpecialty")).focus();
                }, 10);
            }
        }

        function rtbTrnSpecialty_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbTrnSpecialty", "rtbNPI")).focus();
                }, 10);
            }
        }

        function rtbNPI_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbNPI", "rtbTrainerLicence")).focus();
                }, 10);
            }
        }

        function rdpDateAdded_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpDateAdded", "rdpTrainerTermDate")).focus();
                }, 10);
            }
        }

        function rtbSoftCareDetailReport_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbSoftCareDetailReport", "rdpDateAdded")).get_dateInput().focus();
                }, 10);
            }
        }

        function rtbTrainerLicence_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbTrainerLicence", "rtbSoftCareDetailReport")).focus();
                }, 10);
            }
        }

         function rdpTrainerExpiryDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpTrainerExpiryDate_dateInput", "rtbAthCAQHId")).focus();
                }, 10);
            }
        }


        function rtbAthCAQHId_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbAthCAQHId", "rtbAthCAQHUsername")).focus();
                }, 10);
            }
        }

        function rtbAthCAQHUsername_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbAthCAQHUsername", "rtbAthCAQHPassword")).focus();
                }, 10);
            }
        }

        function rtbAthCAQHPassword_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbAthCAQHPassword", "rtbAthStatus")).focus();
                }, 10);
            }
        }

        function rtbAthStatus_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbAthStatus", "rdpAthCAQHReattesDate")).get_dateInput().focus();
                }, 10);
            }
        }

        function rdpAthCAQHReattesDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpAthCAQHReattesDate", "rdpAthNxtReattestation")).focus();
                }, 10);
            }
        }

        function rdpAthNxtReattestation_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpAthNxtReattestation_dateInput", "rtbNotes")).focus();
                }, 10);
            }
        }

        function rtbNotes_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbNotes", "rbSave")).focus();
                }, 10);
            }
        }

        function rbSave_onkeydown(sender, event) {
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rbSave", "rbTraCancel")).focus();
                }, 10);
            }
        }

        function rdpTrainerTermDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpTrainerTermDate", "rdpTrainerExpiryDate")).focus();
                }, 10);
            }
        }

        //Network

        function rcbTrainerNetwork_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rcbTrainerNetwork", "rtbTraNetworkStatus")).focus();
                }, 10);
            }
        }

        function rtbTraNetworkStatus_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbTraNetworkStatus", "rdpTraEffectivedate")).get_dateInput().focus();
                }, 10);
            }
        }

        function rdpTraEffectivedate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpTraEffectivedate", "rdpTraNetTermDate")).focus();
                }, 10);
            }
        }

        function rdpTraNetTermDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpTraNetTermDate_dateInput", "rbSave")).focus();
                }, 10);
            }
        }


        function PreventBackSpace(sender, e) {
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

        function raddatepicker_OnValueChanged(sender, args) {
            var id = sender.get_element().id.replace("_dateInput", "") + "_wrapper";
            var OldValue = $get(id).getAttribute("OldValue");
            if (sender.get_selectedDate() != null) {
                if ((sender.get_selectedDate().format("MM-dd-yyyy") != OldValue)) {
                    sender.get_styles().EnabledStyle[0] = "background-color: Yellow";
                    sender.get_styles().HoveredStyle[0] = "background-color: Yellow";
                    sender.get_styles().FocusedStyle[0] = "background-color: Yellow";
                    sender.updateCssClass();
                }
                else {
                    sender.get_styles().EnabledStyle[0] = "background-color: White";
                    sender.get_styles().HoveredStyle[0] = "background-color: White";
                    sender.get_styles().FocusedStyle[0] = "background-color: White";
                    sender.updateCssClass();
                }
            }
            else {
                if (OldValue != "") {
                    sender.get_styles().EnabledStyle[0] = "background-color: Yellow";
                    sender.get_styles().HoveredStyle[0] = "background-color: Yellow";
                    sender.get_styles().FocusedStyle[0] = "background-color: Yellow";
                    sender.updateCssClass();
                }
                else {
                    sender.get_styles().EnabledStyle[0] = "background-color: White";
                    sender.get_styles().HoveredStyle[0] = "background-color: White";
                    sender.get_styles().FocusedStyle[0] = "background-color: White";
                    sender.updateCssClass();
                }
            }
        }

        function textvalue_OnValueChanged(sender, args) {
            if ((sender.get_value() != "") && (sender.get_value() != sender._textBoxElement.getAttribute("OldValue"))) {
                sender.get_styles().EnabledStyle[0] = "background-color: Yellow";
                sender.get_styles().HoveredStyle[0] = "background-color: Yellow";
                sender.get_styles().FocusedStyle[0] = "background-color: Yellow";
                sender.updateCssClass();
            }
            else if (sender.get_value() == "") {
                if (sender._textBoxElement.getAttribute("OldValue") != "") {
                    sender.get_styles().EnabledStyle[0] = "background-color: Yellow";
                    sender.get_styles().HoveredStyle[0] = "background-color: Yellow";
                    sender.get_styles().FocusedStyle[0] = "background-color: Yellow";
                    sender.updateCssClass();
                }
                else {
                    sender.get_styles().EnabledStyle[0] = "background-color: White";
                    sender.get_styles().HoveredStyle[0] = "background-color: White";
                    sender.get_styles().FocusedStyle[0] = "background-color: White";
                    sender.updateCssClass();
                }
            }
            else {
                sender.get_styles().EnabledStyle[0] = "background-color: White";
                sender.get_styles().HoveredStyle[0] = "background-color: White";
                sender.get_styles().FocusedStyle[0] = "background-color: White";
                sender.updateCssClass();
            }
        }

        function removeCSSTrainer() {
            $find("<%= rtbLastName.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbLastName.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbLastName.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbLastName.ClientID %>").updateCssClass();

            $find("<%= rtbFirstName.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbFirstName.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbFirstName.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbFirstName.ClientID %>").updateCssClass();

            $find("<%= rtbTitle.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbTitle.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbTitle.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbTitle.ClientID %>").updateCssClass();

            $find("<%= rtbTrnSpecialty.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbTrnSpecialty.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbTrnSpecialty.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbTrnSpecialty.ClientID %>").updateCssClass();

            $find("<%= rtbNPI.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbNPI.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbNPI.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbNPI.ClientID %>").updateCssClass();

            var rdpDateAdded = $find("<%= rdpDateAdded.ClientID %>" + "_dateInput");
            rdpDateAdded.get_styles().EnabledStyle[0] = "background-color: White";
            rdpDateAdded.get_styles().HoveredStyle[0] = "background-color: White";
            rdpDateAdded.get_styles().FocusedStyle[0] = "background-color: White";
            rdpDateAdded.updateCssClass();

            $find("<%= rtbSoftCareDetailReport.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbSoftCareDetailReport.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbSoftCareDetailReport.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbSoftCareDetailReport.ClientID %>").updateCssClass();

            $find("<%= rtbTrainerLicence.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbTrainerLicence.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbTrainerLicence.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbTrainerLicence.ClientID %>").updateCssClass();

            var rdpTrainerExpiryDate = $find("<%= rdpTrainerExpiryDate.ClientID %>" + "_dateInput");
            rdpTrainerExpiryDate.get_styles().EnabledStyle[0] = "background-color: White";
            rdpTrainerExpiryDate.get_styles().HoveredStyle[0] = "background-color: White";
            rdpTrainerExpiryDate.get_styles().FocusedStyle[0] = "background-color: White";
            rdpTrainerExpiryDate.updateCssClass();

            $find("<%= rtbAthCAQHId.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbAthCAQHId.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbAthCAQHId.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbAthCAQHId.ClientID %>").updateCssClass();

            $find("<%= rtbAthCAQHUsername.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbAthCAQHUsername.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbAthCAQHUsername.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbAthCAQHUsername.ClientID %>").updateCssClass();

            $find("<%= rtbAthCAQHPassword.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbAthCAQHPassword.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbAthCAQHPassword.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbAthCAQHPassword.ClientID %>").updateCssClass();

            $find("<%= rtbAthStatus.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbAthStatus.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbAthStatus.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbAthStatus.ClientID %>").updateCssClass();

            $find("<%= rtbNotes.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbNotes.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbNotes.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbNotes.ClientID %>").updateCssClass();

            var rdpAthCAQHReattesDate = $find("<%= rdpAthCAQHReattesDate.ClientID %>" + "_dateInput");
            rdpAthCAQHReattesDate.get_styles().EnabledStyle[0] = "background-color: White";
            rdpAthCAQHReattesDate.get_styles().HoveredStyle[0] = "background-color: White";
            rdpAthCAQHReattesDate.get_styles().FocusedStyle[0] = "background-color: White";
            rdpAthCAQHReattesDate.updateCssClass();

            var rdpAthNxtReattestation = $find("<%= rdpAthNxtReattestation.ClientID %>" + "_dateInput");
            rdpAthNxtReattestation.get_styles().EnabledStyle[0] = "background-color: White";
            rdpAthNxtReattestation.get_styles().HoveredStyle[0] = "background-color: White";
            rdpAthNxtReattestation.get_styles().FocusedStyle[0] = "background-color: White";
            rdpAthNxtReattestation.updateCssClass();

            var rdpTrainerTermDate = $find("<%= rdpTrainerTermDate.ClientID %>" + "_dateInput");
            rdpTrainerTermDate.get_styles().EnabledStyle[0] = "background-color: White";
            rdpTrainerTermDate.get_styles().HoveredStyle[0] = "background-color: White";
            rdpTrainerTermDate.get_styles().FocusedStyle[0] = "background-color: White";
            rdpTrainerTermDate.updateCssClass();
        }

        function rwAthTraInfo_OnClientBeforeClose(sender, args) {
            if (clickedOk == "N") {
                var DateAdded = "";
                var rdpTrainerExpiryDate = "";
                var rdpAthCAQHReattesDate = "", rdpAthNxtReattestation = "", rdpTrainerTermDate="";
                if ($find("<%= rdpDateAdded.ClientID %>").get_selectedDate() != null)
                    DateAdded = $find("<%= rdpDateAdded.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpTrainerExpiryDate.ClientID %>").get_selectedDate() != null)
                    rdpTrainerExpiryDate = $find("<%= rdpTrainerExpiryDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpAthCAQHReattesDate.ClientID %>").get_selectedDate() != null)
                    rdpAthCAQHReattesDate = $find("<%= rdpAthCAQHReattesDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpAthNxtReattestation.ClientID %>").get_selectedDate() != null)
                    rdpAthNxtReattestation = $find("<%= rdpAthNxtReattestation.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpTrainerTermDate.ClientID %>").get_selectedDate() != null)
                    rdpTrainerTermDate = $find("<%= rdpTrainerTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if (
                    ($find("<%= rtbLastName.ClientID %>").get_value() != $find("<%= rtbLastName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                    ($find("<%= rtbFirstName.ClientID %>").get_value() != $find("<%= rtbFirstName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                    ($find("<%= rtbTitle.ClientID %>").get_value() != $find("<%= rtbTitle.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                    ($find("<%= rtbTrnSpecialty.ClientID %>").get_value() != $find("<%= rtbTrnSpecialty.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                    ($find("<%= rtbNPI.ClientID %>").get_value() != $find("<%= rtbNPI.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                    ($find("<%= rtbSoftCareDetailReport.ClientID %>").get_value() != $find("<%= rtbSoftCareDetailReport.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                    (DateAdded != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpDateAdded_wrapper").getAttribute("OldValue")) ||
                    (rdpTrainerExpiryDate != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpTrainerExpiryDate_wrapper").getAttribute("OldValue")) ||
                    ($find("<%= rtbTrainerLicence.ClientID %>").get_value() != $find("<%= rtbTrainerLicence.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                    ($find("<%= rtbAthCAQHId.ClientID %>").get_value() != $find("<%= rtbAthCAQHId.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                    ($find("<%= rtbAthCAQHUsername.ClientID %>").get_value() != $find("<%= rtbAthCAQHUsername.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                    ($find("<%= rtbAthCAQHPassword.ClientID %>").get_value() != $find("<%= rtbAthCAQHPassword.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                    ($find("<%= rtbAthStatus.ClientID %>").get_value() != $find("<%= rtbAthStatus.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                    (rdpAthCAQHReattesDate != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpAthCAQHReattesDate_wrapper").getAttribute("OldValue")) ||
                    (rdpAthNxtReattestation != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpAthNxtReattestation_wrapper").getAttribute("OldValue")) ||
                    (rdpTrainerTermDate != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpTrainerTermDate_wrapper").getAttribute("OldValue")) ||
                    ($find("<%= rtbNotes.ClientID %>").get_value() != $find("<%= rtbNotes.ClientID %>")._textBoxElement.getAttribute("OldValue")) 
                   ) {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                    return false;
                }
            }
        }

        function rwAthTraInfo_OnClientShow(sender, args) {
            if (document.getElementById("<%= hfContext.ClientID %>").value == "TRAINER") {
                if (document.getElementById("<%= hfAthTraId.ClientID %>").value != "") {
                    var username = '<%= Session("Username")%>';
                    $find('<%= ralpAthTraInfo.ClientID %>').show('<%= tblAthTraInfo.ClientID %>');
                    wsOnboarding.ShowSaveCancel(username, ShowAthSaveCancelSuccess, ShowSaveCancelFailure);
                    wsOnboarding.GetTrainerInfo(document.getElementById("<%= hfAthTraId.ClientID %>").value, document.getElementById("<%= hfHcId.ClientID %>").value, GetTrainerInfoSuccess, GetTrainerInfoFailure);
                    document.getElementById("<%= trTranetworkgrid.ClientID %>").style.display = "";
                    document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.display = "none";
                    document.getElementById("<%= trrcbTrainer.ClientID %>").style.display = "none";
                    TrainerSave = "Y";
                    TrainerControlsReadonlyFalse();
                }
                else {
                    mode = "INSERT";
                    ath_tra_id = "";
                    TrainerSave = "Y";
                    ath_tra_cred_info_id = "";
                    $find("<%= rcbTrainer.ClientID %>").enable();
                    $find("<%= rcbTrainer.ClientID %>").set_text("");
                    $find("<%= rcbTrainer.ClientID %>").set_value("");
                    $find("<%= rtbLastName.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbFirstName.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbNPI.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbTitle.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbTrnSpecialty.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    document.getElementById($find("<%= rdpDateAdded.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    $find("<%= rtbSoftCareDetailReport.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    document.getElementById($find("<%= rdpTrainerExpiryDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    $find("<%= rtbTrainerLicence.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    document.getElementById("<%= trTranetworkgrid.ClientID %>").style.display = "none";
                    document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.display = "none";
                    document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.backgroundColor = "#CCFF99";
                    document.getElementById("<%= trrcbTrainer.ClientID%>").style.display = "";
                    $find("<%= rcbTrainer.ClientID %>").get_inputDomElement().focus();
                    $find("<%= rtbAthCAQHId.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbAthCAQHUsername.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbAthCAQHPassword.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbAthStatus.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    document.getElementById($find("<%= rdpAthCAQHReattesDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    document.getElementById($find("<%= rdpAthNxtReattestation.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    document.getElementById($find("<%= rdpTrainerTermDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    $find("<%= rtbNotes.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    TrainerControlsReadonlyFalse();
                }
                $find("<%= rtbLastName.ClientID %>").set_value("");
                $find("<%= rtbFirstName.ClientID %>").set_value("");
                $find("<%= rtbTitle.ClientID %>").set_value("");
                $find("<%= rtbTrnSpecialty.ClientID %>").set_value("");
                $find("<%= rtbNPI.ClientID %>").set_value("");
                $find("<%= rdpDateAdded.ClientID %>").set_selectedDate(null);
                $find("<%= rtbSoftCareDetailReport.ClientID %>").set_value("");
                $find("<%= rdpTrainerExpiryDate.ClientID %>").set_selectedDate(null);
                $find("<%= rtbTrainerLicence.ClientID %>").set_value("");
                $find("<%= rtbAthCAQHId.ClientID %>").set_value("");
                $find("<%= rtbAthCAQHUsername.ClientID %>").set_value("");
                $find("<%= rtbAthCAQHPassword.ClientID %>").set_value("");
                $find("<%= rtbAthStatus.ClientID %>").set_value("");
                $find("<%= rdpAthCAQHReattesDate.ClientID %>").set_selectedDate(null);
                $find("<%= rdpAthNxtReattestation.ClientID %>").set_selectedDate(null);
                $find("<%= rdpTrainerTermDate.ClientID %>").set_selectedDate(null);
                $find("<%= rtbNotes.ClientID %>").set_value("");
                removeCSSTrainer();
                var rfvLastName = document.getElementById($find("<%= rtbLastName.ClientID%>").get_id().replace("rtbLastName", "rfvLastName"));
                var rfvFirstName = document.getElementById($find("<%= rtbFirstName.ClientID%>").get_id().replace("rtbFirstName", "rfvFirstName"));
                var rfvTrainer = document.getElementById($find("<%= rcbTrainer.ClientID%>").get_id().replace("rcbTrainer", "rfvTrainer"));
                ValidatorEnable(rfvLastName, false);
                ValidatorEnable(rfvFirstName, false);
                ValidatorEnable(rfvTrainer, false);
            }
            else if (document.getElementById("<%= hfContext.ClientID %>").value == "NETWORK") {
                wsOnboarding.GetTrainerInfo(document.getElementById("<%= hfAthTraId.ClientID %>").value, document.getElementById("<%= hfHcId.ClientID %>").value, GetTrainerInfoSuccess, GetTrainerInfoFailure);
                TrainerControlsReadonly();
                if (document.getElementById("<%= hfTraCarrCredInfoId.ClientID %>").value != "") {
                    NetMode = "UPDATE";
                    document.getElementById("<%= trTranetworkgrid.ClientID %>").style.display = "none";
                    document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.display = "";
                    document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.backgroundColor = "#CCFF99";
                    document.getElementById("<%= trrcbTrainer.ClientID%>").style.display = "none";    
                    TrainerSave = "N";
                    TrainernetworkCredId = document.getElementById("<%= hfTraCarrCredInfoId.ClientID %>").value;
                    $find("<%= rcbTrainerNetwork.ClientID %>").disable();
                    $find("<%= rdpTraEffectivedate.ClientID %>").get_dateInput().focus();
                }
                else {
                    document.getElementById("<%= trrcbTrainer.ClientID%>").style.display = "none";                                                                        // For Network Insert
                    document.getElementById("<%= trTranetworkgrid.ClientID %>").style.display = "none";
                    document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.display = "";
                    document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.backgroundColor = "#CCFF99";
                    clearTrainerNetworkControls();
                    $find("<%= rcbTrainerNetwork.ClientID %>").get_inputDomElement().focus();        
                  }
                  var rfvTranetwork = document.getElementById($find("<%= rcbTrainerNetwork.ClientID%>").get_id().replace("rcbTrainerNetwork", "rfvTranetwork"));
                  ValidatorEnable(rfvTranetwork, false);
             }
              $find("<%= rwAthTraInfo.ClientID %>").set_height(document.getElementById("<%= tblAthTraInfo.ClientID %>").clientHeight + 70 + "px");
        }

        function GetTrainerInfoSuccess(result) {
            if (result.split("|")[0] != "SUCCESS") {
                alert(result.split("|")[1]);
                return false;
            }
            else {
                ActiveFlag = result.split("|")[23];
                $find("<%= rtbLastName.ClientID %>").set_value(result.split("|")[2]);
                $find("<%= rtbLastName.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[2]);
                $find("<%= rtbFirstName.ClientID %>").set_value(result.split("|")[3]);
                $find("<%= rtbFirstName.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[3]);
                $find("<%= rtbNPI.ClientID %>").set_value(result.split("|")[6]);
                $find("<%= rtbNPI.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[6]);
                if (result.split("|")[1] != "") {
                    var DateAdded = null;
                    var TrainerExpiryDate = null;
                    var TermDate = null;
                    if ((result.split("|")[8] != "") && (result.split("|")[8] != null))
                        DateAdded = new Date(result.split("|")[8]);
                    if ((result.split("|")[15] != "") && (result.split("|")[15] != null))
                        TrainerExpiryDate = new Date(result.split("|")[15]);
                     if ((result.split("|")[22] != "") && (result.split("|")[22] != null))
                        TermDate = new Date(result.split("|")[22]);
                    $find("<%= rtbTitle.ClientID %>").set_value(result.split("|")[4]);
                    $find("<%= rtbTitle.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[4]);
                    $find("<%= rtbTrainerLicence.ClientID %>").set_value(result.split("|")[14]);
                    $find("<%= rtbTrainerLicence.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[14]);
                    $find("<%= rtbTrnSpecialty.ClientID %>").set_value(result.split("|")[5]);
                    $find("<%= rtbTrnSpecialty.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[5]);
                    $find("<%= rdpDateAdded.ClientID %>").set_selectedDate(DateAdded);
                    $find("<%= rdpTrainerExpiryDate.ClientID %>").set_selectedDate(TrainerExpiryDate);
                    $find("<%= rdpTrainerTermDate.ClientID %>").set_selectedDate(TermDate);
                    if (DateAdded != null)
                        document.getElementById($find("<%= rdpDateAdded.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", $find("<%= rdpDateAdded.ClientID %>").get_selectedDate().format("MM-dd-yyyy"));
                    else
                        document.getElementById($find("<%= rdpDateAdded.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    if (TrainerExpiryDate != null)
                        document.getElementById($find("<%= rdpTrainerExpiryDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", $find("<%= rdpTrainerExpiryDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"));
                    else
                        document.getElementById($find("<%= rdpTrainerExpiryDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    $find("<%= rtbSoftCareDetailReport.ClientID %>").set_value(result.split("|")[7]);
                    $find("<%= rtbSoftCareDetailReport.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[7]);
                    $find("<%= rtbAthCAQHId.ClientID %>").set_value(result.split("|")[16]);
                    $find("<%= rtbAthCAQHId.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[16]);
                    $find("<%= rtbAthCAQHUsername.ClientID %>").set_value(result.split("|")[17]);
                    $find("<%= rtbAthCAQHUsername.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[17]);
                    $find("<%= rtbAthCAQHPassword.ClientID %>").set_value(result.split("|")[18]);
                    $find("<%= rtbAthCAQHPassword.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[18]);
                    $find("<%= rtbAthStatus.ClientID %>").set_value(result.split("|")[19]);
                    $find("<%= rtbAthStatus.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[19]);
                    $find("<%= rtbNotes.ClientID %>").set_value(result.split("|")[24]);
                    $find("<%= rtbNotes.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[24]);
                    var AthCAQHReattesDate = null;
                    var AthNxtReattestation = null;
                    if ((result.split("|")[20] != "") && (result.split("|")[20] != null))
                        AthCAQHReattesDate = new Date(result.split("|")[20]);
                    if ((result.split("|")[21] != "") && (result.split("|")[21] != null))
                        AthNxtReattestation = new Date(result.split("|")[21]);
                    $find("<%= rdpAthCAQHReattesDate.ClientID %>").set_selectedDate(AthCAQHReattesDate);
                    $find("<%= rdpAthNxtReattestation.ClientID %>").set_selectedDate(AthNxtReattestation);
                    if (AthCAQHReattesDate != null)
                        document.getElementById($find("<%= rdpAthCAQHReattesDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", $find("<%= rdpAthCAQHReattesDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"));
                    else
                        document.getElementById($find("<%= rdpAthCAQHReattesDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    if (AthNxtReattestation != null)
                        document.getElementById($find("<%= rdpAthNxtReattestation.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", $find("<%= rdpAthNxtReattestation.ClientID %>").get_selectedDate().format("MM-dd-yyyy"));
                    else
                        document.getElementById($find("<%= rdpAthNxtReattestation.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                     if (TermDate != null)
                        document.getElementById($find("<%= rdpTrainerTermDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", $find("<%= rdpTrainerTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"));
                    else
                        document.getElementById($find("<%= rdpTrainerTermDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    mode = "UPDATE";
                    ath_tra_id = result.split("|")[9];
                    grp_name = result.split("|")[10];
                    ath_tra_cred_info_id = result.split("|")[1];
                    wsOnboarding.GetNetwork("", result.split("|")[1], GetTrainerNetworkSuccess);
                }
                else {
                    $find("<%= rtbTitle.ClientID %>").set_value("");
                    $find("<%= rtbTitle.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbTrnSpecialty.ClientID %>").set_value("");
                    $find("<%= rtbTrnSpecialty.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rdpDateAdded.ClientID %>").set_selectedDate(null);
                    document.getElementById($find("<%= rdpDateAdded.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    $find("<%= rtbSoftCareDetailReport.ClientID %>").set_value("");
                    $find("<%= rtbSoftCareDetailReport.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                     $find("<%= rdpTrainerExpiryDate.ClientID %>").set_selectedDate(null);
                    document.getElementById($find("<%= rdpTrainerExpiryDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    $find("<%= rtbTrainerLicence.ClientID %>").set_value("");
                    $find("<%= rtbTrainerLicence.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbAthCAQHId.ClientID %>").set_value("");
                    $find("<%= rtbAthCAQHId.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbAthCAQHUsername.ClientID %>").set_value("");
                    $find("<%= rtbAthCAQHUsername.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbAthCAQHPassword.ClientID %>").set_value("");
                    $find("<%= rtbAthCAQHPassword.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbAthStatus.ClientID %>").set_value("");
                    $find("<%= rtbAthStatus.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbNotes.ClientID %>").set_value("");
                    $find("<%= rtbNotes.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rdpAthCAQHReattesDate.ClientID %>").set_selectedDate(null);
                    document.getElementById($find("<%= rdpAthCAQHReattesDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    $find("<%= rdpAthNxtReattestation.ClientID %>").set_selectedDate(null);
                    document.getElementById($find("<%= rdpAthNxtReattestation.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                     $find("<%= rdpTrainerTermDate.ClientID %>").set_selectedDate(null);
                    document.getElementById($find("<%= rdpTrainerTermDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    mode = "INSERT";
                    ath_tra_id = result.split("|")[9];
                    ath_tra_cred_info_id = "";
                    document.getElementById("<%= trTranetworkgrid.ClientID %>").style.display = "none";
                    BindEmptyTrainerCarrier();
                }
                removeCSSTrainer();
                document.getElementById("<%= hfHcCredInfoId.ClientID%>").value = result.split("|")[11];
                $find("<%= rtbAthSchoolContext.ClientID %>").set_value(result.split("|")[10]);
                $find("<%= rtbAthFacilityContext.ClientID %>").set_value(result.split("|")[13]);
                $find("<%= rtbLastName.ClientID %>").focus();
                $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
            }
        }

        function GetTrainerInfoFailure(result) {
            $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
            alert(result.get_message());
        }

        function ShowAthSaveCancelSuccess(result) {
            if (result.split("|")[0] == "SUCCESS") {
                if (result.split("|")[1] != "1") {
                    //ucOnboardAthTraInfo Controls
                    $find("<%= rtbLastName.ClientID %>")._textBoxElement.readOnly = true;
                    $find("<%= rtbFirstName.ClientID %>")._textBoxElement.readOnly = true;
                    $find("<%= rtbTitle.ClientID %>")._textBoxElement.readOnly = true;
                    $find("<%= rtbTrnSpecialty.ClientID %>")._textBoxElement.readOnly = true;
                    $find("<%= rtbNPI.ClientID %>")._textBoxElement.readOnly = true;
                    $find("<%= rdpDateAdded.ClientID %>").set_enabled(false);
                    $find("<%= rtbSoftCareDetailReport.ClientID %>")._textBoxElement.readOnly = true;
                    $find("<%= rdpTrainerExpiryDate.ClientID %>").set_enabled(false);
                    $find("<%= rtbTrainerLicence.ClientID %>")._textBoxElement.readOnly = true;
                    $find("<%= rtbNotes.ClientID %>")._textBoxElement.readOnly = true;
                    document.getElementById("<%= tdAthSaveCancel.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdAthOK.ClientID %>").style.display = "";
                }
            }
        }

        function ShowSaveCancelFailure(result) {
            alert(result.get_message());
        }

        function rcbTrainer_OnClientDropDownClosed(sender, args) {
            if (sender.get_value() == "") {
                $find("<%= rtbLastName.ClientID %>").set_value("");
                $find("<%= rtbFirstName.ClientID %>").set_value("");
                $find("<%= rtbNPI.ClientID %>").set_value("");
            }
        }

        function rcbTrainer_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_value() != "") {
                ath_tra_id = sender.get_value();
                $find("<%= rtbLastName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("last_name"));
                $find("<%= rtbFirstName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("first_name"));
                $find("<%= rtbNPI.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("npi_number"));
            }
        }

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function rcbTrainer_OnClientItemsRequesting(sender, args) {
            args.get_context()["grp_id"] = document.getElementById("<%= hfGrpId.ClientID %>").value;
            args.get_context()["hc_cred_info_id"] = document.getElementById("<%= hfHcCredInfoId.ClientID %>").value;
            args.get_context()["hfatheleticBilFlag"] = document.getElementById("<%= hfathBilFlag.ClientID %>").value;
        }

        function rcbTrainer_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
        }

   
        function rcbTrainerNetwork_OnClientItemsRequesting(sender, args) {
            args.get_context()["ath_tra_cred_info_id"] = ath_tra_cred_info_id;
             args.get_context()["prov_ath_context"] = "TRAINER";
         }

           function rgTrainerCarrier_OnGridCreated(sender, args) {
            var browserWinHeight = document.body.clientHeight;
            var rgTrainerCarrier = $find("<%= rgTrainerCarrier.ClientID %>");
            if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                //Non-IE                  
                browserWinHeight = window.innerHeight;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'                   
                browserWinHeight = document.documentElement.clientHeight;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                browserWinHeight = document.body.clientHeight;
            }
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decideHeight = 60;
            if (decideHeight > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
                rgTrainerCarrier.GridHeaderDiv.style.marginRight = "0px";
                rgTrainerCarrier.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
            else {
                scrollArea.style.height = decideHeight + "px";
                rgTrainerCarrier.GridHeaderDiv.style.marginRight = "17px";
                rgTrainerCarrier.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
        }

        function rgTrainerCarrier_OnRowDataBound(sender, args) {
            var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
            var imgTrainerNetworkucCredNotes = sender.get_masterTableView().getCellByColumnUniqueName(Row, "imgTrainerNetworkucCredNotes");
            if (args.get_dataItem().ath_notes_cnt != 'N')
                imgTrainerNetworkucCredNotes.style.backgroundColor = "#FFB6C1";
            else
                imgTrainerNetworkucCredNotes.style.backgroundColor = "";
        }

        function rgTrainerCarrier_OnCommand(sender, args) {
            args.set_cancel(true);
            if (args.get_commandName() == "Edit" || args.get_commandName() == "Delete") {
                var DateAdded = "";
                var rdpTrainerExpiryDate = "";
                var effDate = "", termdate = "";
                var rdpAthCAQHReattesDate = "";
                var rdpAthNxtReattestation = "";
                var rdpTrainerTermDate = "";
                if ($find("<%= rdpDateAdded.ClientID %>").get_selectedDate() != null)
                    DateAdded = $find("<%= rdpDateAdded.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpTrainerExpiryDate.ClientID %>").get_selectedDate() != null)
                    rdpTrainerExpiryDate = $find("<%= rdpTrainerExpiryDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpAthCAQHReattesDate.ClientID %>").get_selectedDate() != null)
                    rdpAthCAQHReattesDate = $find("<%= rdpAthCAQHReattesDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpAthNxtReattestation.ClientID %>").get_selectedDate() != null)
                    rdpAthNxtReattestation = $find("<%= rdpAthNxtReattestation.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                 if ($find("<%= rdpTrainerTermDate.ClientID %>").get_selectedDate() != null)
                    rdpTrainerTermDate = $find("<%= rdpTrainerTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if (
                        ($find("<%= rtbLastName.ClientID %>").get_value() != $find("<%= rtbLastName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbFirstName.ClientID %>").get_value() != $find("<%= rtbFirstName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbTitle.ClientID %>").get_value() != $find("<%= rtbTitle.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbTrnSpecialty.ClientID %>").get_value() != $find("<%= rtbTrnSpecialty.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbNPI.ClientID %>").get_value() != $find("<%= rtbNPI.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbSoftCareDetailReport.ClientID %>").get_value() != $find("<%= rtbSoftCareDetailReport.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (DateAdded != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpDateAdded_wrapper").getAttribute("OldValue")) ||
                        (rdpTrainerExpiryDate != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpTrainerExpiryDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbTrainerLicence.ClientID %>").get_value() != $find("<%= rtbTrainerLicence.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbAthCAQHId.ClientID %>").get_value() != $find("<%= rtbAthCAQHId.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbAthCAQHUsername.ClientID %>").get_value() != $find("<%= rtbAthCAQHUsername.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbAthCAQHPassword.ClientID %>").get_value() != $find("<%= rtbAthCAQHPassword.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbAthStatus.ClientID %>").get_value() != $find("<%= rtbAthStatus.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (rdpAthCAQHReattesDate != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpAthCAQHReattesDate_wrapper").getAttribute("OldValue")) ||
                    (rdpAthNxtReattestation != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpAthNxtReattestation_wrapper").getAttribute("OldValue")) ||
                     (rdpTrainerTermDate != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpTrainerTermDate_wrapper").getAttribute("OldValue")) ||
                     ($find("<%= rtbNotes.ClientID %>").get_value() != $find("<%= rtbNotes.ClientID %>")._textBoxElement.getAttribute("OldValue")) 
                 ) {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                    return false;
                }
                else {
                    if (args.get_commandName() == "Edit") {
                        TrainerControlsReadonly();
                        var effDate = "", termdate = "";
                        NetMode = "UPDATE";
                        document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.display = "";
                        document.getElementById("<%= trTranetworkgrid.ClientID %>").style.display = "none";
                        document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.backgroundColor = "#CCFF99";
                        TrainerSave = "N";
                        TrainernetworkCredId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["prov_carr_cred_info_id"];
                        $find("<%= rcbTrainerNetwork.ClientID %>").disable();
                        document.getElementById("<%= lblTrainernetwork.ClientID %>").innerHTML = "[ Edit Network: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_code") + " ]";
                        $find("<%= rcbTrainerNetwork.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_code"));
                        $find("<%= rcbTrainerNetwork.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_id"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("effective_date") != null)
                            effDate = new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("effective_date"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("term_date") != null)
                            termdate = new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("term_date"));
                        $find("<%= rdpTraEffectivedate.ClientID %>").set_selectedDate(effDate);
                        $find("<%= rdpTraNetTermDate.ClientID %>").set_selectedDate(termdate);
                        $find("<%= rtbTraNetworkStatus.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("network_status"))
                        document.getElementById("<%= hfTraCarrCredInfoId.ClientID %>").value = $find("<%= rgTrainerCarrier.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_cred_info_id");
                    }
                    if (args.get_commandName() == "Delete") {
                        sender.get_masterTableView().clearSelectedItems();
                        sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].set_selected(true);
                        if (confirm("Are you sure you want to delete Network-" + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_code") + "?")) {
                            $find('<%= ralpAthTraInfo.ClientID %>').show('<%= tblAthTraInfo.ClientID %>');
                            NetMode = "DELETE";
                            TrainerSave = "N";
                            TrainernetworkCredId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["prov_carr_cred_info_id"];
                            wsOnboarding.SaveNetworkInfo(NetMode, TrainernetworkCredId, "", "", "", "", "", "", SaveTraNetworkInfoSuccess, SaveTraNetworkInfoFailure);
                        }
                    }
                }
            }
            return false;
        }


            function SaveTraNetworkInfoSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    alert("Saved Successfully");
                    document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.display = "none";
                    document.getElementById("<%= trTranetworkgrid.ClientID %>").style.display = "";
                    TrainerControlsReadonly();
                    TrainerSave = "Y";
                    document.getElementById("<%= hfTraCarrCredInfoId.ClientID %>").value = result.split("|")[1];
                    document.getElementById("<%= hfAthTraCredInfoId.ClientID %>").value = ath_tra_cred_info_id;
                    wsOnboarding.GetNetwork("", ath_tra_cred_info_id, GetTrainerNetworkSuccess);
                    $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
                }
                else {
                    $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
                    alert(result.split("|")[1]);
                }
            }

            function SaveTraNetworkInfoFailure(result) {
                $find('<%= ralpAthTraInfo.ClientID %>').hide('<%= tblAthTraInfo.ClientID %>');
                alert(result.get_message());
            }
        

        function imgAddTraNetwork_OnClientClick(sender) {
            var DateAdded = "";
            var rdpTrainerExpiryDate = "";
            var rdpAthCAQHReattesDate = "";
            var rdpAthNxtReattestation = "";
            var rdpTrainerTermDate = "";
            if ($find("<%= rdpDateAdded.ClientID %>").get_selectedDate() != null)
                DateAdded = $find("<%= rdpDateAdded.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpTrainerExpiryDate.ClientID %>").get_selectedDate() != null)
                rdpTrainerExpiryDate = $find("<%= rdpTrainerExpiryDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpAthCAQHReattesDate.ClientID %>").get_selectedDate() != null)
                rdpAthCAQHReattesDate = $find("<%= rdpAthCAQHReattesDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpAthNxtReattestation.ClientID %>").get_selectedDate() != null)
                rdpAthNxtReattestation = $find("<%= rdpAthNxtReattestation.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpTrainerTermDate.ClientID %>").get_selectedDate() != null)
                rdpTrainerTermDate = $find("<%= rdpTrainerTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if (
                        ($find("<%= rtbLastName.ClientID %>").get_value() != $find("<%= rtbLastName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbFirstName.ClientID %>").get_value() != $find("<%= rtbFirstName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbTitle.ClientID %>").get_value() != $find("<%= rtbTitle.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbTrnSpecialty.ClientID %>").get_value() != $find("<%= rtbTrnSpecialty.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbNPI.ClientID %>").get_value() != $find("<%= rtbNPI.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbSoftCareDetailReport.ClientID %>").get_value() != $find("<%= rtbSoftCareDetailReport.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (DateAdded != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpDateAdded_wrapper").getAttribute("OldValue")) ||
                        (rdpTrainerExpiryDate != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpTrainerExpiryDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbTrainerLicence.ClientID %>").get_value() != $find("<%= rtbTrainerLicence.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbAthCAQHId.ClientID %>").get_value() != $find("<%= rtbAthCAQHId.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbAthCAQHUsername.ClientID %>").get_value() != $find("<%= rtbAthCAQHUsername.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbAthCAQHPassword.ClientID %>").get_value() != $find("<%= rtbAthCAQHPassword.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbAthStatus.ClientID %>").get_value() != $find("<%= rtbAthStatus.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (rdpAthCAQHReattesDate != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpAthCAQHReattesDate_wrapper").getAttribute("OldValue")) ||
                        (rdpAthNxtReattestation != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpAthNxtReattestation_wrapper").getAttribute("OldValue")) ||
                        (rdpTrainerTermDate != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpTrainerTermDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbNotes.ClientID %>").get_value() != $find("<%= rtbNotes.ClientID %>")._textBoxElement.getAttribute("OldValue"))
                 ) {
                alert("Please save or cancel the changes");
                return false;
            }
            else {
                 clearTrainerNetworkControls();
                TrainerSave = "N";
                return false;
            }
        }

        function TrainerControlsReadonly() {
            $find("<%= rtbLastName.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbFirstName.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbTitle.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbTrnSpecialty.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbNPI.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbSoftCareDetailReport.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rdpDateAdded.ClientID %>").set_enabled(false);
            $find("<%= rdpTrainerExpiryDate.ClientID %>").set_enabled(false);
            $find("<%= rtbTrainerLicence.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbAthCAQHId.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbAthCAQHUsername.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbAthCAQHPassword.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbAthStatus.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rdpAthCAQHReattesDate.ClientID %>").set_enabled(false);
            $find("<%= rdpAthNxtReattestation.ClientID %>").set_enabled(false);
            $find("<%= rdpTrainerTermDate.ClientID %>").set_enabled(false);
            $find("<%= rtbNotes.ClientID %>")._textBoxElement.readOnly = true;
        }

        function TrainerControlsReadonlyFalse() {
            $find("<%= rtbLastName.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbFirstName.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbTitle.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbTrnSpecialty.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbNPI.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbSoftCareDetailReport.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rdpDateAdded.ClientID %>").set_enabled(true);
            $find("<%= rdpTrainerExpiryDate.ClientID %>").set_enabled(true);
            $find("<%= rtbTrainerLicence.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbAthCAQHId.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbAthCAQHUsername.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbAthCAQHPassword.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbAthStatus.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rdpAthCAQHReattesDate.ClientID %>").set_enabled(true);
            $find("<%= rdpAthNxtReattestation.ClientID %>").set_enabled(true);
            $find("<%= rdpTrainerTermDate.ClientID %>").set_enabled(true);
            $find("<%= rtbNotes.ClientID %>")._textBoxElement.readOnly = false;
         }

         function imgucTraCredNotes_OnClientClick(sender) {
             var rowindex = sender.parentNode.parentNode.rowIndex;
             $find("<%= rgTrainerCarrier.ClientID %>").get_masterTableView().selectItem(rowindex - 1);
             var wf_carr_name = $find("<%= rgTrainerCarrier.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_name");
             var trainer_name = $find("<%= rtbFirstName.ClientID %>").get_value() + " " + $find("<%= rtbLastName.ClientID %>").get_value();
             $find("ucOnboardCredNotes_rwucNotes_C_rtbNetwork").set_value(wf_carr_name);
             $find("ucOnboardCredNotes_rwucNotes_C_rtbTrainer").set_value(trainer_name);
             $find("ucOnboardCredNotes_rwucNotes").set_title("Manage Notes");
             $find("ucOnboardCredNotes_rwucNotes_C_rtbucCredSchool").set_value(grp_name);
             $find("ucOnboardCredNotes_rwucNotes_C_rtbucFacility").set_value($find("<%= rtbAthFacilityContext.ClientID %>").get_value());
             document.getElementById("<%= hfTraCarrCredInfoId.ClientID %>").value = $find("<%= rgTrainerCarrier.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_cred_info_id");
             $find("ucOnboardCredNotes_rwucNotes").show();
             BindUCCredNotes("TRAINER", $find("<%= rgTrainerCarrier.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_carr_cred_info_id"), ActiveFlag);
             return false;
        }

         function clearTrainerNetworkControls() {
            providerControlsReadonly();
            document.getElementById("<%= trTranetworkgrid.ClientID %>").style.display = "none";
            document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.display = "";
            document.getElementById("<%= trTrainerNetworkControls.ClientID %>").style.backgroundColor = "#CCFF99";
            document.getElementById("<%= lblTrainernetwork.ClientID %>").innerHTML = "[ Add Network ]";
            networkCredId = "";
            $find("<%= rcbTrainerNetwork.ClientID  %>").get_inputDomElement().focus();
            $find("<%= rcbTrainerNetwork.ClientID  %>").enable();
            $find("<%= rcbTrainerNetwork.ClientID  %>").set_text("");
            $find("<%= rcbTrainerNetwork.ClientID  %>").set_value("");
            $find("<%= rcbTrainerNetwork.ClientID %>").clearSelection();
            $find("<%= rcbTrainerNetwork.ClientID %>").get_items().clear();            
            $find("<%= rtbTraNetworkStatus.ClientID  %>").set_value("");
            $find("<%= rdpTraEffectivedate.ClientID %>").set_selectedDate("");
            $find("<%= rdpTraNetTermDate.ClientID %>").set_selectedDate("");
            TrainerSave = "N";
            NetMode = "INSERT";
        }

        function imgucTrainerRefresh_OnClientClick(sender) {
            var DateAdded = "";
            var rdpTrainerExpiryDate = "";
            if ($find("<%= rdpDateAdded.ClientID %>").get_selectedDate() != null)
                DateAdded = $find("<%= rdpDateAdded.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpTrainerExpiryDate.ClientID %>").get_selectedDate() != null)
                rdpTrainerExpiryDate = $find("<%= rdpTrainerExpiryDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpTrainerTermDate.ClientID %>").get_selectedDate() != null)
                rdpTrainerTermDate = $find("<%= rdpTrainerTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if (
                        ($find("<%= rtbLastName.ClientID %>").get_value() != $find("<%= rtbLastName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbFirstName.ClientID %>").get_value() != $find("<%= rtbFirstName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbTitle.ClientID %>").get_value() != $find("<%= rtbTitle.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbTrnSpecialty.ClientID %>").get_value() != $find("<%= rtbTrnSpecialty.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbNPI.ClientID %>").get_value() != $find("<%= rtbNPI.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbSoftCareDetailReport.ClientID %>").get_value() != $find("<%= rtbSoftCareDetailReport.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (DateAdded != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpDateAdded_wrapper").getAttribute("OldValue")) ||
                        (rdpTrainerExpiryDate != document.getElementById("ucOnboardAthTraInfo_rwAthTraInfo_C_rdpTrainerExpiryDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbTrainerLicence.ClientID %>").get_value() != $find("<%= rtbTrainerLicence.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rdpTrainerTermDate.ClientID %>").get_value() != $find("<%= rdpTrainerTermDate.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbNotes.ClientID %>").get_value() != $find("<%= rtbNotes.ClientID %>")._textBoxElement.getAttribute("OldValue"))
                 ) {
                alert("Please save or cancel the changes");
                return false;
            }
            else {
                $find('<%= ralpAthTraInfo.ClientID %>').show('<%= tblAthTraInfo.ClientID %>');
                wsOnboarding.GetNetwork("", ath_tra_cred_info_id, GetTrainerNetworkSuccess);                
                return false;
            }
        }

    </script>
</telerik:RadScriptBlock>
