<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucOnboardProviderInfo.ascx.vb"
    Inherits="Tools_ucOnboardProviderInfo" %>
 <%@ Register Src="~/Tools/ucOnboardCredNotes.ascx" TagName="ucOnboardCredNotes"
    TagPrefix="UC" %>
<table>
    <tr>
        <td>
            <telerik:RadWindow ID="rwProviderInfo" runat="server" Modal="true" CenterIfModal="true"
                VisibleStatusbar="false" DestroyOnClose="true" Width="1290px" EnableShadow="true"
                Opacity="100" Behaviors="Close" KeepInScreenBounds="true" Title="Onboard Information"
                OnClientBeforeClose ="rwProviderInfo_OnClientBeforeClose" OnClientShow ="rwProviderInfo_OnClientShow">
                <ContentTemplate>
                    <table id="tblProviderInfo" runat="server">
                    <tr>
                        <td>
                            <table width="100%">
                                <tr>
                                    <td>                                        
                                        <fieldset class="fieldsetborder">
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 80px" valign="top">
                                                            <asp:Label ID="lblSchoolContext" Text="School:" runat="server"></asp:Label>
                                                        </td>
                                                    <td valign="top">
                                                            <telerik:RadTextBox ID="rtbSchoolContext" runat="server" ReadOnly="true" Width ="500px">
                                                            </telerik:RadTextBox>
                                                    </td>
                                                    <td style="width: 80px" valign="top" align="center">
                                                        <asp:Label ID="lblFacilityContext" Text="Facility:" runat="server"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbFacilityContext" runat="server" ReadOnly="true" Width ="540px">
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
                    <tr id="trProviderControls" runat="server">
                        <td>
                            <table>
                                <tr>
                            <td>
                                <table>
                                <tr id="trrcbProvider" runat ="server" >
                                        <td valign="top">
                                            <asp:Label ID="lblProviderName" runat ="server" Text ="Provider Name: "></asp:Label>
                                        </td>
                                        <td valign="top" colspan="5">
                                            <telerik:RadComboBox ID="rcbProvider" runat="server" EnableLoadOnDemand="true"
                                                   DataValueField="pm_res_id" MarkFirstMatch="true" DataTextField="pm_res_name" Width="290px" DropDownWidth="600px"
                                                   TabIndex="1" HighlightTemplatedItems="true" EmptyMessage="Select"
                                                   OnClientSelectedIndexChanged="rcbProvider_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                   OnClientItemsRequesting ="rcbProvider_OnClientItemsRequesting" OnClientDropDownOpening ="rcbProvider_OnClientDropDownOpening" OnClientDropDownClosed ="rcbProvider_OnClientDropDownClosed">
                                                   <HeaderTemplate>
                                                        <table width="550px">
                                                            <tr>
                                                                    <td align="left" style="width: 100px;" valign="top">
                                                                        <asp:Label ID="lblCbLastName" runat="server" Text="Last Name" />
                                                                    </td>
                                                                    <td align="left" style="width: 100px;" valign="top">
                                                                        <asp:Label ID="lblCbFirstName" runat="server" Text="First Name" />
                                                                    </td>
                                                                     <td align="left" style="width: 100px;" valign="top">
                                                                        <asp:Label ID="lblTitle" runat="server" Text="Title" />
                                                                    </td>
                                                                     <td align="left" style="width: 100px;" valign="top">
                                                                        <asp:Label ID="lblSpeciality" runat="server" Text="Specialty" />
                                                                    </td>
                                                                     <td align="left" style="width: 100px;" valign="top">
                                                                        <asp:Label ID="lblNpi" runat="server" Text="NPI" />
                                                                    </td>
                                                                </tr>
                                                        </table>
                                                   </HeaderTemplate>
                                                   <ClientItemTemplate>
                                                        <table width="550px">
                                                            <tr>
                                                                <td style="width: 100px;" valign="top">
                                                                    #= Attributes.name #
                                                                </td>
                                                                 <td style="width: 100px;" valign="top">
                                                                    #= Attributes.first_name #
                                                                </td>
                                                                <td align="left" style="width: 100px;" valign="top">
                                                                    #= Attributes.title #
                                                                </td>
                                                                <td align="left" style="width: 100px;" valign="top">
                                                                    #= Attributes.specialty #
                                                                </td>
                                                                <td align="left" style="width: 100px;" valign="top">
                                                                    #= Attributes.npi #
                                                                </td>
                                                            </tr>
                                                       </table>
                                                   </ClientItemTemplate>
                                                   <WebServiceSettings Path="../wsOnboarding.asmx" Method="GetProvider">
                                                   </WebServiceSettings>
                                               </telerik:RadComboBox>
                                               <asp:Label ID="lblMandProvider" runat="server" Text="*" ForeColor="Red" />
                                               <asp:RequiredFieldValidator ID="rfvProvider" runat="server" ControlToValidate="rcbProvider"
                                                    Font-Size="8pt" Font-Names="Verdana" Display="Dynamic" ErrorMessage="<br/>Please select Provider"
                                                    ValidationGroup="vgProvider" ForeColor="Red">
                                               </asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr style="height:20px">
                                        <td valign="top">
                                            <asp:Label ID="lblLastName" runat="server" Text="Last Name: "></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 310px">
                                            <telerik:RadTextBox ID="rtbLastName" runat="server" Width="290px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="rtbLastName_onkeydown(this,event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblLastNameMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            </br>
                                            <asp:RequiredFieldValidator ID="rfvLastName" runat="server" Display="Dynamic" ValidationGroup="vgAProvTraInfo"
                                                ControlToValidate="rtbLastName" ErrorMessage="Please enter Last Name" ForeColor="Red">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblFirstName" runat="server" Text="First Name: "></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 310px">
                                            <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="290px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="rtbFirstName_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblFirstNameMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            </br>
                                            <asp:RequiredFieldValidator ID="rfvFirstName" runat="server" Display="Dynamic" ValidationGroup="vgAProvTraInfo"
                                                ControlToValidate="rtbFirstName" ErrorMessage="Please enter First Name" ForeColor="Red">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="width: 75px;">
                                            <asp:Label ID="lblTitle" runat="server" Text="Title: "></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 310px">
                                            <telerik:RadTextBox ID="rtbTitle" runat="server" Width="295px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="rtbProvTitle_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblTitleMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            </br>
                                            <asp:RequiredFieldValidator ID="rfvTitle" runat="server" Display="Dynamic" ValidationGroup="vgAProvTraInfo"
                                                ControlToValidate="rtbTitle" ErrorMessage="Please enter Title" ForeColor="Red">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr style="height:30px">
                                        <td>
                                            <asp:Label ID="lblHCNPI" runat="server" Text="NPI:"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbHCNPI" runat="server" Width="290px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="rtbHCNPI_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblSpecialty" runat="server" Text="Specialty:"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbSpecialty" runat="server" Width="290px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rtbSpecialty_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblTaxonamy" runat="server" Text="Taxonomy: "></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbTaxonamy" runat="server" Width="295px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="rtbTaxonamy_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width:100PX;">
                                            <asp:Label ID="lblProvTxGrpRecord" runat="server" Text="BCBS TX Group Record ID: "></asp:Label>
                                        </td>
                                        <td valign="middle">
                                            <telerik:RadTextBox ID="rtbProvTxnGrpRecord" runat="server" Width="290px" TabIndex="58"
                                                MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rtbProvTxnGrpRecord_onkeydown(this, event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" style="width: 110px;">
                                        <asp:Label ID="lblDateAdded" runat="server" Text="Date Added:"></asp:Label>                                                                          
                                        </td>
                                        <td valign="top" style="float:left">
                                        <telerik:RadDatePicker ID="rdpDateAdded" runat="server" Width="100px" SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy">
                                            <DateInput ID="diDateAdded" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"  ClientEvents-OnValueChanged="raddatepicker_OnValueChanged" onkeydown="rdpProvDateAdded_onkeydown(this,event);">
                                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblTermDate" runat="server" Text="Term Date: " CssClass="csslblStateValignWidth"></asp:Label>
                                            <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="100px" SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy" CssClass="cssrtbStateValignWidth">
                                            <DateInput ID="diTermDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"  ClientEvents-OnValueChanged="raddatepicker_OnValueChanged" onkeydown="rdpTermDate_onkeydown(this,event);">
                                                                </DateInput>
                                            </telerik:RadDatePicker>                                             
                                        </td>
                                        <td valign="top" style="width: 100px;">
                                             <asp:Label ID="lblCreStartDate" runat="server" Text="Credential Start Date:"></asp:Label>
                                            </td>
                                        <td valign="middle">
                                        <telerik:RadDatePicker ID="rdpCreStartDate" runat="server" Width="100px" SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy">
                                            <DateInput ID="diCreStartDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"  ClientEvents-OnValueChanged="raddatepicker_OnValueChanged" onkeydown="rdpCreStartDate_onkeydown(this,event);">
                                                                </DateInput>
                                            </telerik:RadDatePicker>
                                              <asp:Label ID="lblMandCredDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        </br>
                                                                        <asp:RequiredFieldValidator ID="rfvCredDate" runat="server" Display="Dynamic" ValidationGroup="vgNetworkInfo"
                                                                            ControlToValidate="rdpCreStartDate" ErrorMessage="Please select Credential Start Date" ForeColor="Red">
                                                                        </asp:RequiredFieldValidator>                                            
                                        </td>                                        
                                    </tr>
                                    <tr>
                                        <td colspan="6">
                                            <fieldset class="fieldsetborder">
                                                <legend>
                                                    <asp:Label ID="lblCAQH" runat="server" Text="[ CAQH Info ]"></asp:Label>
                                                </legend>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 50px;">
                                                            <asp:Label ID="lblCAQHId" runat="server" Text="ID:"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 280px;">
                                                            <telerik:RadTextBox ID="rtbCAQHId" runat="server"  Width="265px" onkeydown="rtbCAQHId_onkeydown(this,event);">
                                                            <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                                            </telerik:RadTextBox>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:Label ID="lblCAQHUsername" runat="server" Text="Username:"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 280px;">
                                                            <telerik:RadTextBox ID="rtbCAQHUsername" runat="server" Width="265px" onkeydown="rtbCAQHUsername_onkeydown(this,event);">
                                                            <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                                            </telerik:RadTextBox>
                                                        </td>
                                                        <td valign="top" style="width: 85px;">
                                                            <asp:Label ID="lblCAQHPassword" runat="server" Text="Password:"></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadTextBox ID="rtbCAQHPassword" runat="server" Width="265px" onkeydown="rtbCAQHPassword_onkeydown(this,event);">
                                                            <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                                            </telerik:RadTextBox>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td valign="top">
                                                            <asp:Label ID="lblStatus" runat="server" Text="Status:"></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadTextBox ID="rtbStatus" runat="server" Width="265px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="rtbStatus_onkeydown(this, event);">
                                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                                            </telerik:RadTextBox>
                                                        </td>
                                                        <td valign="top" style="width: 120px;">
                                                            <asp:Label ID="lblCAQHReattesDate" runat="server" Text="Reattestation Date:"></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadDatePicker ID="rdpCAQHReattesDate" runat="server" Width="100px" SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy">
                                            <DateInput ID="DateInput3" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"  ClientEvents-OnValueChanged="raddatepicker_OnValueChanged" onkeydown="rdpCAQHReattesDate_onkeydown(this,event);">
                                                                </DateInput>
                                            </telerik:RadDatePicker>
                                                        </td>
                                                        <td valign="top" style="width: 150px;">
                                                            <asp:Label ID="lblNxtReattesDate" runat="server" Text="Next Reattestation Date: "></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadDatePicker ID="rdpNxtReattestation" runat="server" Width="100px" SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy">
                                            <DateInput ID="DateInput4" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"  ClientEvents-OnValueChanged="raddatepicker_OnValueChanged" onkeydown="rdpNxtReattestation_onkeydown(this,event);">
                                                                </DateInput>
                                            </telerik:RadDatePicker>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </fieldset>
                                        </td>
                                    </tr>
                                    <tr>
                                         <td colspan="2">
                                              <fieldset class="fieldsetborder">
                                                <legend>
                                                    <asp:Label ID="lblMedLic" runat="server" Text="[ Medical Licence ]"></asp:Label>
                                                </legend>
                                                  <table>
                                                      <tr>      
                                                        <td style="width: 110px;" valign="top">
                                                              <asp:Label ID="lblMedLicNum" runat="server" Text="Medical Licence #:" >
                                                              </asp:Label>
                                                          </td>
                                                          <td valign="top">
                                                              <telerik:RadTextBox ID="rtbMedLicNum" runat="server"  Width="250px" onkeydown="rtbMedLicNum_onkeydown(this,event);" >
                                                                 <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                                                   </telerik:RadTextBox>
                                                          </td>
                                                      </tr>
                                                      <tr>
                                                           <td style="width: 110px;" valign="top">
                                                              <asp:Label ID="lblMebLicExpDate" runat="server" Text="Expiry Date:"> </asp:Label>
                                                          </td>
                                                          <td >
                                                            <telerik:RadDatePicker ID="rdpMedLicExpDate" runat="server" Width="120px"  SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput ID="diMedLicExpDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"  ClientEvents-OnValueChanged="raddatepicker_OnValueChanged" onkeydown="rdpMedLicExpDate_onkeydown(this,event);">
                                                                </DateInput>
                                            </telerik:RadDatePicker>
                                                              </td>
                                                      </tr>
                                                  </table>
                                                  </fieldset>
                                             </td>
                                        <td colspan="2">
                                              <fieldset class="fieldsetborder">
                                                <legend>
                                                    <asp:Label ID="lblDeaLic" runat="server" Text="[ DEA ]"></asp:Label>
                                                </legend>
                                                  <table>
                                                      <tr>
                                                          <td style="width: 90px;">
                                                              <asp:Label ID="lblDeaLicnum" runat="server" Text="DEA #:" >
                                                              </asp:Label>
                                                          </td>
                                                          <td>
                                                              <telerik:RadTextBox ID="rtbDeaLicNum" runat="server"  Width="270px"  onkeydown="rtbDeaLicNum_onkeydown(this,event);">
                                                                 <ClientEvents OnValueChanged="textvalue_OnValueChanged" />
                                                                   </telerik:RadTextBox>
                                                          </td>
                                                      </tr>
                                                      <tr>
                                                           <td style="width: 90px;">
                                                              <asp:Label ID="lblExpirydate" runat="server" Text="Expiry Date:"> </asp:Label>
                                                          </td>
                                                          <td >
                                                            <telerik:RadDatePicker ID="rdpDeaExpDate" runat="server" Width="120px"  SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy">
                                            <DateInput ID="diDeaExpDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"  ClientEvents-OnValueChanged="raddatepicker_OnValueChanged" onkeydown="rdpDeaExpDate_onkeydown(this,event);">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                              </td>
                                                      </tr>
                                                  </table>
                                                  </fieldset>
                                             </td>
                                        <td colspan="2">
                                              <fieldset class="fieldsetborder">
                                                <legend>
                                                    <asp:Label ID="lblCsrlic" runat="server" Text="[ CSR Licence ]"></asp:Label>
                                                </legend>
                                                  <table>
                                                      <tr>
                                                          <td style="width: 90px;">
                                                              <asp:Label ID="lblcsrLicNum" runat="server" Text="CSR Licence #:" >
                                                              </asp:Label>
                                                          </td>
                                                          <td>
                                                              <telerik:RadTextBox ID="rtbCsrLicNum" runat="server"  Width="270px"  Onkeydown="rtbCsrLicNum_onkeydown(this,event);">
                                                                <ClientEvents OnvalueChanged="textvalue_OnValueChanged" />
                                                                    </telerik:RadTextBox>
                                                          </td>
                                                      </tr>
                                                      <tr>
                                                           <td style="width: 90px;">
                                                              <asp:Label ID="lblCsrExpDate" runat="server" Text="Expiry Date:"> </asp:Label>
                                                          </td>
                                                          <td >
                                                            <telerik:RadDatePicker ID="rdpCsrExpDate" runat="server" Width="120px"  SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy">
                                           <DateInput ID="diCsrExpDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"  ClientEvents-OnValueChanged="raddatepicker_OnValueChanged" onkeydown="rdpCsrExpDate_onkeydown(this,event);">
                                                                </DateInput>
                                                                 </telerik:RadDatePicker>
                                                              </td>
                                                      </tr>
                                                  </table>
                                                  </fieldset>
                                             </td>
                                    </tr>
                                </table>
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
                                                Width="1200px" onkeydown="rtbNotes_onkeydown(this,event);">
                                                <ClientEvents OnValueChanged="textvalue_OnValueChanged"  />
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                            </table>
                        </td>
                    </tr>
                    <tr id="trNetworkControls" runat="server">
                            <td>
                            <fieldset class="fieldsetborder">
                                    <legend>
                                        <asp:Label ID="lblnetwork" runat="server" Text="[ Add Network ]"></asp:Label>
                                    </legend>
                                <table>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblCarrierName" runat="server" Text="Carrier Name: "></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 195px;" >
                                                            <telerik:RadComboBox ID="rcbNetwork" runat="server" AppendDataBoundItems="true" EmptyMessage="Select"
                                                                Width="180px" DropDownWidth="400px" TabIndex="6" AutoPostBack="false" EnableLoadOnDemand="true"
                                                                DataValueField="wf_carr_id" DataTextField="wf_carr_code" EnableTextSelection="true"
                                                                MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" OnClientItemsRequesting ="rcbNetwork_OnClientItemsRequesting"
                                                                onkeydown="rcbNetwork_onkeydown(this,event);" OnClientDropDownOpening ="rcbNetwork_OnClientDropDownOpening">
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
                                                                            <WebServiceSettings Path="../wsOnboarding.asmx" Method="GetNetworkCarrier">
                                                                            </WebServiceSettings>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblReqCarr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        </br>
                                                                        <asp:RequiredFieldValidator ID="rfvnetwork" runat="server" Display="Dynamic" ValidationGroup="vgNetworkInfo"
                                                                            ControlToValidate="rcbNetwork" ErrorMessage="Please select Network" ForeColor="Red">
                                                                        </asp:RequiredFieldValidator>
                                                                    </td>
                                        <td valign="top">
                                            <asp:Label ID="lblNetworkStatus" runat="server" Text="Network Status : "></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbNetworkStatus" runat="server" Width="300px" MaxLength="40"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rtbNetworkStatus_onkeydown(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 120px;">
                                            <asp:Label ID="lblEffectiveDate" runat="server" Text="Effective Date: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpEffectivedate" runat="server" Width="100px" SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy">
                                            <DateInput ID="DateInput5" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rdpEffectivedate_onkeydown(this,event);">
                                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td valign="top" style="width: 120px;">
                                            <asp:Label ID="lblNwTermDate" runat="server" Text="Term Date: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpNetTermDate" runat="server" Width="100px" SkinID="clsPreAuthrtbFont" DateInput-DateFormat="MM-dd-yyyy">                                            
                                            <DateInput ID="DateInput6" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="rdpNetTermDate_onkeydown(this,event);">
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
                                        <td style="float: right;" id="tdProvSaveCancel" runat="server">
                                            <telerik:RadButton ID="rbProvSave" runat="server" Text="Save" AutoPostBack="false"
                                                OnClientClicking="rbProvSave_OnClientClicking" OnClientClicked="rbProvSave_OnClientClicked" onkeydown="rbProvSave_onkeydown(this,event);">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbProvCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                OnClientClicked="rbProvCancel_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td id="tdProvOK" runat="server" style="display: none;">
                                            <telerik:RadButton ID="rbProvOk" runat="server" Text="OK" AutoPostBack="false" OnClientClicked="rbProvOk_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    <tr id="trnetworkgrid" runat="server">
                            <td>
                                <table>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgProviderCarrier" runat="server" GridLines="None" AllowFilteringByColumn="false"
                                                AllowSorting="false" PageSize="20">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                    <ClientEvents OnGridCreated="rgProviderCarrier_OnGridCreated" OnRowDataBound="rgProviderCarrier_OnRowDataBound" OnCommand="rgProviderCarrier_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" TableLayout="Fixed"
                                                    AllowMultiColumnSorting="false" ClientDataKeyNames="prov_carr_cred_info_id,effective_date,term_date,network_status,wf_carr_name,wf_carr_code,wf_carr_id, prov_notes_cnt" PageSize="20">
                                                    <CommandItemTemplate>
                                                        <table id="tblnetworkInfo" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px" valign="top">
                                                                    <asp:ImageButton ID="imgAddNetwork" runat="server" ToolTip="Add Network" ImageUrl="~/Picture/AddRecord.gif"
                                                                        OnClientClick="return imgAddNetwork_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap" valign="top">
                                                                    <asp:LinkButton ID="lnkAddnetwork" runat="server" Text="Add Network" OnClientClick="return imgAddNetwork_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                 <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                                    <asp:ImageButton ID="imgucProviderRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                        OnClientClick="return imgucProviderRefresh_OnClientClick(this);" />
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
                                                            AllowFiltering="false" AllowSorting="false" UniqueName="imgNetworkucCredNotes">
                                                            <ItemTemplate>
                                                            <asp:ImageButton ID="imgNetworkucCredNotes" style="vertical-align: top" runat="server" ImageUrl="~/Picture/Notes.png" Width="18px" 
                                                            ToolTip="Notes" Height="18px" OnClientClick="return imgucCredNotes_OnClientClick(this);" />        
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
        <asp:HiddenField ID="hfPmResId" runat ="server" /> 
        <asp:HiddenField ID="hfGroupId" runat ="server" /> 
        <asp:HiddenField ID="hfProvCarrCredInfoId" runat ="server" />
        <asp:HiddenField ID="hfContext" runat ="server" />
         <asp:HiddenField ID="hfHcCredInfoId" runat ="server" />
         <asp:HiddenField ID="hfHcId" runat ="server" />  
         <asp:HiddenField ID="hfProvCredInfoId" runat ="server" />
        <UC:ucOnboardCredNotes ID="ucOnboardCredNotes" runat="server" />   
    </tr>
</table>
<telerik:RadAjaxLoadingPanel ID="ralpProviderInfo" runat ="server" >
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
        var pm_res_cred_info_id = "";
        var pm_res_id = "";
        var providerSave = "Y";
        var networkMode = "";
        var networkCredId = "";
        var clickedOk = "N";
        var grp_name = "";   
        var ActiveFlag;

        function rbProvOk_OnClientClicked(sender, args) {
            clickedOk = "Y";
            $find("<%= rwProviderInfo.ClientID %>").close();
        }

        function rbProvSave_OnClientClicking(sender, args) {
            if (document.getElementById("<%= hfHcCredInfoId.ClientID %>").value == "") {
                alert("Please save Facility Credential Information for - " + $find("<%= rtbFacilityContext.ClientID %>").get_value());
                args.set_cancel(true);
                return false;
            }
            if (providerSave == "Y") {
                var rfvLastName = document.getElementById($find("<%= rtbLastName.ClientID%>").get_id().replace("rtbLastName", "rfvLastName"));
                ValidatorEnable(rfvLastName, true);
                var rfvFirstName = document.getElementById($find("<%= rtbFirstName.ClientID%>").get_id().replace("rtbFirstName", "rfvFirstName"));
                ValidatorEnable(rfvFirstName, true);
                var rfvTitle = document.getElementById($find("<%= rtbTitle.ClientID%>").get_id().replace("rtbTitle", "rfvTitle"));
                ValidatorEnable(rfvTitle, true);
                var rfvCredDate = document.getElementById($find("<%= rdpCreStartDate.ClientID%>").get_id().replace("rdpCreStartDate", "rfvCredDate"));
                ValidatorEnable(rfvCredDate, true);
                if ($find("<%= rtbLastName.ClientID%>").get_value() == "" || $find("<%= rtbFirstName.ClientID%>").get_value() == "" || $find("<%= rtbTitle.ClientID%>").get_value() == "" || $find("<%= rdpCreStartDate.ClientID%>").get_selectedDate() == null) {
                    ValidatorEnable(rfvLastName, true);
                    ValidatorEnable(rfvFirstName, true);
                    ValidatorEnable(rfvTitle, true);
                    ValidatorEnable(rfvCredDate, true);
                    args.set_cancel(true);
                }
                if (pm_res_id == "") {
                    var rfvProvider = document.getElementById($find("<%= rcbProvider.ClientID%>").get_id().replace("rcbProvider", "rfvProvider"));
                    ValidatorEnable(rfvProvider, true);
                    args.set_cancel(true);
                }
            }
            else {                
                var rfvnetwork = document.getElementById($find("<%= rcbNetwork.ClientID%>").get_id().replace("rcbNetwork", "rfvnetwork"));
                ValidatorEnable(rfvnetwork, true);
                if ($find("<%= rcbNetwork.ClientID%>").get_value() == "") {
                    ValidatorEnable(rfvnetwork, true);
                    args.set_cancel(true);
                }
            }
        }

        function rbProvSave_OnClientClicked(sender, args) {            
            if (providerSave == "Y") {
                $find('<%= ralpProviderInfo.ClientID %>').show('<%= tblProviderInfo.ClientID %>');
                if (pm_res_id == "")
                    pm_res_id = $find("<%= rcbProvider.ClientID %>").get_value();
                document.getElementById("<%= hfPmResId.ClientID %>").value = pm_res_id;

                var CreStartDate = "", dateAdded = "", termDate = "", CAQHReattesDate = "", NxtReattestation = "";
                var MedLicExpDate = "", DeaExpDate = "", CsrExpDate = "";
                if ($find("<%= rdpCreStartDate.ClientID %>").get_selectedDate() != null)
                    CreStartDate = $find("<%= rdpCreStartDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpDateAdded.ClientID %>").get_selectedDate() != null)
                    dateAdded = $find("<%= rdpDateAdded.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpTermDate.ClientID %>").get_selectedDate() != null)
                    termDate = $find("<%= rdpTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpCAQHReattesDate.ClientID %>").get_selectedDate() != null)
                    CAQHReattesDate = $find("<%= rdpCAQHReattesDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpNxtReattestation.ClientID %>").get_selectedDate() != null)
                    NxtReattestation = $find("<%= rdpNxtReattestation.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpMedLicExpDate.ClientID %>").get_selectedDate() != null)
                    MedLicExpDate = $find("<%= rdpMedLicExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpDeaExpDate.ClientID %>").get_selectedDate() != null)
                    DeaExpDate = $find("<%= rdpDeaExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpCsrExpDate.ClientID %>").get_selectedDate() != null)
                    CsrExpDate = $find("<%= rdpCsrExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");


                wsOnboarding.SaveProviderInfo(mode, pm_res_cred_info_id, pm_res_id, $find("<%= rtbLastName.ClientID %>").get_value(), $find("<%= rtbFirstName.ClientID %>").get_value(),
                                        $find("<%= rtbTitle.ClientID %>").get_value(), $find("<%= rtbHCNPI.ClientID %>").get_value(),
                                        $find("<%= rtbSpecialty.ClientID %>").get_value(), $find("<%= rtbTaxonamy.ClientID %>").get_value(),
                                        CreStartDate, dateAdded, termDate, $find("<%= rtbCAQHId.ClientID %>").get_value(), $find("<%= rtbCAQHUsername.ClientID %>").get_value(),
                                        $find("<%= rtbCAQHPassword.ClientID %>").get_value(), $find("<%= rtbStatus.ClientID %>").get_value(), CAQHReattesDate, NxtReattestation,
                                        $find("<%= rtbNotes.ClientID %>").get_value(), $find("<%= rtbProvTxnGrpRecord.ClientID %>").get_value(),
                                        document.getElementById("<%= hfHcCredInfoId.ClientID%>").value, $find("<%= rtbMedLicNum.ClientID %>").get_value(), MedLicExpDate,
                                        $find("<%= rtbDeaLicNum.ClientID %>").get_value(), DeaExpDate, $find("<%= rtbCsrLicNum.ClientID %>").get_value(),
                                        CsrExpDate, SaveProviderInfoSuccess, SaveProviderInfoFailure);
            }
            else {
                var effDate = "", termdate = "";
                if ($find("<%= rdpEffectivedate.ClientID %>").get_selectedDate() != null)
                    effDate = $find("<%= rdpEffectivedate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpNetTermDate.ClientID %>").get_selectedDate() != null)
                    termdate = $find("<%= rdpNetTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if (networkMode == "INSERT")
                    networkCredId = "";
                $find('<%= ralpProviderInfo.ClientID %>').show('<%= tblProviderInfo.ClientID %>');
                wsOnboarding.SaveNetworkInfo(networkMode, networkCredId, pm_res_cred_info_id, $find("<%= rcbNetwork.ClientID %>").get_value(), $find("<%= rtbNetworkStatus.ClientID %>").get_value(),
                                effDate, termdate, "", SaveNetworkInfoSuccess, SaveNetworkInfoFailure);
            }
        }

        function SaveNetworkInfoSuccess(result) {
            if (result.split("|")[0] == "SUCCESS") {
                alert("Saved Successfully");
                document.getElementById("<%= trNetworkControls.ClientID %>").style.display = "none";
                document.getElementById("<%= trnetworkgrid.ClientID %>").style.display = "";
                providerControlsReadonlyFalse();
                providerSave = "Y";
                document.getElementById("<%= hfProvCarrCredInfoId.ClientID %>").value = result.split("|")[1];
                document.getElementById("<%= hfProvCredInfoId.ClientID %>").value = pm_res_cred_info_id;
                wsOnboarding.GetNetwork(pm_res_cred_info_id,"", GetNetworkSuccess);
                $find('<%= ralpProviderInfo.ClientID %>').hide('<%= tblProviderInfo.ClientID %>');
            }
            else {
                $find('<%= ralpProviderInfo.ClientID %>').hide('<%= tblProviderInfo.ClientID %>');
                alert(result.split("|")[1]);
            }
        }

        function SaveNetworkInfoFailure(result) {
            $find('<%= ralpProviderInfo.ClientID %>').hide('<%= tblProviderInfo.ClientID %>');
            alert(result.get_message());
        }

        function SaveProviderInfoSuccess(result) {
            if (result.split("|")[0] == "SUCCESS") {
                alert("Saved Successfully");
                removeCSSforProvTextbox();
                document.getElementById("<%= hfHcCredInfoId.ClientID%>").value = "";
                wsOnboarding.GetProviderInfo(document.getElementById("<%= hfPmResId.ClientID %>").value, document.getElementById("<%= hfHcId.ClientID %>").value, GetProviderInfoSuccess, GetProviderInfoFailure);
                document.getElementById("<%= trrcbProvider.ClientID %>").style.display = "none";
                document.getElementById("<%= trNetworkControls.ClientID %>").style.display = "none";
                document.getElementById("<%= trnetworkgrid.ClientID %>").style.display = "";
                document.getElementById("<%= hfProvCredInfoId.ClientID %>").value = result.split("|")[1];
                $find('<%= ralpProviderInfo.ClientID %>').hide('<%= tblProviderInfo.ClientID %>');
            }
            else {
                $find('<%= ralpProviderInfo.ClientID %>').hide('<%= tblProviderInfo.ClientID %>');
                alert(result.split("|")[1]);
            }
        }

        function SaveProviderInfoFailure(result) {
            $find('<%= ralpProviderInfo.ClientID %>').hide('<%= tblProviderInfo.ClientID %>');
            alert(result.get_message());
        }

        function rbProvCancel_OnClientClicked(sender, args) {
            if (providerSave == "Y") {
                if (document.getElementById("<%= hfPmResId.ClientID %>").value != "") {
                    $find('<%= ralpProviderInfo.ClientID %>').show('<%= tblProviderInfo.ClientID %>');
                    wsOnboarding.GetProviderInfo(document.getElementById("<%= hfPmResId.ClientID %>").value, document.getElementById("<%= hfHcId.ClientID %>").value, GetProviderInfoSuccess, GetProviderInfoFailure);
                }
                else {
                    $find("<%= rcbProvider.ClientID %>").set_text("");
                    $find("<%= rcbProvider.ClientID %>").set_value("");
                    $find("<%= rcbProvider.ClientID %>").clearSelection();
                    $find("<%= rcbProvider.ClientID %>").get_items().clear();
                    $find("<%= rtbLastName.ClientID %>").set_value("");
                    $find("<%= rtbFirstName.ClientID %>").set_value("");
                    $find("<%= rtbTitle.ClientID %>").set_value("");
                    $find("<%= rtbHCNPI.ClientID %>").set_value("");
                    $find("<%= rtbSpecialty.ClientID %>").set_value("");
                    $find("<%= rtbTaxonamy.ClientID %>").set_value("");
                    $find("<%= rdpCreStartDate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpDateAdded.ClientID %>").set_selectedDate("");
                    $find("<%= rdpTermDate.ClientID %>").set_selectedDate("");
                    $find("<%= rtbProvTxnGrpRecord.ClientID %>").set_value("");
                    $find("<%= rtbCAQHId.ClientID %>").set_value("");
                    $find("<%= rtbCAQHUsername.ClientID %>").set_value("");
                    $find("<%= rtbCAQHPassword.ClientID %>").set_value("");
                    $find("<%= rtbStatus.ClientID %>").set_value("");
                    $find("<%= rdpCAQHReattesDate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpNxtReattestation.ClientID %>").set_selectedDate("");
                    $find("<%= rtbNotes.ClientID %>").set_value("");
                    $find("<%= rtbMedLicNum.ClientID %>").set_value("");
                    $find("<%= rdpMedLicExpDate.ClientID %>").set_selectedDate("");
                    $find("<%= rtbDeaLicNum.ClientID %>").set_value("");
                    $find("<%= rdpDeaExpDate.ClientID %>").set_selectedDate("");
                    $find("<%= rtbCsrLicNum.ClientID %>").set_value("");
                    $find("<%= rdpCsrExpDate.ClientID %>").set_selectedDate("");
                }               
            }
            else {
                document.getElementById("<%= trnetworkgrid.ClientID %>").style.display = "";
                document.getElementById("<%= trNetworkControls.ClientID %>").style.display = "none";
                providerControlsReadonlyFalse();
                providerSave = "Y";
                networkMode = "";
                document.getElementById("<%= trNetworkControls.ClientID %>").style.backgroundColor = "";
                rgProviderCarrier_OnGridCreated($find("<%= rgProviderCarrier.ClientID %>"), '');
            }
        }       

        function imgAddNetwork_OnClientClick(sender) {
            var CAQHReattesDate = "", NxtReattestation = "", DateAdded = "", TermDate = "", CreStartDate = "";
            var MedLicExpDate = "", DeaExpDate = "", CsrExpDate = "";
            if ($find("<%= rdpCAQHReattesDate.ClientID %>").get_selectedDate() != null)
                CAQHReattesDate = $find("<%= rdpCAQHReattesDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpNxtReattestation.ClientID %>").get_selectedDate() != null)
                NxtReattestation = $find("<%= rdpNxtReattestation.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpDateAdded.ClientID %>").get_selectedDate() != null)
                DateAdded = $find("<%= rdpDateAdded.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpTermDate.ClientID %>").get_selectedDate() != null)
                TermDate = $find("<%= rdpTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpCreStartDate.ClientID %>").get_selectedDate() != null)
                CreStartDate = $find("<%= rdpCreStartDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpMedLicExpDate.ClientID %>").get_selectedDate() != null)
                MedLicExpDate = $find("<%= rdpMedLicExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpDeaExpDate.ClientID %>").get_selectedDate() != null)
                DeaExpDate = $find("<%= rdpDeaExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpCsrExpDate.ClientID %>").get_selectedDate() != null)
                CsrExpDate = $find("<%= rdpCsrExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
    
            if (
                        ($find("<%= rtbLastName.ClientID %>").get_value() != $find("<%= rtbLastName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbFirstName.ClientID %>").get_value() != $find("<%= rtbFirstName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbTitle.ClientID %>").get_value() != $find("<%= rtbTitle.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbHCNPI.ClientID %>").get_value() != $find("<%= rtbHCNPI.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbSpecialty.ClientID %>").get_value() != $find("<%= rtbSpecialty.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbCAQHId.ClientID %>").get_value() != $find("<%= rtbCAQHId.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbCAQHUsername.ClientID %>").get_value() != $find("<%= rtbCAQHUsername.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbCAQHPassword.ClientID %>").get_value() != $find("<%= rtbCAQHPassword.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbStatus.ClientID %>").get_value() != $find("<%= rtbStatus.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbNotes.ClientID %>").get_value() != $find("<%= rtbNotes.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbTaxonamy.ClientID %>").get_value() != $find("<%= rtbTaxonamy.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbProvTxnGrpRecord.ClientID %>").get_value() != $find("<%= rtbProvTxnGrpRecord.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (CAQHReattesDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpCAQHReattesDate_wrapper").getAttribute("OldValue")) ||
                        (NxtReattestation != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpNxtReattestation_wrapper").getAttribute("OldValue")) ||
                        (DateAdded != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpDateAdded_wrapper").getAttribute("OldValue")) ||
                        (TermDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpTermDate_wrapper").getAttribute("OldValue")) ||
                        (CreStartDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpCreStartDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbMedLicNum.ClientID %>").get_value() != $find("<%= rtbMedLicNum.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (MedLicExpDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpMedLicExpDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbDeaLicNum.ClientID %>").get_value() != $find("<%= rtbDeaLicNum.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (DeaExpDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpDeaExpDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbCsrLicNum.ClientID %>").get_value() != $find("<%= rtbCsrLicNum.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (CsrExpDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpCsrExpDate_wrapper").getAttribute("OldValue"))
                        ) {
                alert("Please save or cancel the changes");                
                return false;
            }
            else {
                clearNetworkControls();
                providerSave = "N";
                return false;
            }
        }

        function providerControlsReadonly() {
            $find("<%= rtbLastName.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbFirstName.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbTitle.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbHCNPI.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbSpecialty.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbTaxonamy.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rdpCreStartDate.ClientID %>").set_enabled(false);
            $find("<%= rdpDateAdded.ClientID %>").set_enabled(false);
            $find("<%= rdpTermDate.ClientID %>").set_enabled(false);
            $find("<%= rtbProvTxnGrpRecord.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbCAQHId.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbCAQHUsername.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbCAQHPassword.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rtbStatus.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rdpCAQHReattesDate.ClientID %>").set_enabled(false);
            $find("<%= rdpNxtReattestation.ClientID %>").set_enabled(false);
            $find("<%= rtbMedLicNum.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rdpMedLicExpDate.ClientID %>").set_enabled(false);
            $find("<%= rtbDeaLicNum.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rdpDeaExpDate.ClientID %>").set_enabled(false);
            $find("<%= rtbCsrLicNum.ClientID %>")._textBoxElement.readOnly = true;
            $find("<%= rdpCsrExpDate.ClientID %>").set_enabled(false);
            $find("<%= rtbNotes.ClientID %>")._textBoxElement.readOnly = true;
        }

        function providerControlsReadonlyFalse() {
            $find("<%= rtbLastName.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbFirstName.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbTitle.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbHCNPI.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbSpecialty.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbTaxonamy.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rdpCreStartDate.ClientID %>").set_enabled(true);
            $find("<%= rdpDateAdded.ClientID %>").set_enabled(true);
            $find("<%= rdpTermDate.ClientID %>").set_enabled(true);
            $find("<%= rtbProvTxnGrpRecord.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbCAQHId.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbCAQHUsername.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbCAQHPassword.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rtbStatus.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rdpCAQHReattesDate.ClientID %>").set_enabled(true);
            $find("<%= rdpNxtReattestation.ClientID %>").set_enabled(true);
            $find("<%= rtbMedLicNum.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rdpMedLicExpDate.ClientID %>").set_enabled(true);
            $find("<%= rtbDeaLicNum.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rdpDeaExpDate.ClientID %>").set_enabled(true);
            $find("<%= rtbCsrLicNum.ClientID %>")._textBoxElement.readOnly = false;
            $find("<%= rdpCsrExpDate.ClientID %>").set_enabled(true);
            $find("<%= rtbNotes.ClientID %>")._textBoxElement.readOnly = false;
        }

        function rgProviderCarrier_OnGridCreated(sender, args) {
            var browserWinHeight = document.body.clientHeight;
            var rgProviderCarrier = $find("<%= rgProviderCarrier.ClientID %>");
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
                rgProviderCarrier.GridHeaderDiv.style.marginRight = "0px";
                rgProviderCarrier.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
            else {
                scrollArea.style.height = decideHeight + "px";
                rgProviderCarrier.GridHeaderDiv.style.marginRight = "17px";
                rgProviderCarrier.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
        }

        function rgProviderCarrier_OnCommand(sender, args) {            
            args.set_cancel(true);
            if (args.get_commandName() == "Edit" || args.get_commandName() == "Delete") {
                var CAQHReattesDate = "", NxtReattestation = "", DateAdded = "", TermDate = "", CreStartDate = "";
                var MedLicExpDate = "", DeaExpDate = "", CsrExpDate = "";
                if ($find("<%= rdpCAQHReattesDate.ClientID %>").get_selectedDate() != null)
                    CAQHReattesDate = $find("<%= rdpCAQHReattesDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpNxtReattestation.ClientID %>").get_selectedDate() != null)
                    NxtReattestation = $find("<%= rdpNxtReattestation.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpDateAdded.ClientID %>").get_selectedDate() != null)
                    DateAdded = $find("<%= rdpDateAdded.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpTermDate.ClientID %>").get_selectedDate() != null)
                    TermDate = $find("<%= rdpTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpCreStartDate.ClientID %>").get_selectedDate() != null)
                    CreStartDate = $find("<%= rdpCreStartDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                 if ($find("<%= rdpMedLicExpDate.ClientID %>").get_selectedDate() != null)
                MedLicExpDate = $find("<%= rdpMedLicExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                 if ($find("<%= rdpDeaExpDate.ClientID %>").get_selectedDate() != null)
                DeaExpDate = $find("<%= rdpDeaExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                 if ($find("<%= rdpCsrExpDate.ClientID %>").get_selectedDate() != null)
                CsrExpDate = $find("<%= rdpCsrExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if (
                        ($find("<%= rtbLastName.ClientID %>").get_value() != $find("<%= rtbLastName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbFirstName.ClientID %>").get_value() != $find("<%= rtbFirstName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbTitle.ClientID %>").get_value() != $find("<%= rtbTitle.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbHCNPI.ClientID %>").get_value() != $find("<%= rtbHCNPI.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbSpecialty.ClientID %>").get_value() != $find("<%= rtbSpecialty.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbCAQHId.ClientID %>").get_value() != $find("<%= rtbCAQHId.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbCAQHUsername.ClientID %>").get_value() != $find("<%= rtbCAQHUsername.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbCAQHPassword.ClientID %>").get_value() != $find("<%= rtbCAQHPassword.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbStatus.ClientID %>").get_value() != $find("<%= rtbStatus.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbNotes.ClientID %>").get_value() != $find("<%= rtbNotes.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbTaxonamy.ClientID %>").get_value() != $find("<%= rtbTaxonamy.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbProvTxnGrpRecord.ClientID %>").get_value() != $find("<%= rtbProvTxnGrpRecord.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (CAQHReattesDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpCAQHReattesDate_wrapper").getAttribute("OldValue")) ||
                        (NxtReattestation != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpNxtReattestation_wrapper").getAttribute("OldValue")) ||
                        (DateAdded != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpDateAdded_wrapper").getAttribute("OldValue")) ||
                        (TermDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpTermDate_wrapper").getAttribute("OldValue")) ||
                        (CreStartDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpCreStartDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbMedLicNum.ClientID %>").get_value() != $find("<%= rtbMedLicNum.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (MedLicExpDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpMedLicExpDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbDeaLicNum.ClientID %>").get_value() != $find("<%= rtbDeaLicNum.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (DeaExpDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpDeaExpDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbCsrLicNum.ClientID %>").get_value() != $find("<%= rtbCsrLicNum.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (CsrExpDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpCsrExpDate_wrapper").getAttribute("OldValue"))
                         ) {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                    return false;
                }
                else {
                    if (args.get_commandName() == "Edit") {
                        providerControlsReadonly();
                        var effDate = "", termdate = "";
                        networkMode = "UPDATE";
                        document.getElementById("<%= trnetworkgrid.ClientID %>").style.display = "none";
                        document.getElementById("<%= trNetworkControls.ClientID %>").style.display = "";
                        document.getElementById("<%= trNetworkControls.ClientID %>").style.backgroundColor = "#CCFF99";
                        providerSave = "N";
                        document.getElementById("<%= lblNetwork.ClientID %>").innerHTML = "[ Edit Network: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_code") + " ]";
                        networkCredId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["prov_carr_cred_info_id"];
                        $find("<%= rcbNetwork.ClientID %>").disable();
                        $find("<%= rcbNetwork.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_code"));
                        $find("<%= rcbNetwork.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_id"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("effective_date") != null)
                            effDate = new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("effective_date"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("term_date") != null)
                            termdate = new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("term_date"));
                        $find("<%= rdpEffectivedate.ClientID %>").set_selectedDate(effDate);
                        $find("<%= rdpNetTermDate.ClientID %>").set_selectedDate(termdate);
                        $find("<%= rtbNetworkStatus.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("network_status"))
                        document.getElementById("<%= hfProvCarrCredInfoId.ClientID %>").value = $find("<%= rgProviderCarrier.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_cred_info_id");
                    }
                    if (args.get_commandName() == "Delete") {
                        sender.get_masterTableView().clearSelectedItems();
                        sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].set_selected(true);
                        if (confirm("Are you sure you want to delete Network-" + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_code") + "?")) {
                            $find('<%= ralpProviderInfo.ClientID %>').show('<%= tblProviderInfo.ClientID %>');
                            networkMode = "DELETE";
                            providerSave = "N";
                            networkCredId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["prov_carr_cred_info_id"];
                            wsOnboarding.SaveNetworkInfo(networkMode, networkCredId, pm_res_cred_info_id, "", "", "", "","", SaveNetworkInfoSuccess, SaveNetworkInfoFailure);                            
                        }
                    }
                }
            }
            return false;
        }

        function GetNetworkSuccess(result) {
            var rgProviderCarrier = $find("<%= rgProviderCarrier.ClientID%>").get_masterTableView();
            if (result.length > 0) {
                if (result[0].ErrMsg == "SUCCESS") {                    
                    rgProviderCarrier.set_virtualItemCount(result[0].RowCount);
                    rgProviderCarrier.set_dataSource(result);
                    rgProviderCarrier.clearSelectedItems();
                    rgProviderCarrier.dataBind();
                    rgProviderCarrier_OnGridCreated($find("<%= rgProviderCarrier.ClientID %>"), '');
                    if (rgProviderCarrier.get_selectedItems().length == 0)
                        rgProviderCarrier.selectItem(rgProviderCarrier.get_dataItems()[0].get_element());                    
                }
                else {
                    $find('<%= ralpProviderInfo.ClientID %>').hide('<%= tblProviderInfo.ClientID %>');
                    alert(result[0].ErrMsg);
                }
            }
            else {
                $find('<%= ralpProviderInfo.ClientID %>').hide('<%= tblProviderInfo.ClientID %>');
                BindEmptyProviderCarrier();
                return false;
            }
            $find("<%= rwProviderInfo.ClientID %>").set_height(document.getElementById("<%= tblProviderInfo.ClientID %>").clientHeight + 90 + "px");
            $find("<%= rtbLastName.ClientID %>").focus();
            $find('<%= ralpProviderInfo.ClientID %>').hide('<%= tblProviderInfo.ClientID %>');
        }

        function BindEmptyProviderCarrier() {
            $find('<%= ralpProviderInfo.ClientID %>').hide('<%= tblProviderInfo.ClientID %>');
            var rgProviderCarrier = $find("<%= rgProviderCarrier.ClientID%>").get_masterTableView();
            rgProviderCarrier.clearSelectedItems();
            rgProviderCarrier.set_dataSource(new Array());
            rgProviderCarrier.dataBind();
            rgProviderCarrier_OnGridCreated($find("<%= rgProviderCarrier.ClientID %>"), '');
            $find("<%= rwProviderInfo.ClientID %>").set_height(document.getElementById("<%= tblProviderInfo.ClientID %>").clientHeight + 90 + "px");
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

        function rwProviderInfo_OnClientBeforeClose(sender, args) {
            if (clickedOk == "N") {
                var CAQHReattesDate = "", NxtReattestation = "", DateAdded = "", TermDate = "", CreStartDate = "";
                 var MedLicExpDate = "", DeaExpDate = "", CsrExpDate = "";
                if ($find("<%= rdpCAQHReattesDate.ClientID %>").get_selectedDate() != null)
                    CAQHReattesDate = $find("<%= rdpCAQHReattesDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpNxtReattestation.ClientID %>").get_selectedDate() != null)
                    NxtReattestation = $find("<%= rdpNxtReattestation.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpDateAdded.ClientID %>").get_selectedDate() != null)
                    DateAdded = $find("<%= rdpDateAdded.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpTermDate.ClientID %>").get_selectedDate() != null)
                    TermDate = $find("<%= rdpTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpCreStartDate.ClientID %>").get_selectedDate() != null)
                    CreStartDate = $find("<%= rdpCreStartDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if ($find("<%= rdpMedLicExpDate.ClientID %>").get_selectedDate() != null)
                MedLicExpDate = $find("<%= rdpMedLicExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                 if ($find("<%= rdpDeaExpDate.ClientID %>").get_selectedDate() != null)
                DeaExpDate = $find("<%= rdpDeaExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                 if ($find("<%= rdpCsrExpDate.ClientID %>").get_selectedDate() != null)
                CsrExpDate = $find("<%= rdpCsrExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                if (
                        ($find("<%= rtbLastName.ClientID %>").get_value() != $find("<%= rtbLastName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbFirstName.ClientID %>").get_value() != $find("<%= rtbFirstName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbTitle.ClientID %>").get_value() != $find("<%= rtbTitle.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbHCNPI.ClientID %>").get_value() != $find("<%= rtbHCNPI.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbSpecialty.ClientID %>").get_value() != $find("<%= rtbSpecialty.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbCAQHId.ClientID %>").get_value() != $find("<%= rtbCAQHId.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbCAQHUsername.ClientID %>").get_value() != $find("<%= rtbCAQHUsername.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbCAQHPassword.ClientID %>").get_value() != $find("<%= rtbCAQHPassword.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbStatus.ClientID %>").get_value() != $find("<%= rtbStatus.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbNotes.ClientID %>").get_value() != $find("<%= rtbNotes.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbTaxonamy.ClientID %>").get_value() != $find("<%= rtbTaxonamy.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbProvTxnGrpRecord.ClientID %>").get_value() != $find("<%= rtbProvTxnGrpRecord.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (CAQHReattesDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpCAQHReattesDate_wrapper").getAttribute("OldValue")) ||
                        (NxtReattestation != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpNxtReattestation_wrapper").getAttribute("OldValue")) ||
                        (DateAdded != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpDateAdded_wrapper").getAttribute("OldValue")) ||
                        (TermDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpTermDate_wrapper").getAttribute("OldValue")) ||
                        (CreStartDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpCreStartDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbMedLicNum.ClientID %>").get_value() != $find("<%= rtbMedLicNum.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (MedLicExpDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpMedLicExpDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbDeaLicNum.ClientID %>").get_value() != $find("<%= rtbDeaLicNum.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (DeaExpDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpDeaExpDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbCsrLicNum.ClientID %>").get_value() != $find("<%= rtbCsrLicNum.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (CsrExpDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpCsrExpDate_wrapper").getAttribute("OldValue"))
                        ) {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                    return false;
                }
            }
        }

        function removeCSSforProvTextbox() {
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

            $find("<%= rtbHCNPI.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbHCNPI.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbHCNPI.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbHCNPI.ClientID %>").updateCssClass();

            $find("<%= rtbSpecialty.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbSpecialty.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbSpecialty.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbSpecialty.ClientID %>").updateCssClass();

            $find("<%= rtbCAQHId.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbCAQHId.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbCAQHId.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbCAQHId.ClientID %>").updateCssClass();

            $find("<%= rtbCAQHUsername.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbCAQHUsername.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbCAQHUsername.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbCAQHUsername.ClientID %>").updateCssClass();

            $find("<%= rtbCAQHPassword.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbCAQHPassword.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbCAQHPassword.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbCAQHPassword.ClientID %>").updateCssClass();
            

            $find("<%= rtbStatus.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbStatus.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbStatus.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbStatus.ClientID %>").updateCssClass();

            $find("<%= rtbNotes.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbNotes.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbNotes.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbNotes.ClientID %>").updateCssClass();

            $find("<%= rtbTaxonamy.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbTaxonamy.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbTaxonamy.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbTaxonamy.ClientID %>").updateCssClass();

            $find("<%= rtbProvTxnGrpRecord.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbProvTxnGrpRecord.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbProvTxnGrpRecord.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbProvTxnGrpRecord.ClientID %>").updateCssClass();

            $find("<%= rtbMedLicNum.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbMedLicNum.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbMedLicNum.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbMedLicNum.ClientID %>").updateCssClass();

            $find("<%= rtbDeaLicNum.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbDeaLicNum.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbDeaLicNum.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbDeaLicNum.ClientID %>").updateCssClass();

            $find("<%= rtbCsrLicNum.ClientID %>").get_styles().EnabledStyle[0] = "background-color: White";
            $find("<%= rtbCsrLicNum.ClientID %>").get_styles().HoveredStyle[0] = "background-color: White";
            $find("<%= rtbCsrLicNum.ClientID %>").get_styles().FocusedStyle[0] = "background-color: White";
            $find("<%= rtbCsrLicNum.ClientID %>").updateCssClass();
            
            
            var rdpDateAdded = $find("<%= rdpDateAdded.ClientID %>" + "_dateInput");
            rdpDateAdded.get_styles().EnabledStyle[0] = "background-color: White";
            rdpDateAdded.get_styles().HoveredStyle[0] = "background-color: White";
            rdpDateAdded.get_styles().FocusedStyle[0] = "background-color: White";
            rdpDateAdded.updateCssClass();

            var rdpTermDate = $find("<%= rdpTermDate.ClientID %>" + "_dateInput");
            rdpTermDate.get_styles().EnabledStyle[0] = "background-color: White";
            rdpTermDate.get_styles().HoveredStyle[0] = "background-color: White";
            rdpTermDate.get_styles().FocusedStyle[0] = "background-color: White";
            rdpTermDate.updateCssClass();

            var rdpCreStartDate = $find("<%= rdpCreStartDate.ClientID %>" + "_dateInput");
            rdpCreStartDate.get_styles().EnabledStyle[0] = "background-color: White";
            rdpCreStartDate.get_styles().HoveredStyle[0] = "background-color: White";
            rdpCreStartDate.get_styles().FocusedStyle[0] = "background-color: White";
            rdpCreStartDate.updateCssClass();

            var rdpCAQHReattesDate = $find("<%= rdpCAQHReattesDate.ClientID %>" + "_dateInput");
            rdpCAQHReattesDate.get_styles().EnabledStyle[0] = "background-color: White";
            rdpCAQHReattesDate.get_styles().HoveredStyle[0] = "background-color: White";
            rdpCAQHReattesDate.get_styles().FocusedStyle[0] = "background-color: White";
            rdpCAQHReattesDate.updateCssClass();

            var rdpNxtReattestation = $find("<%= rdpNxtReattestation.ClientID %>" + "_dateInput");
            rdpNxtReattestation.get_styles().EnabledStyle[0] = "background-color: White";
            rdpNxtReattestation.get_styles().HoveredStyle[0] = "background-color: White";
            rdpNxtReattestation.get_styles().FocusedStyle[0] = "background-color: White";
            rdpNxtReattestation.updateCssClass();

            var rdpMedLicExpDate = $find("<%= rdpMedLicExpDate.ClientID %>" + "_dateInput");
            rdpMedLicExpDate.get_styles().EnabledStyle[0] = "background-color: White";
            rdpMedLicExpDate.get_styles().HoveredStyle[0] = "background-color: White";
            rdpMedLicExpDate.get_styles().FocusedStyle[0] = "background-color: White";
            rdpMedLicExpDate.updateCssClass();

            var rdpDeaExpDate = $find("<%= rdpDeaExpDate.ClientID %>" + "_dateInput");
            rdpDeaExpDate.get_styles().EnabledStyle[0] = "background-color: White";
            rdpDeaExpDate.get_styles().HoveredStyle[0] = "background-color: White";
            rdpDeaExpDate.get_styles().FocusedStyle[0] = "background-color: White";
            rdpDeaExpDate.updateCssClass();

            var rdpCsrExpDate = $find("<%= rdpCsrExpDate.ClientID %>" + "_dateInput");
            rdpCsrExpDate.get_styles().EnabledStyle[0] = "background-color: White";
            rdpCsrExpDate.get_styles().HoveredStyle[0] = "background-color: White";
            rdpCsrExpDate.get_styles().FocusedStyle[0] = "background-color: White";
            rdpCsrExpDate.updateCssClass();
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

        function rtbProvTitle_onkeydown(sender, event) {
            PreventBackSpace(sender, event);            
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbTitle", "rtbHCNPI")).focus();
                }, 10);
            }
        }

        function rtbHCNPI_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbHCNPI", "rtbSpecialty")).focus();
                }, 10);
            }
        }

        function rtbSpecialty_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbSpecialty", "rtbTaxonamy")).focus();
                }, 10);
            }
        }

        function rtbTaxonamy_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbTaxonamy", "rtbProvTxnGrpRecord")).focus();
                }, 10);
            }
        }

        function rtbProvTxnGrpRecord_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbProvTxnGrpRecord", "rdpDateAdded")).get_dateInput().focus();
                }, 10);
            }
        }

        function rdpProvDateAdded_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpDateAdded", "rdpTermDate")).focus();
                }, 10);
            }
        }

        function rdpTermDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpTermDate", "rdpCreStartDate")).focus();
                }, 10);
            }
        }

        function rdpCreStartDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpCreStartDate_dateInput", "rtbCAQHId")).focus();
                }, 10);
            }
        }

        function rtbCAQHId_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbCAQHId", "rtbCAQHUsername")).focus();
                }, 10);
            }
        }

        function rtbCAQHUsername_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbCAQHUsername", "rtbCAQHPassword")).focus();
                }, 10);
            }
        }

        function rtbCAQHPassword_onkeydown(sender, event) {
            PreventBackSpace(sender, event);            
            if ((!event.shiftKey) && (event.keyCode == 9)) {            
                setTimeout(function () {
                    $find(sender.id.replace("rtbCAQHPassword", "rtbStatus")).focus();
                }, 10);
            }
        }

        function rtbStatus_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbStatus", "rdpCAQHReattesDate")).get_dateInput().focus();
                }, 10);
            }
        }

        function rdpCAQHReattesDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpCAQHReattesDate", "rdpNxtReattestation")).focus();
                }, 10);
            }
        }

        function rdpNxtReattestation_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpNxtReattestation_dateInput", "rtbMedLicNum")).focus();
                }, 10);
            }
        }
        
        function rtbMedLicNum_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbMedLicNum", "rdpMedLicExpDate_dateInput")).focus();
                }, 10);
            }
        }


        function rdpMedLicExpDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpMedLicExpDate_dateInput", "rtbDeaLicNum")).focus();
                }, 10);
            }
        }

         function rtbDeaLicNum_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbDeaLicNum", "rdpDeaExpDate_dateInput")).focus();
                }, 10);
            }
        }

        function rdpDeaExpDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpDeaExpDate_dateInput", "rtbCsrLicNum")).focus();
                }, 10);
            }
        }

        function rtbCsrLicNum_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbCsrLicNum", "rdpCsrExpDate_dateInput")).focus();
                }, 10);
            }
        }

        function rdpCsrExpDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpCsrExpDate_dateInput", "rtbNotes")).focus();
                }, 10);
            }
        }

        function rtbNotes_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {                    
                    $find(sender.id.replace("rtbNotes", "rbProvSave")).focus();
                }, 10);
            }
        }

        function rbProvSave_onkeydown(sender, event) {
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {                    
                    $find(sender.id.replace("rbProvSave", "rbProvCancel")).focus();
                }, 10);
            }
        }

        //Network

        function rcbNetwork_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rcbNetwork", "rtbNetworkStatus")).focus();
                }, 10);
            }
        }

        function rtbNetworkStatus_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rtbNetworkStatus", "rdpEffectivedate")).get_dateInput().focus();
                }, 10);
            }
        }

        function rdpEffectivedate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpEffectivedate", "rdpNetTermDate")).focus();
                }, 10);
            }
        }

        function rdpNetTermDate_onkeydown(sender, event) {
            PreventBackSpace(sender, event);
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("rdpNetTermDate_dateInput", "rbProvSave")).focus();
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

        function rwProviderInfo_OnClientShow(sender, args) {
            if (document.getElementById("<%= hfContext.ClientID %>").value == "PROVIDER") {
                if (document.getElementById("<%= hfPmResId.ClientID %>").value != "") {         // For Provider Update
                    var username = '<%= Session("Username")%>';
                    $find('<%= ralpProviderInfo.ClientID %>').show('<%= tblProviderInfo.ClientID %>');
                    wsOnboarding.ShowSaveCancel(username, ShowProvSaveCancelSuccess, ShowSaveCancelFailure);
                    wsOnboarding.GetProviderInfo(document.getElementById("<%= hfPmResId.ClientID %>").value, document.getElementById("<%= hfHcId.ClientID %>").value, GetProviderInfoSuccess, GetProviderInfoFailure);
                    document.getElementById("<%= trnetworkgrid.ClientID %>").style.display = "";
                    document.getElementById("<%= trNetworkControls.ClientID %>").style.display = "none";
                    document.getElementById("<%= trrcbProvider.ClientID %>").style.display = "none";
                    providerSave = "Y";
                    providerControlsReadonlyFalse();
                }
                else {                                                                        // For Provider Insert
                    mode = "INSERT";
                    pm_res_cred_info_id = "";
                    providerSave = "Y";
                    pm_res_id = "";                    
                    document.getElementById("<%= trrcbProvider.ClientID %>").style.display = "";
                    $find("<%= rcbProvider.ClientID %>").get_inputDomElement().style.display = "";
                    $find("<%= rcbProvider.ClientID %>").enable();
                    $find("<%= rcbProvider.ClientID %>").set_text("");
                    $find("<%= rcbProvider.ClientID %>").set_value("");
                    $find("<%= rtbLastName.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbFirstName.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbTitle.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbHCNPI.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbSpecialty.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbTaxonamy.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    document.getElementById($find("<%= rdpCreStartDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    document.getElementById($find("<%= rdpDateAdded.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    document.getElementById($find("<%= rdpTermDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    $find("<%= rtbProvTxnGrpRecord.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbCAQHId.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbCAQHUsername.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbCAQHPassword.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbStatus.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    document.getElementById($find("<%= rdpCAQHReattesDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    document.getElementById($find("<%= rdpNxtReattestation.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    $find("<%= rtbMedLicNum.ClientID %>")._textBoxElement.setAttribute("OldValue", "");    
                    document.getElementById($find("<%= rdpMedLicExpDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");                
                    $find("<%= rtbDeaLicNum.ClientID %>")._textBoxElement.setAttribute("OldValue", "");    
                    document.getElementById($find("<%= rdpDeaExpDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");                
                    $find("<%= rtbCsrLicNum.ClientID %>")._textBoxElement.setAttribute("OldValue", "");    
                    document.getElementById($find("<%= rdpCsrExpDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");                
                    $find("<%= rtbNotes.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    document.getElementById("<%= trnetworkgrid.ClientID %>").style.display = "none";
                    document.getElementById("<%= trNetworkControls.ClientID %>").style.display = "none";
                    providerControlsReadonlyFalse();
                }
                $find("<%= rtbLastName.ClientID %>").set_value("");
                $find("<%= rtbFirstName.ClientID %>").set_value("");
                $find("<%= rtbTitle.ClientID %>").set_value("");
                $find("<%= rtbTaxonamy.ClientID %>").set_value("");
                $find("<%= rtbProvTxnGrpRecord.ClientID %>").set_value("");
                $find("<%= rtbCAQHId.ClientID %>").set_value("");
                $find("<%= rtbCAQHUsername.ClientID %>").set_value("");
                $find("<%= rtbCAQHPassword.ClientID %>").set_value("");
                $find("<%= rtbStatus.ClientID %>").set_value("");
                $find("<%= rtbNotes.ClientID %>").set_value("");
                $find("<%= rdpCreStartDate.ClientID %>").set_selectedDate(null);
                $find("<%= rdpDateAdded.ClientID %>").set_selectedDate(null);
                $find("<%= rdpTermDate.ClientID %>").set_selectedDate(null);
                $find("<%= rdpCAQHReattesDate.ClientID %>").set_selectedDate(null);
                $find("<%= rdpNxtReattestation.ClientID %>").set_selectedDate(null);
                $find("<%= rtbHCNPI.ClientID %>").set_value("");
                $find("<%= rtbSpecialty.ClientID %>").set_value("");
                $find("<%= rtbMedLicNum.ClientID %>").set_value("");
                $find("<%= rdpMedLicExpDate.ClientID %>").set_selectedDate(null);
                $find("<%= rtbDeaLicNum.ClientID %>").set_value("");
                $find("<%= rdpDeaExpDate.ClientID %>").set_selectedDate(null);
                $find("<%= rtbCsrLicNum.ClientID %>").set_value("");
                $find("<%= rdpCsrExpDate.ClientID %>").set_selectedDate(null);
                removeCSSforProvTextbox();
                $find("<%= rcbProvider.ClientID %>").get_inputDomElement().focus();
                var rfvProvider = document.getElementById($find("<%= rcbProvider.ClientID%>").get_id().replace("rcbProvider", "rfvProvider"));
                ValidatorEnable(rfvProvider, false);
                var rfvLastName = document.getElementById($find("<%= rtbLastName.ClientID%>").get_id().replace("rtbLastName", "rfvLastName"));
                ValidatorEnable(rfvLastName, false);
                var rfvFirstName = document.getElementById($find("<%= rtbFirstName.ClientID%>").get_id().replace("rtbFirstName", "rfvFirstName"));
                ValidatorEnable(rfvFirstName, false);
                var rfvTitle = document.getElementById($find("<%= rtbTitle.ClientID%>").get_id().replace("rtbTitle", "rfvTitle"));
                ValidatorEnable(rfvTitle, false);
                var rfvCredDate = document.getElementById($find("<%= rdpCreStartDate.ClientID%>").get_id().replace("rdpCreStartDate", "rfvCredDate"));
                ValidatorEnable(rfvCredDate, false);
            }
            else if (document.getElementById("<%= hfContext.ClientID %>").value == "NETWORK") {             // For Network Update
                wsOnboarding.GetProviderInfo(document.getElementById("<%= hfPmResId.ClientID %>").value, document.getElementById("<%= hfHcId.ClientID %>").value, GetProviderInfoSuccess, GetProviderInfoFailure);
                document.getElementById("<%= trrcbProvider.ClientID %>").style.display = "none";
                providerControlsReadonly();
                if (document.getElementById("<%= hfProvCarrCredInfoId.ClientID %>").value != "") {          
                    networkMode = "UPDATE";
                    document.getElementById("<%= trnetworkgrid.ClientID %>").style.display = "none";
                    document.getElementById("<%= trNetworkControls.ClientID %>").style.display = "";
                    document.getElementById("<%= trNetworkControls.ClientID %>").style.backgroundColor = "#CCFF99";
                    providerSave = "N";
                    networkCredId = document.getElementById("<%= hfProvCarrCredInfoId.ClientID %>").value;
                    $find("<%= rcbNetwork.ClientID %>").disable();
                    $find("<%= rdpEffectivedate.ClientID %>").get_dateInput().focus();
                }
                else {                                                                                      // For Network Insert
                    $find("<%= rcbNetwork.ClientID %>").get_inputDomElement().focus();
                    clearNetworkControls();
                    document.getElementById("<%= trnetworkgrid.ClientID %>").style.display = "none";
                }
                var rfvnetwork = document.getElementById($find("<%= rcbNetwork.ClientID%>").get_id().replace("rcbNetwork", "rfvnetwork"));
                ValidatorEnable(rfvnetwork, false);
            }
            $find("<%= rwProviderInfo.ClientID %>").set_height(document.getElementById("<%= tblProviderInfo.ClientID %>").clientHeight + 70 + "px");
        }

        function GetProviderInfoSuccess(result) {
            if (result.split("|")[0] != "SUCCESS") {
                alert(result.split("|")[1]);
                return false;
            }
            else {
                ActiveFlag = result.split("|")[30];
                $find("<%= rtbLastName.ClientID %>").set_value(result.split("|")[2]);
                $find("<%= rtbLastName.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[2]);
                $find("<%= rtbFirstName.ClientID %>").set_value(result.split("|")[3]);
                $find("<%= rtbFirstName.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[3]);
                $find("<%= rtbTitle.ClientID %>").set_value(result.split("|")[4]);
                $find("<%= rtbTitle.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[4]);
                $find("<%= rtbHCNPI.ClientID %>").set_value(result.split("|")[5]);
                $find("<%= rtbHCNPI.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[5]);
                $find("<%= rtbSpecialty.ClientID %>").set_value(result.split("|")[6]);
                $find("<%= rtbSpecialty.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[6]);
                if (result.split("|")[1] != "") {
                    var CAQHReattesDate = "", NxtReattestation = "", DateAdded = "", TermDate = "", CreStartDate = "";
                     var MedLicExpDate = "", DeaExpDate = "", CsrExpDate = "";
                    if (result.split("|")[10] != "")
                        CAQHReattesDate = new Date(result.split("|")[10]);
                    if (result.split("|")[11] != "")
                        NxtReattestation = new Date(result.split("|")[11]);
                    if (result.split("|")[13] != "")
                        DateAdded = new Date(result.split("|")[13]);
                    if (result.split("|")[14] != "")
                        TermDate = new Date(result.split("|")[14]);
                    if (result.split("|")[16] != "")
                        CreStartDate = new Date(result.split("|")[16]);

                    if (result.split("|")[25] != "")
                        MedLicExpDate = new Date(result.split("|")[25]);
                    if (result.split("|")[27] != "")
                        DeaExpDate = new Date(result.split("|")[27]);
                    if (result.split("|")[29] != "")
                        CsrExpDate = new Date(result.split("|")[29]);
                    
                    
                    $find("<%= rtbCAQHId.ClientID %>").set_value(result.split("|")[7]);
                    $find("<%= rtbCAQHId.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[7]);
                    $find("<%= rtbCAQHUsername.ClientID %>").set_value(result.split("|")[8]);
                    $find("<%= rtbCAQHUsername.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[8]);
                    $find("<%= rtbCAQHPassword.ClientID %>").set_value(result.split("|")[9]);
                    $find("<%= rtbCAQHPassword.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[9]);
                    $find("<%= rdpCAQHReattesDate.ClientID %>").set_selectedDate(CAQHReattesDate);
                    if (CAQHReattesDate != "")
                        document.getElementById($find("<%= rdpCAQHReattesDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", $find("<%= rdpCAQHReattesDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"));
                    else
                        document.getElementById($find("<%= rdpCAQHReattesDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", CAQHReattesDate);

                    $find("<%= rdpNxtReattestation.ClientID %>").set_selectedDate(NxtReattestation);
                    if (NxtReattestation != "")
                        document.getElementById($find("<%= rdpNxtReattestation.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", $find("<%= rdpNxtReattestation.ClientID %>").get_selectedDate().format("MM-dd-yyyy"));
                    else
                        document.getElementById($find("<%= rdpNxtReattestation.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", NxtReattestation);

                    $find("<%= rtbStatus.ClientID %>").set_value(result.split("|")[12]);
                    $find("<%= rtbStatus.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[12]);
                    $find("<%= rdpDateAdded.ClientID %>").set_selectedDate(DateAdded);
                    if (DateAdded != "")
                        document.getElementById($find("<%= rdpDateAdded.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", $find("<%= rdpDateAdded.ClientID %>").get_selectedDate().format("MM-dd-yyyy"));
                    else
                        document.getElementById($find("<%= rdpDateAdded.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", DateAdded);

                    $find("<%= rdpTermDate.ClientID %>").set_selectedDate(TermDate);
                    if (TermDate != "")
                        document.getElementById($find("<%= rdpTermDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", $find("<%= rdpTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"));
                    else
                        document.getElementById($find("<%= rdpTermDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", TermDate);

                    $find("<%= rtbNotes.ClientID %>").set_value(result.split("|")[15]);
                    $find("<%= rtbNotes.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[15]);
                    $find("<%= rdpCreStartDate.ClientID %>").set_selectedDate(CreStartDate);
                    if (CreStartDate != "")
                        document.getElementById($find("<%= rdpCreStartDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", $find("<%= rdpCreStartDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"));
                    else
                        document.getElementById($find("<%= rdpCreStartDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", CreStartDate);

                    $find("<%= rtbTaxonamy.ClientID %>").set_value(result.split("|")[17]);
                    $find("<%= rtbTaxonamy.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[17]);
                    $find("<%= rtbProvTxnGrpRecord.ClientID %>").set_value(result.split("|")[18]);
                    $find("<%= rtbProvTxnGrpRecord.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[18]);

                    $find("<%= rtbMedLicNum.ClientID %>").set_value(result.split("|")[24]);
                    $find("<%= rtbMedLicNum.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[24]);
                     $find("<%= rdpMedLicExpDate.ClientID %>").set_selectedDate(MedLicExpDate);
                    if (MedLicExpDate != "")
                        document.getElementById($find("<%= rdpMedLicExpDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", $find("<%= rdpMedLicExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"));
                    else
                        document.getElementById($find("<%= rdpMedLicExpDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", MedLicExpDate);

                     $find("<%= rtbDeaLicNum.ClientID %>").set_value(result.split("|")[26]);
                    $find("<%= rtbDeaLicNum.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[26]);
                     $find("<%= rdpDeaExpDate.ClientID %>").set_selectedDate(DeaExpDate);
                    if (DeaExpDate != "")
                        document.getElementById($find("<%= rdpDeaExpDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", $find("<%= rdpDeaExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"));
                    else
                        document.getElementById($find("<%= rdpDeaExpDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", DeaExpDate);

                    $find("<%= rtbCsrLicNum.ClientID %>").set_value(result.split("|")[28]);
                    $find("<%= rtbCsrLicNum.ClientID %>")._textBoxElement.setAttribute("OldValue", result.split("|")[28]);
                     $find("<%= rdpCsrExpDate.ClientID %>").set_selectedDate(CsrExpDate);
                    if (CsrExpDate != "")
                        document.getElementById($find("<%= rdpCsrExpDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", $find("<%= rdpCsrExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"));
                    else
                        document.getElementById($find("<%= rdpCsrExpDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", CsrExpDate);

                    
                    pm_res_cred_info_id = result.split("|")[1];
                    pm_res_id = result.split("|")[19];
                    grp_name = result.split("|")[20];
                    mode = "UPDATE";                    
                    wsOnboarding.GetNetwork(result.split("|")[1],"", GetNetworkSuccess);
                }
                else {
                    var rfvLastName = document.getElementById($find("<%= rtbLastName.ClientID%>").get_id().replace("rtbLastName", "rfvLastName"));
                    ValidatorEnable(rfvLastName, false);
                    var rfvFirstName = document.getElementById($find("<%= rtbFirstName.ClientID%>").get_id().replace("rtbFirstName", "rfvFirstName"));
                    ValidatorEnable(rfvFirstName, false);
                    var rfvTitle = document.getElementById($find("<%= rtbTitle.ClientID%>").get_id().replace("rtbTitle", "rfvTitle"));
                    ValidatorEnable(rfvTitle, false);
                    $find("<%= rtbTaxonamy.ClientID %>").set_value("");
                    $find("<%= rtbTaxonamy.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rdpCreStartDate.ClientID %>").set_selectedDate("");
                    document.getElementById($find("<%= rdpCreStartDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    $find("<%= rdpDateAdded.ClientID %>").set_selectedDate("");
                    document.getElementById($find("<%= rdpDateAdded.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    $find("<%= rdpTermDate.ClientID %>").set_selectedDate("");
                    document.getElementById($find("<%= rdpTermDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    $find("<%= rtbProvTxnGrpRecord.ClientID %>").set_value("");
                    $find("<%= rtbProvTxnGrpRecord.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbCAQHId.ClientID %>").set_value("");
                    $find("<%= rtbCAQHId.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbCAQHUsername.ClientID %>").set_value("");
                    $find("<%= rtbCAQHUsername.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbCAQHPassword.ClientID %>").set_value("");
                    $find("<%= rtbCAQHPassword.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rtbStatus.ClientID %>").set_value("");
                    $find("<%= rtbStatus.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rdpCAQHReattesDate.ClientID %>").set_selectedDate("");
                    document.getElementById($find("<%= rdpCAQHReattesDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    $find("<%= rdpNxtReattestation.ClientID %>").set_selectedDate("");
                    document.getElementById($find("<%= rdpNxtReattestation.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    $find("<%= rtbNotes.ClientID %>").set_value("");
                    $find("<%= rtbNotes.ClientID %>")._textBoxElement.setAttribute("OldValue", "");

                    $find("<%= rtbMedLicNum.ClientID %>").set_value("");
                    $find("<%= rtbMedLicNum.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rdpMedLicExpDate.ClientID %>").set_selectedDate("");
                    document.getElementById($find("<%= rdpMedLicExpDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    
                     $find("<%= rtbDeaLicNum.ClientID %>").set_value("");
                    $find("<%= rtbDeaLicNum.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rdpDeaExpDate.ClientID %>").set_selectedDate("");
                    document.getElementById($find("<%= rdpDeaExpDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    
                    $find("<%= rtbCsrLicNum.ClientID %>").set_value("");
                    $find("<%= rtbCsrLicNum.ClientID %>")._textBoxElement.setAttribute("OldValue", "");
                    $find("<%= rdpCsrExpDate.ClientID %>").set_selectedDate("");
                    document.getElementById($find("<%= rdpCsrExpDate.ClientID %>").get_element().id.replace("_dateInput", "") + "_wrapper").setAttribute("OldValue", "");
                    
                    pm_res_cred_info_id = "";
                    mode = "INSERT";
                    pm_res_id = result.split("|")[19];
                    document.getElementById("<%= trnetworkgrid.ClientID %>").style.display = "none";
                    BindEmptyProviderCarrier();                    
                    $find("<%= rwProviderInfo.ClientID %>").set_height(document.getElementById("<%= tblProviderInfo.ClientID %>").clientHeight + 50 + "px");
                }
                removeCSSforProvTextbox();
                document.getElementById("<%= hfHcCredInfoId.ClientID%>").value = result.split("|")[21];
                $find("<%= rtbSchoolContext.ClientID %>").set_value(result.split("|")[20]);
                $find("<%= rtbFacilityContext.ClientID %>").set_value(result.split("|")[23]);
                $find('<%= ralpProviderInfo.ClientID %>').hide('<%= tblProviderInfo.ClientID %>');
            }
        }

        function GetProviderInfoFailure(result) {
            $find('<%= ralpProviderInfo.ClientID %>').hide('<%= tblProviderInfo.ClientID %>');
            alert(result.get_message());
        }        

        function ShowProvSaveCancelSuccess(result) {
            if (result.split("|")[0] == "SUCCESS") {
                if (result.split("|")[1] != "1") {
                    //ucOnboardProviderInfo Controls
                    providerControlsReadonly();                    
                    document.getElementById("<%= tdProvSaveCancel.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdProvOK.ClientID %>").style.display = "";
                    $find("<%= rgProviderCarrier.ClientID %>").get_masterTableView().getColumnByUniqueName("AddEditCmdClmn").Display = "False";
                    $find("<%= rgProviderCarrier.ClientID %>").get_masterTableView().getColumnByUniqueName("DeleteNetwork").Display = "False";
                    $telerik.findElement($find("<%= rgProviderCarrier.ClientID %>").get_element(), "imgAddNetwork").style.display = "none";
                    $telerik.findElement($find("<%= rgProviderCarrier.ClientID %>").get_element(), "lnkAddnetwork").style.cursor = "default";
                    $telerik.findElement($find("<%= rgProviderCarrier.ClientID %>").get_element(), "lnkAddnetwork").innerHTML = "Network Details";
                }
                else {
                    providerControlsReadonlyFalse();
                }
            }
        }
        
        function ShowSaveCancelFailure(result) {
            alert(result.get_message());
        }

        function rcbNetwork_OnClientItemsRequesting(sender, args) {
            args.get_context()["pm_res_cred_info_id"] = pm_res_cred_info_id;
            args.get_context()["prov_ath_context"] = "PROVIDER";
        }

        function rcbProvider_OnClientItemsRequesting(sender, args) {
            args.get_context()["grp_id"] = document.getElementById("<%= hfGroupId.ClientID %>").value;
            args.get_context()["hc_cred_info_id"] = document.getElementById("<%= hfHcCredInfoId.ClientID %>").value;
        }

        function rcbProvider_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_value() != "") {
                $find("<%= rtbLastName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                $find("<%= rtbFirstName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("first_name"));
                $find("<%= rtbTitle.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("title"));
                $find("<%= rtbSpecialty.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("specialty"));
                $find("<%= rtbHCNPI.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("npi"));
                pm_res_id = sender.get_value();
            }
        }

        function rcbProvider_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
        }

        function rcbProvider_OnClientDropDownClosed(sender, args) {
            if (sender.get_value() == "") {
                pm_res_id = "";
                sender.set_text("");
                $find("<%= rtbLastName.ClientID %>").set_value("");
                $find("<%= rtbFirstName.ClientID %>").set_value("");
                $find("<%= rtbTitle.ClientID %>").set_value("");
                $find("<%= rtbSpecialty.ClientID %>").set_value("");
                $find("<%= rtbHCNPI.ClientID %>").set_value("");
            }
        }

        function rcbNetwork_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
        }

        function clearNetworkControls() {
            providerControlsReadonly();
            document.getElementById("<%= trnetworkgrid.ClientID %>").style.display = "none";
            document.getElementById("<%= trNetworkControls.ClientID %>").style.display = "";
            document.getElementById("<%= trNetworkControls.ClientID %>").style.backgroundColor = "#CCFF99";
            document.getElementById("<%= lblNetwork.ClientID %>").innerHTML = "[ Add Network ]";
            networkCredId = "";
            $find("<%= rcbNetwork.ClientID  %>").get_inputDomElement().focus();
            $find("<%= rcbNetwork.ClientID  %>").enable();
            $find("<%= rcbNetwork.ClientID  %>").set_text("");
            $find("<%= rcbNetwork.ClientID  %>").set_value("");
            $find("<%= rcbNetwork.ClientID %>").clearSelection();
            $find("<%= rcbNetwork.ClientID %>").get_items().clear();            
            $find("<%= rtbNetworkStatus.ClientID  %>").set_value("");
            $find("<%= rdpEffectivedate.ClientID %>").set_selectedDate("");
            $find("<%= rdpNetTermDate.ClientID %>").set_selectedDate("");
            providerSave = "N";
            networkMode = "INSERT";
        }

        function imgucCredNotes_OnClientClick(sender) {
            var rowindex = sender.parentNode.parentNode.rowIndex;
            $find("<%= rgProviderCarrier.ClientID %>").get_masterTableView().selectItem(rowindex - 1);
            var wf_carr_name = $find("<%= rgProviderCarrier.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_carr_name");
            var provider_name = $find("<%= rtbFirstName.ClientID %>").get_value() + " " + $find("<%= rtbLastName.ClientID %>").get_value();
            $find("ucOnboardCredNotes_rwucNotes_C_rtbNetwork").set_value(wf_carr_name);
            $find("ucOnboardCredNotes_rwucNotes_C_rtbCredProvider").set_value(provider_name);
            $find("ucOnboardCredNotes_rwucNotes").set_title("Manage Notes");
            $find("ucOnboardCredNotes_rwucNotes_C_rtbucCredSchool").set_value(grp_name);
            $find("ucOnboardCredNotes_rwucNotes_C_rtbucFacility").set_value($find("<%= rtbFacilityContext.ClientID %>").get_value());
            document.getElementById("<%= hfProvCarrCredInfoId.ClientID %>").value = $find("<%= rgProviderCarrier.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_cred_info_id");
            $find("ucOnboardCredNotes_rwucNotes").show();
            BindUCCredNotes("NETWORK", $find("<%= rgProviderCarrier.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("prov_carr_cred_info_id"), ActiveFlag);
            return false;
        }

        function rgProviderCarrier_OnRowDataBound(sender, args) {
            if (args.get_item().findElement("imgNetworkucCredNotes") != null)
                args.get_item().findElement("imgNetworkucCredNotes").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
            var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
            var imgNetworkucCredNotes = sender.get_masterTableView().getCellByColumnUniqueName(Row, "imgNetworkucCredNotes");
            if (args.get_dataItem().prov_notes_cnt != 'N')
                imgNetworkucCredNotes.style.backgroundColor = "#FFB6C1";
            else
                imgNetworkucCredNotes.style.backgroundColor = "";
            if (document.getElementById("<%= hfProvCarrCredInfoId.ClientID %>").value == args.get_item().get_dataItem().prov_carr_cred_info_id) {
                sender.get_masterTableView().selectItem(args.get_item().get_element());
            }
        }

        function imgucProviderRefresh_OnClientClick(sender) {
            var CAQHReattesDate = "", NxtReattestation = "", DateAdded = "", TermDate = "", CreStartDate = "";
            var MedLicExpDate = "", DeaExpDate = "", CsrExpDate = "";
            if ($find("<%= rdpCAQHReattesDate.ClientID %>").get_selectedDate() != null)
                CAQHReattesDate = $find("<%= rdpCAQHReattesDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpNxtReattestation.ClientID %>").get_selectedDate() != null)
                NxtReattestation = $find("<%= rdpNxtReattestation.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpDateAdded.ClientID %>").get_selectedDate() != null)
                DateAdded = $find("<%= rdpDateAdded.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpTermDate.ClientID %>").get_selectedDate() != null)
                TermDate = $find("<%= rdpTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpCreStartDate.ClientID %>").get_selectedDate() != null)
                CreStartDate = $find("<%= rdpCreStartDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpMedLicExpDate.ClientID %>").get_selectedDate() != null)
                MedLicExpDate = $find("<%= rdpMedLicExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpDeaExpDate.ClientID %>").get_selectedDate() != null)
                DeaExpDate = $find("<%= rdpDeaExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
            if ($find("<%= rdpCsrExpDate.ClientID %>").get_selectedDate() != null)
                CsrExpDate = $find("<%= rdpCsrExpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");

            if (
                        ($find("<%= rtbLastName.ClientID %>").get_value() != $find("<%= rtbLastName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbFirstName.ClientID %>").get_value() != $find("<%= rtbFirstName.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbTitle.ClientID %>").get_value() != $find("<%= rtbTitle.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbHCNPI.ClientID %>").get_value() != $find("<%= rtbHCNPI.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbSpecialty.ClientID %>").get_value() != $find("<%= rtbSpecialty.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbCAQHId.ClientID %>").get_value() != $find("<%= rtbCAQHId.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbCAQHUsername.ClientID %>").get_value() != $find("<%= rtbCAQHUsername.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbCAQHPassword.ClientID %>").get_value() != $find("<%= rtbCAQHPassword.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbStatus.ClientID %>").get_value() != $find("<%= rtbStatus.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbNotes.ClientID %>").get_value() != $find("<%= rtbNotes.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbTaxonamy.ClientID %>").get_value() != $find("<%= rtbTaxonamy.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        ($find("<%= rtbProvTxnGrpRecord.ClientID %>").get_value() != $find("<%= rtbProvTxnGrpRecord.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (CAQHReattesDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpCAQHReattesDate_wrapper").getAttribute("OldValue")) ||
                        (NxtReattestation != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpNxtReattestation_wrapper").getAttribute("OldValue")) ||
                        (DateAdded != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpDateAdded_wrapper").getAttribute("OldValue")) ||
                        (TermDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpTermDate_wrapper").getAttribute("OldValue")) ||
                        (CreStartDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpCreStartDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbMedLicNum.ClientID %>").get_value() != $find("<%= rtbMedLicNum.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (MedLicExpDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpMedLicExpDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbDeaLicNum.ClientID %>").get_value() != $find("<%= rtbDeaLicNum.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (DeaExpDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpDeaExpDate_wrapper").getAttribute("OldValue")) ||
                        ($find("<%= rtbCsrLicNum.ClientID %>").get_value() != $find("<%= rtbCsrLicNum.ClientID %>")._textBoxElement.getAttribute("OldValue")) ||
                        (CsrExpDate != document.getElementById("ucOnboardProviderInfo_rwProviderInfo_C_rdpCsrExpDate_wrapper").getAttribute("OldValue"))
                        ) {
                alert("Please save or cancel the changes");
                return false;
            }
            else {
                $find('<%= ralpProviderInfo.ClientID %>').show('<%= tblProviderInfo.ClientID %>');
                wsOnboarding.GetNetwork(pm_res_cred_info_id, "", GetNetworkSuccess);                
                return false;
            }
        }
    </script>
</telerik:RadScriptBlock>
