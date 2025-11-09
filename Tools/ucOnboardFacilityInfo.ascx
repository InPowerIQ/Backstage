<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucOnboardFacilityInfo.ascx.vb"
    Inherits="Tools_ucOnboardFacilityInfo" %>
<table>
    <tr>
        <td>
            <telerik:RadWindow ID="rwFacilityInfo" runat="server" Modal="true" CenterIfModal="true"
                VisibleStatusbar="false" DestroyOnClose="true" Width="1140px" EnableShadow="true"
                Opacity="100" Behaviors="Close" KeepInScreenBounds="true" Title="Onboard Information"
                OnClientBeforeClose="rwFacilityInfo_OnClientBeforeClose" OnClientShow ="rwFacilityInfo_OnClientShow">
                <ContentTemplate>
                    <table id="tblFacilityInfo" runat="server" width="100%">
                        <tr id="trFacilityControls" runat="server">
                            <td>
                                <table>
                                    <tr style="height: 30px;">
                                        <td valign="top">
                                            <asp:Label ID="lblFacility" runat="server" Text="Facility Name: "></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 320px;">
                                            <telerik:RadComboBox ID="rcbHealthCenter" runat="server" DataTextField="amd_facility_code"
                                                EnableLoadOnDemand="true" AutoPostBack="false" HighlightTemplatedItems="true"
                                                DataValueField="hc_id" AppendDataBoundItems="true" Width="300px" DropDownWidth="310px" 
                                                OnClientItemsRequesting ="rcbHealthCenter_OnClientItemsRequesting" OnClientDropDownOpening ="rcbHealthCenter_OnClientDropDownOpening"
                                                EmptyMessage="Select" TabIndex="101" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" 
                                                OnClientSelectedIndexChanged ="rcbHealthCenter_OnClientSelectedIndexChanged" OnClientDropDownClosed ="rcbHealthCenter_OnClientDropDownClosed"
                                                style="display:none;">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 70px;">
                                                                <asp:Label ID="lblHCCode" runat="server" Text="Code">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblEHCName" runat="server" Text="Name">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                            <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 70px;">
                                                                            #= Text #  
                                                                        </td>
                                                                        <td align="left" >
                                                                                #= Attributes.hc_name #      
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsOnboarding.asmx" Method="GetHeathCenter">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblMandFacility" runat="server" Text="*" ForeColor="Red" />
                                               <asp:RequiredFieldValidator ID="rfvFacility" runat="server" ControlToValidate="rcbHealthCenter"
                                                    Font-Size="8pt" Font-Names="Verdana" Display="Dynamic" ErrorMessage="<br/>Please select Facility"
                                                    ValidationGroup="vgFacilityInfo" ForeColor="Red">
                                               </asp:RequiredFieldValidator>
                                            <telerik:RadTextBox ID="rtbHealthCenter" runat="server" Width="300px" ReadOnly="true"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rtbHealthCenter_onkeydown(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" style="width: 100px;">
                                            <asp:Label ID="lblDbaName" runat="server" Text="DBA Name: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbDbaName" runat="server" Width="535px" TabIndex="102" MaxLength="200"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rtbDbaName_onkeydown(this, event);">
                                            <ClientEvents OnValueChanged="FacilityTextValue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblDbaNameMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            </br>
                                            <asp:RequiredFieldValidator ID="rfvDbaName" runat="server" Display="Dynamic" ValidationGroup="vgFacilityInfo"
                                                ControlToValidate="rtbDbaName" ErrorMessage="Please enter DBA Name" ForeColor="Red">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr style="height: 30px;">
                                        <td valign="top">
                                            <asp:Label ID="lblGrpNPI" runat="server" Text="Group NPI: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbGrpNPI" runat="server" Width="130px" TabIndex="103" MaxLength="10"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rtbGrpNPI_onkeydown(this, event);">
                                            <ClientEvents OnValueChanged="FacilityTextValue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblTin" runat="server" Text="TIN:"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbTin" runat="server" Width="130px" TabIndex="104" MaxLength="10"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rtbTin_onkeydown(this, event);">
                                            <ClientEvents OnValueChanged="FacilityTextValue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblTxGrpRecord" runat="server" Text="BCBS TX Group Record: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbTxnGrpRecord" runat="server" Width="300px" TabIndex="105"
                                                MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rtbTxnGrpRecord_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="FacilityTextValue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblCounty" runat="server" Text="County: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbCounty" runat="server" Width="545px" TabIndex="106" MaxLength="60"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rtbCounty_onkeydown(this, event);">
                                            <ClientEvents OnValueChanged="FacilityTextValue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 110px">
                                            <asp:Label ID="lblPracLocation" runat="server" Text="Practice Location: "></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 325px;">
                                            <telerik:RadTextBox ID="rtbPracLocation" runat="server" Width="300px" TextMode="MultiLine"
                                                MaxLength="225" TabIndex="107" Height="60px" onkeydown="rtbPracLocation_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="FacilityTextValue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblRemitAddress" runat="server" Text="Remit Address: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbRemitAddress" runat="server" Width="545px" TextMode="MultiLine"
                                                TabIndex="108" Height="60px" MaxLength="4000" onkeydown="rtbRemitAddress_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="FacilityTextValue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td colspan="4">
                                            <table>
                                                <tr>
                                                    <td>
                                                        <fieldset class="fieldsetborder">
                                                            <legend>
                                                                <asp:Label ID="lblCAQH" runat="server" Text="[ CAQH - Enrollhub Info ]"></asp:Label>
                                                            </legend>
                                                            <table>
                                                                <tr>
                                                                    <td valign="top" style="width: 70px;">
                                                                        <asp:Label ID="lblEnrollhubUsername" runat="server" Text="Username: "></asp:Label>
                                                                    </td>
                                                                    <td valign="top" style="width: 340px">
                                                                        <telerik:RadTextBox ID="rtbEnrollhubUsername" runat="server" Width="300px" TabIndex="109"
                                                                            MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rtbEnrollhubUsername_onkeydown(this, event);">
                                                                            <ClientEvents OnValueChanged="FacilityTextValue_OnValueChanged" />
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                    <td valign="top" style="width: 70px">
                                                                        <asp:Label ID="lblEnrollhubPassword" runat="server" Text="Password: "></asp:Label>
                                                                    </td>
                                                                    <td valign="top">
                                                                        <telerik:RadTextBox ID="rtbEnrollhubPassword" runat="server" Width="340px" TabIndex="110"
                                                                            MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rtbEnrollhubPassword_onkeydown(this, event);">
                                                                            <ClientEvents OnValueChanged="FacilityTextValue_OnValueChanged" />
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
                                </table>
                            </td>
                        </tr>
                        <tr id="trEFTControls" runat="server" style="border-top:2px; border-color:Black;">
                            <td>                                
                                <fieldset class="fieldsetborder">
                                    <legend>
                                        <asp:Label ID="lblPayer" runat="server" Text="[ Add Payer ]"></asp:Label>
                                    </legend>
                                    <table>
                                        <tr>
                                            <td valign="top" colspan="2">
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 90px;">
                                                            <asp:Label ID="lblPyrName" runat="server" Text="Payer Name: "></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 195px;" >
                                                            <telerik:RadComboBox ID="rcbCarrier" runat="server" AppendDataBoundItems="true" EmptyMessage="Select"
                                                                Width="180px" DropDownWidth="400px" TabIndex="200" AutoPostBack="false" EnableLoadOnDemand="true"
                                                                DataValueField="wf_carr_id" DataTextField="wf_carr_code" EnableTextSelection="true" OnClientDropDownClosed="rcbCarrier_OnClientDropDownClosed" 
                                                                OnClientSelectedIndexChanged="rcbCarrier_OnClientSelectedIndexChanged" OnClientDropDownOpening ="rcbCarrier_OnClientDropDownOpening"
                                                                MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" OnClientItemsRequesting ="rcbCarrier_OnClientItemsRequesting"
                                                                onkeydown="rcbCarrier_onkeydown(this,event);">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td align="left" style="width: 150px;">
                                                                                <asp:Label ID="lblcarrcode" runat="server" Text="Code">
                                                                                </asp:Label>
                                                                            </td>
                                                                                <td align="left" style="width: 200px;">
                                                                                    <asp:Label ID="lblCarrName" runat="server" Text="Name">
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
                                                                            <WebServiceSettings Path="../wsOnboarding.asmx" Method="GetCarrier">
                                                                            </WebServiceSettings>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblReqCarr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        </br>
                                                                        <asp:RequiredFieldValidator ID="rfvPayer" runat="server" Display="Dynamic" ValidationGroup="vgPayerInfo"
                                                                            ControlToValidate="rcbCarrier" ErrorMessage="Please select Payer Name" ForeColor="Red">
                                                                        </asp:RequiredFieldValidator>
                                                                    </td>
                                                        <td valign="top" style="width: 150px;">
                                                            <telerik:RadTextBox id="rtbPayerDesc" runat ="server" ReadOnly="true" Width="140px"></telerik:RadTextBox>
                                                        </td>  
                                                        <td valign="top" style="width: 150px;">                                                                        
                                                             <asp:Label ID="lblRemmAppdate" runat="server" Text="Remittance Applied Date: "></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 140px;">
                                                            <telerik:RadDatePicker ID="rdpRemAppDate" runat="server" Width="130px" SkinID="clsPreAuthrtbFont"
                                                                DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput ID="diRemAppDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex ="201" onkeydown="rdpRemAppDate_onkeydown(this,event);">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                        </td>
                                                        <td valign="top" style="width: 180px;">
                                                            <asp:Label ID="lblRemAuthDate" runat="server" Text="Remittance Authorized Date: "></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadDatePicker ID="rdpAuthorizedDate" runat="server" Width="130px" SkinID="clsPreAuthrtbFont"
                                                                DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput ID="diAuthorizedDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex ="202" onkeydown="rdpAuthorizedDate_onkeydown(this,event);">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                        </td>
                                                     </tr>
                                                  </table>                                                                                
                                               </td>                                                      
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                            <fieldset class ="fieldsetborder">
                                                                <legend>
                                                                    <asp:Label ID="lblClaims" runat ="server" Text ="[ Claims ]"></asp:Label>
                                                                </legend>
                                                                <table>
                                                                    <tr>
                                                                        <td valign="top" style="width: 90px;">
                                                                            <asp:Label ID="lblClaimsAppliedDate" runat="server" Text="Applied Date: "></asp:Label>
                                                                        </td>
                                                                        <td valign="top">
                                                                            <telerik:RadDatePicker ID="rdpClaimsAppliedDate" runat="server" Width="105px" SkinID="clsPreAuthrtbFont"
                                                                                DateInput-DateFormat="MM-dd-yyyy">
                                                                                <DateInput ID="diClaimsAppliedDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex ="203" onkeydown="rdpClaimsAppliedDate_onkeydown(this,event);">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                        </td>
                                                                        <td valign="top" style="width: 110px;">
                                                                            <asp:Label ID="lblClaimsAuthDate" runat="server" Text="Authorized Date: "></asp:Label>
                                                                        </td>
                                                                        <td valign="top">
                                                                            <telerik:RadDatePicker ID="rdpClaimsAuthorizedDate" runat="server" Width="105px"
                                                                                SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy">
                                                                                <DateInput ID="diClaimsAuthorizedDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex ="204" onkeydown="rdpClaimsAuthorizedDate_onkeydown(this,event);">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                        </td> 
                                                                    </tr>
                                                                </table>
                                                           </fieldset>
                                                       </td>
                                            <td valign="top">
                                                        <fieldset class="fieldsetborder">
                                                            <legend>
                                                                <asp:Label ID="lblEFT" runat ="server" Text ="[ EFT ]"></asp:Label>
                                                            </legend>
                                                            <table>
                                                                <tr>
                                                                    <td valign="top" style="width: 90px;">
                                                                        <asp:Label ID="lblEFTApplDate" runat="server" Text="Applied Date: "></asp:Label>
                                                                    </td>
                                                                    <td valign="top">
                                                                        <telerik:RadDatePicker ID="rdpEFTAppDate" runat="server" Width="105px" SkinID="clsPreAuthrtbFont"
                                                                            DateInput-DateFormat="MM-dd-yyyy">
                                                                            <DateInput ID="diEFTAppDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex ="205" onkeydown="rdpEFTAppDate_onkeydown(this,event);">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                    </td>
                                                                    <td valign="top" style="width: 110px;">
                                                                        <asp:Label ID="lblEFTAuthDate" runat="server" Text="Authorized Date: "></asp:Label>
                                                                    </td>
                                                                    <td valign="top">
                                                                        <telerik:RadDatePicker ID="rdpEFTAuthDate" runat="server" Width="105px" SkinID="clsPreAuthrtbFont"
                                                                            DateInput-DateFormat="MM-dd-yyyy">
                                                                            <DateInput ID="diEFTAuthDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex ="206" onkeydown="rdpEFTAuthDate_onkeydown(this,event);">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                    </td>
                                                                    <td valign="top" style="width: 90px;">
                                                                        <asp:Label ID="lblDeniedDate" runat="server" Text="Denied Date: "></asp:Label>
                                                                    </td>
                                                                    <td valign="top">
                                                                        <telerik:RadDatePicker ID="rdpDeniedDate" runat="server" Width="105px" SkinID="clsPreAuthrtbFont"
                                                                            DateInput-DateFormat="MM-dd-yyyy">
                                                                            <DateInput ID="diDeniedDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex ="207" onkeydown="rdpDeniedDate_onkeydown(this,event);">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </fieldset>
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
                                        <td style="float: right;" id="tdSaveCancel" runat="server">
                                            <telerik:RadButton ID="rbFacilitySave" runat="server" Text="Save" AutoPostBack="false" TabIndex ="208"
                                                OnClientClicking="rbFacilitySave_OnClientClicking" OnClientClicked="rbFacilitySave_OnClientClicked" onkeydown="rbFacilitySave_onkeydown(this,event);">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbFacilityCancel" runat="server" Text="Cancel" AutoPostBack="false" TabIndex ="209"
                                                OnClientClicked="rbFacilityCancel_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td id="tdOK" runat="server" style="display: none;">
                                            <telerik:RadButton ID="rbFacilityOk" runat="server" Text="OK" AutoPostBack="false" OnClientClicked="rbFacilityOk_OnClientClicked" TabIndex ="210">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr id="trEFTgrid" runat="server">
                            <td>
                                <table width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgFacilityPayerInfo" runat="server" GridLines="None" AllowFilteringByColumn="false"
                                                AllowSorting="false">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                    <ClientEvents OnGridCreated="rgFacilityPayerInfo_OnGridCreated" OnCommand="rgFacilityPayerInfo_OnCommand" OnRowDataBound="rgFacilityPayerInfo_OnRowDataBound"/>
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" TableLayout="Fixed"
                                                    AllowMultiColumnSorting="false" ClientDataKeyNames="hc_payer_cred_info_id,remittance_applied_date,remittance_authorized_date,claims_applied_date,
                                                        claims_authorized_date,eft_applied_date,eft_authorized_date,denied_date,wf_carr_name,wf_carr_code,wf_carr_id">
                                                    <CommandItemTemplate>
                                                        <table id="tblFacilityPayerInfo" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px" valign="top">
                                                                    <asp:ImageButton ID="imgAddPayer" runat="server" ToolTip="Add Payer" ImageUrl="~/Picture/AddRecord.gif"
                                                                        OnClientClick="return imgAddPayer_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap" valign="top">
                                                                    <asp:LinkButton ID="lnkAddPayer" runat="server" Text="Add Payer" OnClientClick="return imgAddPayer_OnClientClick(this);"></asp:LinkButton>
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
                                                        <telerik:GridBoundColumn DataField="wf_carr_name" FilterControlAltText="Filter wf_carr_name  column"
                                                            AllowSorting="false" HeaderText="Payer Name" SortExpression="wf_carr_name" UniqueName="wf_carr_name"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowFiltering="false">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="remittance_applied_date" FilterControlAltText="Filter remittance_applied_date  column"
                                                            AllowSorting="false" HeaderText="Remittance</br> Applied Date" SortExpression="remittance_applied_date"
                                                            UniqueName="remittance_applied_date" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                                            AllowFiltering="false">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="remittance_authorized_date" FilterControlAltText="Filter remittance_authorized_date  column"
                                                            AllowSorting="false" HeaderText="Remittance</br> Authorized Date" SortExpression="remittance_authorized_date"
                                                            UniqueName="remittance_authorized_date" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                                            AllowFiltering="false">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="claims_applied_date" FilterControlAltText="Filter claims_applied_date  column"
                                                            AllowSorting="false" HeaderText="Claims</br> Applied Date" SortExpression="claims_applied_date"
                                                            UniqueName="claims_applied_date" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                                            AllowFiltering="false">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="claims_authorized_date" FilterControlAltText="Filter claims_authorized_date  column"
                                                            AllowSorting="false" HeaderText="Claims</br> Authorized Date" SortExpression="claims_authorized_date"
                                                            UniqueName="claims_authorized_date" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                                            AllowFiltering="false">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="eft_applied_date" FilterControlAltText="Filter eft_applied_date  column"
                                                            AllowSorting="false" HeaderText="EFT</br> Applied Date" SortExpression="eft_applied_date"
                                                            UniqueName="eft_applied_date" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                                            AllowFiltering="false">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="eft_authorized_date" FilterControlAltText="Filter eft_authorized_date  column"
                                                            AllowSorting="false" HeaderText="EFT</br> Authorized Date" SortExpression="eft_authorized_date"
                                                            UniqueName="eft_authorized_date" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                                            AllowFiltering="false">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="denied_date" FilterControlAltText="Filter denied_date  column"
                                                            AllowSorting="false" HeaderText="Denied Date" SortExpression="denied_date" UniqueName="denied_date"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowFiltering="false">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="true" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                            UniqueName="DeletePayer">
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
        <asp:HiddenField ID="hfFacilityId" runat ="server" /> 
        <asp:HiddenField ID="hfGroupId" runat ="server" /> 
        <asp:HiddenField ID="hfHcPayerCredInfoId" runat ="server" />
        <asp:HiddenField ID="hfContext" runat ="server" />
        <asp:HiddenField ID="hfHCCredInfoId" runat ="server" />
    </tr>
</table>
<telerik:RadAjaxLoadingPanel ID="ralpFaclilityInfo" runat ="server" >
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
        var hc_cred_info_id = "";
        var hc_id = "";
        var facilitySave = "Y";
        var payerMode = "";
        var payerCredInfoId = "";
        var clickedOk = "N";             

        function rbFacilityOk_OnClientClicked(sender, args) {
            clickedOk = "Y";
            $find("<%= rwFacilityInfo.ClientID %>").close();
        }

        function rbFacilitySave_OnClientClicking(sender, args) {
            if (facilitySave == "Y") {
                var rfvDbaName = document.getElementById($find("<%= rtbDbaName.ClientID%>").get_id().replace("rtbDbaName", "rfvDbaName"));
                ValidatorEnable(rfvDbaName, true);
                if ($find("<%= rtbDbaName.ClientID%>").get_value() == "") {
                    ValidatorEnable(rfvDbaName, true);
                    args.set_cancel(true);
                }
                if (hc_id == "") {
                    var rfvFacility = document.getElementById($find("<%= rcbHealthCenter.ClientID%>").get_id().replace("rcbHealthCenter", "rfvFacility"));
                    ValidatorEnable(rfvFacility, true);
                    args.set_cancel(true);
                }
            }
            else {
                var rfvPayer = document.getElementById($find("<%= rcbCarrier.ClientID%>").get_id().replace("rcbCarrier", "rfvPayer"));
                ValidatorEnable(rfvPayer, true);
                if ($find("<%= rcbCarrier.ClientID%>").get_value() == "") {
                    ValidatorEnable(rfvPayer, true);
                    args.set_cancel(true);
                }
            }
        }

        function rbFacilitySave_OnClientClicked(sender, args) {            
            if (facilitySave == "Y") {
                $find('<%= ralpFaclilityInfo.ClientID %>').show('<%= tblFacilityInfo.ClientID %>');
                if (hc_id == "")
                    hc_id = $find("<%= rcbHealthCenter.ClientID %>").get_value();
                document.getElementById("<%= hfFacilityId.ClientID %>").value = hc_id;
                wsOnboarding.SaveFacilityInfo(mode, hc_cred_info_id, hc_id, $find("<%= rtbDbaName.ClientID %>").get_value(), $find("<%= rtbEnrollhubUsername.ClientID %>").get_value(),
                                        $find("<%= rtbEnrollhubPassword.ClientID %>").get_value(), $find("<%= rtbGrpNPI.ClientID %>").get_value(),
                                        $find("<%= rtbTin.ClientID %>").get_value(), $find("<%= rtbTxnGrpRecord.ClientID %>").get_value(),
                                        $find("<%= rtbCounty.ClientID %>").get_value(), $find("<%= rtbPracLocation.ClientID %>").get_value(), $find("<%= rtbRemitAddress.ClientID %>").get_value(), 
                                        SaveFacilityInfoSuccess, SaveFacilityInfoFailure);
            }
            else {
                var RemmAppdate = "", RemAuthDate = "", ClaimsAppliedDate = "", ClaimsAuthDate = "", EFTApplDate = "", EFTAuthDate = "", DeniedDate = "";

                if ($find("<%= rdpRemAppDate.ClientID %>").get_selectedDate() != null)
                    RemmAppdate = $find("<%= rdpRemAppDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpAuthorizedDate.ClientID %>").get_selectedDate() != null)
                    RemAuthDate = $find("<%= rdpAuthorizedDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpClaimsAppliedDate.ClientID %>").get_selectedDate() != null)
                    ClaimsAppliedDate = $find("<%= rdpClaimsAppliedDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpClaimsAuthorizedDate.ClientID %>").get_selectedDate() != null)
                    ClaimsAuthDate = $find("<%= rdpClaimsAuthorizedDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpEFTAppDate.ClientID %>").get_selectedDate() != null)
                    EFTApplDate = $find("<%= rdpEFTAppDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpEFTAuthDate.ClientID %>").get_selectedDate() != null)
                    EFTAuthDate = $find("<%= rdpEFTAuthDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpDeniedDate.ClientID %>").get_selectedDate() != null)
                    DeniedDate = $find("<%= rdpDeniedDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if (payerMode == "INSERT")
                    payerCredInfoId = "";
                $find('<%= ralpFaclilityInfo.ClientID %>').show('<%= tblFacilityInfo.ClientID %>');                
                wsOnboarding.SavePayerInfo(payerMode, payerCredInfoId, hc_cred_info_id, $find("<%= rcbCarrier.ClientID %>").get_value(),
                                    RemmAppdate, RemAuthDate, ClaimsAppliedDate, ClaimsAuthDate, EFTApplDate, EFTAuthDate, DeniedDate, SavePayerInfoSuccess, SavePayerInfoFailure);
            }
        }

        function SavePayerInfoSuccess(result) {            
            if (result.split("|")[0] == "SUCCESS") {
                alert("Saved Successfully");
                document.getElementById("<%= trEFTgrid.ClientID %>").style.display = "";
                document.getElementById("<%= trEFTControls.ClientID %>").style.display = "none";
                facilityControlsReadonlyFalse();
                facilitySave = "Y";
                document.getElementById("<%= hfHcPayerCredInfoId.ClientID %>").value = result.split("|")[1];
                document.getElementById("<%= hfHCCredInfoId.ClientID %>").value = hc_cred_info_id;
                wsOnboarding.GetPayer(hc_cred_info_id, GetPayerSuccess);
                $find('<%= ralpFaclilityInfo.ClientID %>').hide('<%= tblFacilityInfo.ClientID %>');
            }
            else {
                $find('<%= ralpFaclilityInfo.ClientID %>').hide('<%= tblFacilityInfo.ClientID %>');
                alert(result.split("|")[1]);
            }
        }

        function SavePayerInfoFailure(result) {
            $find('<%= ralpFaclilityInfo.ClientID %>').hide('<%= tblFacilityInfo.ClientID %>');
            alert(result.get_message());
        }

        function SaveFacilityInfoSuccess(result) {            
            if (result.split("|")[0] == "SUCCESS") {
                alert("Saved Successfully");
                removeCSSfortextbox();
                $find("<%= rtbHealthCenter.ClientID %>").set_value($find("<%= rtbDbaName.ClientID %>").get_value());
                $find("<%= rtbHealthCenter.ClientID %>")._textBoxElement.readOnly = true;
                $find("<%= rcbHealthCenter.ClientID %>").get_element().style.display = "none";
                document.getElementById("<%= lblMandFacility.ClientID %>").style.display = "none";
                wsOnboarding.GetFacilityInfo(document.getElementById("<%= hfFacilityId.ClientID %>").value, GetFacilityInfoSuccess);
                document.getElementById("<%= trEFTControls.ClientID %>").style.display = "none";
                document.getElementById("<%= trEFTgrid.ClientID %>").style.display = "";
                $find('<%= ralpFaclilityInfo.ClientID %>').hide('<%= tblFacilityInfo.ClientID %>');
                document.getElementById("<%= hfHCCredInfoId.ClientID %>").value = result.split("|")[1];
            }
            else {
                $find('<%= ralpFaclilityInfo.ClientID %>').hide('<%= tblFacilityInfo.ClientID %>');
                alert(result.split("|")[1]);
            }            
        }

        function SaveFacilityInfoFailure(result) {
            $find('<%= ralpFaclilityInfo.ClientID %>').hide('<%= tblFacilityInfo.ClientID %>');
            alert(result.get_message());
        }

        function rbFacilityCancel_OnClientClicked(sender, args) {            
            if (facilitySave == "Y") {
                if (document.getElementById("<%= hfFacilityId.ClientID %>").value != "") {
                    $find('<%= ralpFaclilityInfo.ClientID %>').show('<%= tblFacilityInfo.ClientID %>');
                    wsOnboarding.GetFacilityInfo(document.getElementById("<%= hfFacilityId.ClientID %>").value, GetFacilityInfoSuccess);
                }
                else {
                    $find("<%= rcbHealthCenter.ClientID %>").set_text("");
                    $find("<%= rcbHealthCenter.ClientID %>").set_value("");
                    $find("<%= rcbHealthCenter.ClientID %>").clearSelection();
                    $find("<%= rcbHealthCenter.ClientID %>").get_items().clear();                    
                    $find("<%= rtbDbaName.ClientID%>").set_value("");
                    $find("<%= rtbGrpNPI.ClientID%>").set_value("");
                    $find("<%= rtbTin.ClientID%>").set_value("");
                    $find("<%= rtbTxnGrpRecord.ClientID%>").set_value("");
                    $find("<%= rtbCounty.ClientID%>").set_value("");
                    $find("<%= rtbPracLocation.ClientID%>").set_value("");
                    $find("<%= rtbRemitAddress.ClientID%>").set_value("");
                    $find("<%= rtbEnrollhubUsername.ClientID%>").set_value("");
                    $find("<%= rtbEnrollhubPassword.ClientID%>").set_value("");
                }
            }
            else {
                document.getElementById("<%= trEFTgrid.ClientID %>").style.display = "";
                document.getElementById("<%= trEFTControls.ClientID %>").style.display = "none";
                facilityControlsReadonlyFalse();
                facilitySave = "Y";
                payerMode = "";
                document.getElementById("<%= trEFTControls.ClientID %>").style.backgroundColor = "";
                rgFacilityPayerInfo_OnGridCreated($find("<%= rgFacilityPayerInfo.ClientID %>"), '');
            }
        }

        function imgAddPayer_OnClientClick(sender) {            
            if (($find("<%= rtbDbaName.ClientID %>").get_value() != $find("<%= rtbDbaName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbGrpNPI.ClientID %>").get_value() != $find("<%= rtbGrpNPI.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbTin.ClientID %>").get_value() != $find("<%= rtbTin.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbTxnGrpRecord.ClientID %>").get_value() != $find("<%= rtbTxnGrpRecord.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbCounty.ClientID %>").get_value() != $find("<%= rtbCounty.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbPracLocation.ClientID %>").get_value() != $find("<%= rtbPracLocation.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbRemitAddress.ClientID %>").get_value() != $find("<%= rtbRemitAddress.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbEnrollhubUsername.ClientID %>").get_value() != $find("<%= rtbEnrollhubUsername.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbEnrollhubPassword.ClientID %>").get_value() != $find("<%= rtbEnrollhubPassword.ClientID %>")._textBoxElement.getAttribute("OldValue"))) {
                alert("Please save or cancel the changes");
                return false;
            }
            else {
                clearPayerControls();
                facilitySave = "N";
                return false;
            }
        }

        function facilityControlsReadonly() {
            $find("<%= rtbHealthCenter.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbDbaName.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbGrpNPI.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbTin.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbTxnGrpRecord.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbCounty.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbPracLocation.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbRemitAddress.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbEnrollhubUsername.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbEnrollhubPassword.ClientID %>")._textBoxElement.readOnly = true;
        }

        function facilityControlsReadonlyFalse() {            
            $find("<%= rtbDbaName.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbGrpNPI.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbTin.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbTxnGrpRecord.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbCounty.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbPracLocation.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbRemitAddress.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbEnrollhubUsername.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbEnrollhubPassword.ClientID %>")._textBoxElement.readOnly = false;
        }

        function rgFacilityPayerInfo_OnGridCreated(sender, args) {
            var browserWinHeight = document.body.clientHeight;
            var rgFacilityPayerInfo = $find("<%= rgFacilityPayerInfo.ClientID %>");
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
                rgFacilityPayerInfo.GridHeaderDiv.style.marginRight = "0px";
                rgFacilityPayerInfo.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
            else {
                scrollArea.style.height = decideHeight + "px";
                rgFacilityPayerInfo.GridHeaderDiv.style.marginRight = "17px";
                rgFacilityPayerInfo.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
        }

        function rgFacilityPayerInfo_OnCommand(sender, args) {            
            args.set_cancel(true);
            if (args.get_commandName() == "Edit" || args.get_commandName() == "Delete") {
                if (($find("<%= rtbDbaName.ClientID %>").get_value() != $find("<%= rtbDbaName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbGrpNPI.ClientID %>").get_value() != $find("<%= rtbGrpNPI.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbTin.ClientID %>").get_value() != $find("<%= rtbTin.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbTxnGrpRecord.ClientID %>").get_value() != $find("<%= rtbTxnGrpRecord.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbCounty.ClientID %>").get_value() != $find("<%= rtbCounty.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbPracLocation.ClientID %>").get_value() != $find("<%= rtbPracLocation.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbRemitAddress.ClientID %>").get_value() != $find("<%= rtbRemitAddress.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbEnrollhubUsername.ClientID %>").get_value() != $find("<%= rtbEnrollhubUsername.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbEnrollhubPassword.ClientID %>").get_value() != $find("<%= rtbEnrollhubPassword.ClientID %>")._textBoxElement.getAttribute("OldValue"))) {
                    alert("Please save or cancel the changes");
                    return false;
                }
                else {
                    if (args.get_commandName() == "Edit") {
                        facilityControlsReadonly();
                        var RemAppDate = "", RemAuthDate = "", ClaimAppDate = "", ClaimsAuthDate = "", EFTAppDate = "", EFTAuthDate = "", DeniedDate = "";
                        payerMode = "UPDATE";
                        document.getElementById("<%= trEFTgrid.ClientID %>").style.display = "none";
                        document.getElementById("<%= trEFTControls.ClientID %>").style.display = "";
                        document.getElementById("<%= trEFTControls.ClientID %>").style.backgroundColor = "#CCFF99";
                        facilitySave = "N";
                        document.getElementById("<%= lblPayer.ClientID %>").innerHTML = "[ Edit Payer: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_code") + " ]";
                        payerCredInfoId = $find("<%= rgFacilityPayerInfo.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["hc_payer_cred_info_id"];
                        $find("<%= rcbCarrier.ClientID %>").disable();
                        $find("<%= rcbCarrier.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_code"));
                        $find("<%= rcbCarrier.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_id"));
                        $find("<%= rtbPayerDesc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_name"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("remittance_applied_date") != null)
                            RemAppDate = new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("remittance_applied_date"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("remittance_authorized_date") != null)
                            RemAuthDate = new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("remittance_authorized_date"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("claims_applied_date") != null)
                            ClaimAppDate = new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("claims_applied_date"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("claims_authorized_date") != null)
                            ClaimsAuthDate = new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("claims_authorized_date"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("eft_applied_date") != null)
                            EFTAppDate = new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("eft_applied_date"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("eft_authorized_date") != null)
                            EFTAuthDate = new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("eft_authorized_date"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("denied_date") != null)
                            DeniedDate = new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("denied_date"));

                        $find("<%= rdpRemAppDate.ClientID %>").set_selectedDate(RemAppDate);
                        $find("<%= rdpAuthorizedDate.ClientID %>").set_selectedDate(RemAuthDate);
                        $find("<%= rdpClaimsAppliedDate.ClientID %>").set_selectedDate(ClaimAppDate);
                        $find("<%= rdpClaimsAuthorizedDate.ClientID %>").set_selectedDate(ClaimsAuthDate);
                        $find("<%= rdpEFTAppDate.ClientID %>").set_selectedDate(EFTAppDate);
                        $find("<%= rdpEFTAuthDate.ClientID %>").set_selectedDate(EFTAuthDate);
                        $find("<%= rdpDeniedDate.ClientID %>").set_selectedDate(DeniedDate);
                        document.getElementById("<%= hfHcPayerCredInfoId.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("hc_payer_cred_info_id");
                    }
                    if (args.get_commandName() == "Delete") {
                        sender.get_masterTableView().clearSelectedItems();
                        sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].set_selected(true);
                        if (confirm("Are you sure you want to delete Payer-" + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_code") + "?")) {
                            $find('<%= ralpFaclilityInfo.ClientID %>').show('<%= tblFacilityInfo.ClientID %>');
                            payerMode = "DELETE";
                            facilitySave = "N";
                            payerCredInfoId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["hc_payer_cred_info_id"];
                            wsOnboarding.SavePayerInfo(payerMode, payerCredInfoId, hc_cred_info_id, "", "", "", "", "", "", "", "", SavePayerInfoSuccess, SavePayerInfoFailure);
                        }
                    }
                }
            }
            return false;
        }

        function rgFacilityPayerInfo_OnRowDataBound(sender, args) {
            if (document.getElementById("<%= hfHcPayerCredInfoId.ClientID %>").value == args.get_item().get_dataItem().hc_payer_cred_info_id) {
                sender.get_masterTableView().selectItem(args.get_item().get_element());
            }
         }

        function GetPayerSuccess(result) {
            var rgFacilityPayerInfo = $find("<%= rgFacilityPayerInfo.ClientID%>").get_masterTableView();
            if (result.length > 0) {
                if (result[0].ErrMsg == "SUCCESS") {
                    rgFacilityPayerInfo.set_virtualItemCount(result[0].RowCount);
                    rgFacilityPayerInfo.set_dataSource(result);
                    rgFacilityPayerInfo.clearSelectedItems();
                    rgFacilityPayerInfo.dataBind();
                    rgFacilityPayerInfo_OnGridCreated($find("<%= rgFacilityPayerInfo.ClientID %>"), '');
                    if (rgFacilityPayerInfo.get_selectedItems().length == 0)
                        rgFacilityPayerInfo.selectItem(rgFacilityPayerInfo.get_dataItems()[0].get_element());                    
                }
                else {
                    $find('<%= ralpFaclilityInfo.ClientID %>').hide('<%= tblFacilityInfo.ClientID %>');
                    alert(result[0].ErrMsg);
                }
            }
            else {
                $find('<%= ralpFaclilityInfo.ClientID %>').hide('<%= tblFacilityInfo.ClientID %>');
                BindEmptyFacilityPayer();
                return false;
            }
            $find("<%= rwFacilityInfo.ClientID %>").set_height(document.getElementById("<%= tblFacilityInfo.ClientID %>").clientHeight + 90 + "px");
            $find("<%= rtbDbaName.ClientID %>").focus();
            $find('<%= ralpFaclilityInfo.ClientID %>').hide('<%= tblFacilityInfo.ClientID %>');
        }

        function BindEmptyFacilityPayer() {
            $find('<%= ralpFaclilityInfo.ClientID %>').hide('<%= tblFacilityInfo.ClientID %>');
            var rgFacilityPayerInfo = $find("<%= rgFacilityPayerInfo.ClientID%>").get_masterTableView();
            rgFacilityPayerInfo.clearSelectedItems();
            rgFacilityPayerInfo.set_dataSource(new Array());
            rgFacilityPayerInfo.dataBind();
            rgFacilityPayerInfo_OnGridCreated($find("<%= rgFacilityPayerInfo.ClientID %>"), '');
            $find("<%= rwFacilityInfo.ClientID %>").set_height(document.getElementById("<%= tblFacilityInfo.ClientID %>").clientHeight + 90 + "px");
        }

        function rcbCarrier_OnClientItemsRequesting(sender, args) {
            args.get_context()["hc_cred_info_id"] = hc_cred_info_id;            
        }

        function FacilityTextValue_OnValueChanged(sender, args) {            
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

        function rwFacilityInfo_OnClientBeforeClose(sender, args) {
            if (clickedOk == "N") {
                if (($find("<%= rtbDbaName.ClientID %>").get_value() != $find("<%= rtbDbaName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbGrpNPI.ClientID %>").get_value() != $find("<%= rtbGrpNPI.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbTin.ClientID %>").get_value() != $find("<%= rtbTin.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbTxnGrpRecord.ClientID %>").get_value() != $find("<%= rtbTxnGrpRecord.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbCounty.ClientID %>").get_value() != $find("<%= rtbCounty.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbPracLocation.ClientID %>").get_value() != $find("<%= rtbPracLocation.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbRemitAddress.ClientID %>").get_value() != $find("<%= rtbRemitAddress.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbEnrollhubUsername.ClientID %>").get_value() != $find("<%= rtbEnrollhubUsername.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                 ($find("<%= rtbEnrollhubPassword.ClientID %>").get_value() != $find("<%= rtbEnrollhubPassword.ClientID %>")._textBoxElement.getAttribute("OldValue"))) {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                    return false;
                }
            }
        }

        function removeCSSfortextbox() {
            $find("<%= rtbDbaName.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbDbaName.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbDbaName.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbDbaName.ClientID %>").updateCssClass();

            $find("<%= rtbEnrollhubUsername.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbEnrollhubUsername.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbEnrollhubUsername.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbEnrollhubUsername.ClientID %>").updateCssClass();

            $find("<%= rtbEnrollhubPassword.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbEnrollhubPassword.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbEnrollhubPassword.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbEnrollhubPassword.ClientID %>").updateCssClass();

            $find("<%= rtbGrpNPI.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbGrpNPI.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbGrpNPI.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbGrpNPI.ClientID %>").updateCssClass();

            $find("<%= rtbTin.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbTin.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbTin.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbTin.ClientID %>").updateCssClass();

            $find("<%= rtbTxnGrpRecord.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbTxnGrpRecord.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbTxnGrpRecord.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbTxnGrpRecord.ClientID %>").updateCssClass();

            $find("<%= rtbCounty.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbCounty.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbCounty.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbCounty.ClientID %>").updateCssClass();

            $find("<%= rtbPracLocation.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbPracLocation.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbPracLocation.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbPracLocation.ClientID %>").updateCssClass();

            $find("<%= rtbRemitAddress.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbRemitAddress.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbRemitAddress.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbRemitAddress.ClientID %>").updateCssClass();
        }

        function rtbHealthCenter_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbHealthCenter", "rtbDbaName")).focus();
                }, 10);
            }
        }

        function rtbDbaName_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbDbaName", "rtbGrpNPI")).focus();
                }, 10);
            }
        }

        function rtbGrpNPI_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbGrpNPI", "rtbTin")).focus();
                }, 10);
            }
        }

        function rtbTin_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbTin", "rtbTxnGrpRecord")).focus();
                }, 10);
            }
        }

        function rtbTxnGrpRecord_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbTxnGrpRecord", "rtbCounty")).focus();
                }, 10);
            }
        }

        function rtbCounty_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbCounty", "rtbPracLocation")).focus();
                }, 10);
            }
        }

        function rtbPracLocation_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbPracLocation", "rtbRemitAddress")).focus();
                }, 10);
            }
        }

        function rtbRemitAddress_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {                
                setTimeout(function () {
                    $find(sender.id.replace("rtbRemitAddress", "rtbEnrollhubUsername")).focus();
                }, 10);
            }
        }

        function rtbEnrollhubUsername_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbEnrollhubUsername", "rtbEnrollhubPassword")).focus();
                }, 10);
            }
        }

        function rtbEnrollhubPassword_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbEnrollhubPassword", "rbFacilitySave")).focus();
                }, 10);
            }
        }

        function rbFacilitySave_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rbFacilitySave", "rbFacilityCancel")).focus();
                }, 10);
            }
        }

        //Payer

        function rcbCarrier_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rcbCarrier", "rdpRemAppDate")).get_dateInput().focus();
                }, 10);
            }
        }

        function rdpRemAppDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpRemAppDate", "rdpAuthorizedDate")).focus();
                }, 10);
            }
        }

        function rdpAuthorizedDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpAuthorizedDate", "rdpClaimsAppliedDate")).focus();
                }, 10);
            }
        }

        function rdpClaimsAppliedDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpClaimsAppliedDate", "rdpClaimsAuthorizedDate")).focus();
                }, 10);
            }
        }

        function rdpClaimsAuthorizedDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpClaimsAuthorizedDate", "rdpEFTAppDate")).focus();
                }, 10);
            }
        }

        function rdpEFTAppDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpEFTAppDate", "rdpEFTAuthDate")).focus();
                }, 10);
            }
        }

        function rdpEFTAuthDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpEFTAuthDate", "rdpDeniedDate")).focus();
                }, 10);
            }
        }

        function rdpDeniedDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpDeniedDate_dateInput", "rbFacilitySave")).focus();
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

        function rwFacilityInfo_OnClientShow(sender, args) {            
            if (document.getElementById("<%= hfContext.ClientID %>").value == "FACILITY") {
                if (document.getElementById("<%= hfFacilityId.ClientID %>").value != "") {  // For Facility Update
                    var username = '<%= Session("Username")%>';
                    $find('<%= ralpFaclilityInfo.ClientID %>').show('<%= tblFacilityInfo.ClientID %>');
                    wsOnboarding.ShowSaveCancel(username, ShowFacilitySaveCancelSuccess, ShowSaveCancelFailure);
                    wsOnboarding.GetFacilityInfo(document.getElementById("<%= hfFacilityId.ClientID %>").value, GetFacilityInfoSuccess, GetFacilityInfoFailure);
                    document.getElementById("<%= trEFTgrid.ClientID %>").style.display = "";
                    document.getElementById("<%= trEFTControls.ClientID %>").style.display = "none";
                    $find("<%= rcbHealthCenter.ClientID %>").get_element().style.display = "none";
                    document.getElementById("<%= lblMandFacility.ClientID %>").style.display = "none";
                    $find("<%= rtbDbaName.ClientID %>")._textBoxElement.style.display = "";
                    $find("<%= rtbDbaName.ClientID %>").focus();
                    facilitySave = "Y";
                    facilityControlsReadonlyFalse();
                }
                else {                                                                     // For Facility Insert
                    mode = "INSERT";
                    hc_cred_info_id = "";
                    facilitySave = "Y";
                    hc_id = "";
                    $find("<%= rcbHealthCenter.ClientID %>").get_element().style.display = "";
                    document.getElementById("<%= lblMandFacility.ClientID %>").style.display = "none";
                    $find("<%= rcbHealthCenter.ClientID %>").get_inputDomElement().focus();
                    $find("<%= rcbHealthCenter.ClientID %>").enable();
                    $find("<%= rcbHealthCenter.ClientID %>").set_text("");
                    $find("<%= rcbHealthCenter.ClientID %>").set_value("");
                    $find("<%= rtbHealthCenter.ClientID %>")._textBoxElement.style.display = "none";
                    $find("<%= rtbHealthCenter.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbGrpNPI.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbDbaName.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbTin.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbTxnGrpRecord.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbCounty.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbPracLocation.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbRemitAddress.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbEnrollhubUsername.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbEnrollhubPassword.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    document.getElementById("<%= trEFTgrid.ClientID %>").style.display = "none";
                    document.getElementById("<%= trEFTControls.ClientID %>").style.display = "none";
                    facilityControlsReadonlyFalse();
                }
                $find("<%= rtbDbaName.ClientID %>").set_value("");
                $find("<%= rtbEnrollhubUsername.ClientID %>").set_value("");
                $find("<%= rtbEnrollhubPassword.ClientID %>").set_value("");
                $find("<%= rtbGrpNPI.ClientID %>").set_value("");
                $find("<%= rtbTin.ClientID %>").set_value("");
                $find("<%= rtbTxnGrpRecord.ClientID %>").set_value("");
                $find("<%= rtbCounty.ClientID %>").set_value("");
                $find("<%= rtbPracLocation.ClientID %>").set_value("");
                $find("<%= rtbRemitAddress.ClientID %>").set_value("");
                removeCSSfortextbox();
                var rfvFacility = document.getElementById($find("<%= rcbHealthCenter.ClientID%>").get_id().replace("rcbHealthCenter", "rfvFacility"));
                ValidatorEnable(rfvFacility, false);
                var rfvDbaName = document.getElementById($find("<%= rtbDbaName.ClientID%>").get_id().replace("rtbDbaName", "rfvDbaName"));
                ValidatorEnable(rfvDbaName, false);
            }
            else if (document.getElementById("<%= hfContext.ClientID %>").value == "PAYER") {
                wsOnboarding.GetFacilityInfo(document.getElementById("<%= hfFacilityId.ClientID %>").value, GetFacilityInfoSuccess, GetFacilityInfoFailure);
                $find("<%= rcbHealthCenter.ClientID %>").get_element().style.display = "none";
                document.getElementById("<%= lblMandFacility.ClientID %>").style.display = "none";
                $find("<%= rtbHealthCenter.ClientID %>")._textBoxElement.style.display = "";
                facilityControlsReadonly();
                if (document.getElementById("<%= hfHcPayerCredInfoId.ClientID %>").value != "") {       // For Payer Update                
                    payerMode = "UPDATE";
                    document.getElementById("<%= trEFTgrid.ClientID %>").style.display = "none";
                    document.getElementById("<%= trEFTControls.ClientID %>").style.display = "";
                    document.getElementById("<%= trEFTControls.ClientID %>").style.backgroundColor = "#CCFF99";
                    facilitySave = "N";
                    payerCredInfoId = document.getElementById("<%= hfHcPayerCredInfoId.ClientID %>").value;
                    $find("<%= rcbCarrier.ClientID %>").disable();
                    $find("<%= rdpRemAppDate.ClientID %>").get_dateInput().focus();
                }
                else {
                    $find("<%= rcbCarrier.ClientID %>").get_inputDomElement().focus();                      // For Payer Insert
                    clearPayerControls();
                    document.getElementById("<%= trEFTgrid.ClientID %>").style.display = "none";
                }
                var rfvPayer = document.getElementById($find("<%= rcbCarrier.ClientID%>").get_id().replace("rcbCarrier", "rfvPayer"));
                ValidatorEnable(rfvPayer, false);
            }
            $find("<%= rwFacilityInfo.ClientID %>").set_height(document.getElementById("<%= tblFacilityInfo.ClientID %>").clientHeight + 70 + "px");
        }       

        function GetFacilityInfoSuccess(result) {
            if (result.split("|")[0] != "SUCCESS") {
                alert(result.split("|")[1]);
                return false;
            }
            else {
                $find("<%= rtbDbaName.ClientID %>").set_value(result.split("|")[2]);
                $find("<%= rtbDbaName.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[2]);
                if (result.split("|")[1] != "") {
                    $find("<%= rtbGrpNPI.ClientID %>").set_value(result.split("|")[5]);
                    $find("<%= rtbGrpNPI.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[5]);
                    $find("<%= rtbTin.ClientID %>").set_value(result.split("|")[6]);
                    $find("<%= rtbTin.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[6]);
                    $find("<%= rtbTxnGrpRecord.ClientID %>").set_value(result.split("|")[11]);
                    $find("<%= rtbTxnGrpRecord.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[11]);
                    $find("<%= rtbCounty.ClientID %>").set_value(result.split("|")[7]);
                    $find("<%= rtbCounty.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[7]);
                    $find("<%= rtbPracLocation.ClientID %>").set_value(result.split("|")[8]);
                    $find("<%= rtbPracLocation.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[8]);
                    $find("<%= rtbRemitAddress.ClientID %>").set_value(result.split("|")[9]);
                    $find("<%= rtbRemitAddress.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[9]);
                    $find("<%= rtbEnrollhubUsername.ClientID %>").set_value(result.split("|")[3]);
                    $find("<%= rtbEnrollhubUsername.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[3]);
                    $find("<%= rtbEnrollhubPassword.ClientID %>").set_value(result.split("|")[4]);
                    $find("<%= rtbEnrollhubPassword.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[4]);
                    mode = "UPDATE";
                    hc_id = result.split("|")[10];
                    hc_cred_info_id = result.split("|")[1];                    
                    wsOnboarding.GetPayer(result.split("|")[1], GetPayerSuccess);
                }
                else {
                    var rfvDbaName = document.getElementById($find("<%= rtbDbaName.ClientID%>").get_id().replace("rtbDbaName", "rfvDbaName"));
                    ValidatorEnable(rfvDbaName, false);   
                    $find("<%= rtbGrpNPI.ClientID %>").set_value("");
                    $find("<%= rtbGrpNPI.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbTin.ClientID %>").set_value("");
                    $find("<%= rtbTin.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbTxnGrpRecord.ClientID %>").set_value("");
                    $find("<%= rtbTxnGrpRecord.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbCounty.ClientID %>").set_value("");
                    $find("<%= rtbCounty.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbPracLocation.ClientID %>").set_value("");
                    $find("<%= rtbPracLocation.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbRemitAddress.ClientID %>").set_value("");
                    $find("<%= rtbRemitAddress.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbEnrollhubUsername.ClientID %>").set_value("");
                    $find("<%= rtbEnrollhubUsername.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbEnrollhubPassword.ClientID %>").set_value("");
                    $find("<%= rtbEnrollhubPassword.ClientID %>")._textBoxElement.setAttribute("OldValue", "");                    
                    mode = "INSERT";
                    hc_id = result.split("|")[10];
                    hc_cred_info_id = "";
                    document.getElementById("<%= trEFTgrid.ClientID %>").style.display = "none";
                    BindEmptyFacilityPayer();
                    $find("<%= rwFacilityInfo.ClientID %>").set_height(document.getElementById("<%= tblFacilityInfo.ClientID %>").clientHeight + 50 + "px");
                }
                removeCSSfortextbox();
                $find("<%= rtbDbaName.ClientID %>").focus();
                $find('<%= ralpFaclilityInfo.ClientID %>').hide('<%= tblFacilityInfo.ClientID %>');
            }
            $find('<%= ralpFaclilityInfo.ClientID %>').hide('<%= tblFacilityInfo.ClientID %>');
        }

        function GetFacilityInfoFailure(result) {
            $find('<%= ralpFaclilityInfo.ClientID %>').hide('<%= tblFacilityInfo.ClientID %>');
            alert(result.get_message());
        }

        function ShowFacilitySaveCancelSuccess(result) {
            if (result.split("|")[0] == "SUCCESS") {
                if (result.split("|")[1] != "1") {
                    //ucOnboardFacilityInfo Controls 
                    facilityControlsReadonly();                    
                    document.getElementById("<%= tdSaveCancel.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdOK.ClientID %>").style.display = "";
                    $find("<%= rgFacilityPayerInfo.ClientID %>").get_masterTableView().getColumnByUniqueName("AddEditCmdClmn").Display = "False";
                    $find("<%= rgFacilityPayerInfo.ClientID %>").get_masterTableView().getColumnByUniqueName("DeletePayer").Display = "False";
                    $telerik.findElement($find("<%= rgFacilityPayerInfo.ClientID %>").get_element(), "imgAddPayer").style.display = "none";
                    $telerik.findElement($find("<%= rgFacilityPayerInfo.ClientID %>").get_element(), "lnkAddPayer").style.cursor = "default";
                    $telerik.findElement($find("<%= rgFacilityPayerInfo.ClientID %>").get_element(), "lnkAddPayer").innerHTML = "Payer Details";
                }
                else {
                    facilityControlsReadonlyFalse();
                }
            }
        }

        function ShowSaveCancelFailure(result) {
            alert(result.get_message());
        }

        function rcbCarrier_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
        }

        function rcbCarrier_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_value() != "") {
                $find("<%= rtbPayerDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("wf_carr_name"));
            }
        }

        function rcbCarrier_OnClientDropDownClosed(sender, args) {
            if (sender.get_value() == "") {
                $find("<%= rtbPayerDesc.ClientID %>").set_value("");
                sender.set_text("");
                $find("<%= rcbCarrier.ClientID%>").clearItems();
                $find("<%= rcbCarrier.ClientID%>").clearSelection();
            }
        }

        function rcbHealthCenter_OnClientItemsRequesting(sender, args) {
            args.get_context()["grp_id"] = document.getElementById("<%= hfGroupId.ClientID %>").value;
        }

        function rcbHealthCenter_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_value() != "") {
                $find("<%= rtbDbaName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("hc_name"));
                hc_id = sender.get_value();
            }
        }

        function rcbHealthCenter_OnClientDropDownClosed(sender, args) {
            if (sender.get_value() == "") {
                hc_id = "";
                sender.set_text("");
                $find("<%= rtbDbaName.ClientID %>").set_value("");
            }
        }

        function rcbHealthCenter_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
        }

        function clearPayerControls() {
            facilityControlsReadonly();
            document.getElementById("<%= trEFTgrid.ClientID %>").style.display = "none";
            document.getElementById("<%= trEFTControls.ClientID %>").style.display = "";
            document.getElementById("<%= trEFTControls.ClientID %>").style.backgroundColor = "#CCFF99";
            document.getElementById("<%= lblPayer.ClientID %>").innerHTML = "[ Add Payer ]";
            payerCredInfoId = "";
            $find("<%= rcbCarrier.ClientID %>").get_inputDomElement().focus();
            $find("<%= rcbCarrier.ClientID %>").enable();
            $find("<%= rcbCarrier.ClientID %>").set_text("");
            $find("<%= rcbCarrier.ClientID %>").set_value("");
            $find("<%= rcbCarrier.ClientID %>").clearSelection();
            $find("<%= rcbCarrier.ClientID %>").get_items().clear();
            $find("<%= rtbPayerDesc.ClientID %>").set_value("");
            $find("<%= rdpRemAppDate.ClientID %>").set_selectedDate("");
            $find("<%= rdpAuthorizedDate.ClientID %>").set_selectedDate("");
            $find("<%= rdpClaimsAppliedDate.ClientID %>").set_selectedDate("");
            $find("<%= rdpClaimsAuthorizedDate.ClientID %>").set_selectedDate("");
            $find("<%= rdpEFTAppDate.ClientID %>").set_selectedDate("");
            $find("<%= rdpEFTAuthDate.ClientID %>").set_selectedDate("");
            $find("<%= rdpDeniedDate.ClientID %>").set_selectedDate("");
            facilitySave = "N";
            payerMode = "INSERT";
        }

    </script>
</telerik:RadScriptBlock>
