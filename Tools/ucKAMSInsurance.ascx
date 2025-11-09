<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucKAMSInsurance.ascx.vb" Inherits="Tools_ucKAMSInsurance" %>
<telerik:RadAjaxLoadingPanel ID="ralpKAMSInsurance" runat="server">
</telerik:RadAjaxLoadingPanel>
<div id="divInsInfo" runat="server">
    <telerik:RadScriptBlock ID="rsbSupBillFiles" runat="server">
        <script type="text/javascript" language="javascript">
            var studentName = "";
            function ucKAMSInsLoad(hfStudentName) {
                studentName = hfStudentName;
                $find("<%= ralpKAMSInsurance.ClientID%>").show("<%= tblInsurance.ClientID%>");
                $find("<%= rcbInsurance.ClientID %>").set_text("");
                $find("<%= rcbInsurance.ClientID %>").set_value("");
                $find("<%= rcbInsurance.ClientID %>").clearSelection();
                $find("<%= rcbInsurance.ClientID %>").clearItems(); 
                document.getElementById("<%=ChkCounselFlag.ClientID%>").checked = false;
                document.getElementById("<%=ChkPreAuthReqFlag.ClientID%>").checked = false;
                document.getElementById("<%=ChkReferralFlag.ClientID%>").checked = false;
                document.getElementById("<%=ChkHipaaFlag.ClientID%>").checked = false;
                document.getElementById("<%=ChkMedSignedFlag.ClientID%>").checked = false;
                $find("<%= rtbNotes.ClientID%>").set_value("");
                $find("<%= rcbInsurance.ClientID %>").requestItems();
                document.getElementById("<%=hfStuInsInfoID.ClientID%>").value = $find("<%= rcbInsurance.ClientID %>").get_value()
            }
            function rcbInsurance_OnClientItemsRequesting(sender, args) {
                args.get_context()["stuid"] = document.getElementById("<%=hfBillStuId.ClientID%>").value;
            }
            function rcbInsurance_OnClientItemsRequested(sender, args) {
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
                    alert("No Insurance Info available for " + studentName);
                }
                $find("<%= ralpKAMSInsurance.ClientID%>").hide("<%= tblInsurance.ClientID%>");
            }

            function rcbInsurance_OnClientSelectedIndexChanged(sender) {
                $find("<%= ralpKAMSInsurance.ClientID%>").show("<%= tblInsurance.ClientID%>");
                document.getElementById("<%=hfStuInsInfoID.ClientID%>").value = $find("<%= rcbInsurance.ClientID %>").get_value();
                wsPMSystem.GetInsInfo($find("<%=rcbInsurance.ClientID%>").get_value(), FuncSuccess, FuncFailure);
                return false;
            }

            function FuncSuccess(InsResult) {
                document.getElementById("<%=lblTxtInsCarrier.ClientID%>").innerHTML = InsResult[0].InsCarrier;
                if (InsResult[0].address_1 == null)
                    document.getElementById("<%=lblTxtAddress1.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtAddress1.ClientID%>").innerHTML = InsResult[0].address_1;
                if (InsResult[0].address_2 == null)
                    document.getElementById("<%=lblTxtAddress2.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtAddress2.ClientID%>").innerHTML = InsResult[0].address_2;
                if (InsResult[0].city == null)
                    document.getElementById("<%=lblTxtCity.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtCity.ClientID%>").innerHTML = InsResult[0].city;

                if (InsResult[0].state == null)
                    document.getElementById("<%=lblTxtState.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtState.ClientID%>").innerHTML = InsResult[0].state;

                if (InsResult[0].zip == null)
                    document.getElementById("<%=lblTxtZip.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtZip.ClientID%>").innerHTML = InsResult[0].zip;
                document.getElementById("<%=lblTxtInsCategory.ClientID%>").innerHTML = InsResult[0].insurance_category;

                if (InsResult[0].group_number == null)
                    document.getElementById("<%=lblTxtGroupNumber.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtGroupNumber.ClientID%>").innerHTML = InsResult[0].group_number;

                if (InsResult[0].effective_date == null)
                    document.getElementById("<%=lblTxtEffDate.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtEffDate.ClientID%>").innerHTML = InsResult[0].effective_date;

                if (InsResult[0].expiration_date == null)
                    document.getElementById("<%=lblTxtExpDate.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtExpDate.ClientID%>").innerHTML = InsResult[0].expiration_date;

                if (InsResult[0].counsel_flag == "Y")
                    document.getElementById("<%=ChkCounselFlag.ClientID%>").checked = true;
                else
                    document.getElementById("<%=ChkCounselFlag.ClientID%>").checked = false;

                if (InsResult[0].auth_flag == "Y")
                    document.getElementById("<%=ChkPreAuthReqFlag.ClientID%>").checked = true;
                else
                    document.getElementById("<%=ChkPreAuthReqFlag.ClientID%>").checked = false;

                if (InsResult[0].ref_flag == "Y")
                    document.getElementById("<%=ChkReferralFlag.ClientID%>").checked = true;
                else
                    document.getElementById("<%=ChkReferralFlag.ClientID%>").checked = false;

                if (InsResult[0].carrier_phone == null)
                    document.getElementById("<%=lblTxtBenefitNo.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtBenefitNo.ClientID%>").innerHTML = InsResult[0].carrier_phone;

                if (InsResult[0].status_phone == null)
                    document.getElementById("<%=lblTxtStatusNo.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtStatusNo.ClientID%>").innerHTML = InsResult[0].status_phone;

                if (InsResult[0].pre_auth_phone == null)
                    document.getElementById("<%=lblTxtPreAuthNo.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtPreAuthNo.ClientID%>").innerHTML = InsResult[0].pre_auth_phone;

                if (InsResult[0].relationship == null)
                    document.getElementById("<%=lblTxtRelationship.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtRelationship.ClientID%>").innerHTML = InsResult[0].relationship;

                if (InsResult[0].primary_dob == null)
                    document.getElementById("<%=lblTxtDOB.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtDOB.ClientID%>").innerHTML = InsResult[0].primary_dob;

                document.getElementById("<%=lblTxtFirstNAme.ClientID%>").innerHTML = InsResult[0].primary_name;

                if (InsResult[0].gender == null)
                    document.getElementById("<%=lblTxtGender.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtGender.ClientID%>").innerHTML = InsResult[0].gender;
                if (InsResult[0].primary_ssn == null)
                    document.getElementById("<%=lblTxtSSN.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtSSN.ClientID%>").innerHTML = InsResult[0].primary_ssn;

                if (InsResult[0].pri_address_1 == null)
                    document.getElementById("<%=lblTxtSubAddress1.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtSubAddress1.ClientID%>").innerHTML = InsResult[0].pri_address_1;

                if (InsResult[0].pri_address_2 == null)
                    document.getElementById("<%=lblTxtSubAddress2.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtSubAddress2.ClientID%>").innerHTML = InsResult[0].pri_address_2;

                if (InsResult[0].pri_city == null)
                    document.getElementById("<%=lblTxtSubCity.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtSubCity.ClientID%>").innerHTML = InsResult[0].pri_city;

                if (InsResult[0].pri_state == null)
                    document.getElementById("<%=lblTxtSubState.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtSubState.ClientID%>").innerHTML = InsResult[0].pri_state;

                if (InsResult[0].pri_zip == null)
                    document.getElementById("<%=lblTxtSubZip.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=lblTxtSubZip.ClientID%>").innerHTML = InsResult[0].pri_zip;

                if (InsResult[0].notes == null)
                    document.getElementById("<%=rtbNotes.ClientID%>").innerHTML = "";
                else
                    document.getElementById("<%=rtbNotes.ClientID%>").innerHTML = InsResult[0].notes;

                if (InsResult[0].hipaa_flag == "Y")
                    document.getElementById("<%=ChkHipaaFlag.ClientID%>").checked = true;
                else
                    document.getElementById("<%=ChkHipaaFlag.ClientID%>").checked = false;

                if (InsResult[0].med_signed_flag == "Y")
                    document.getElementById("<%=ChkMedSignedFlag.ClientID%>").checked = true;
                else
                    document.getElementById("<%=ChkMedSignedFlag.ClientID%>").checked = false;

                $find("<%= ralpKAMSInsurance.ClientID%>").hide("<%= tblInsurance.ClientID%>");

            }
            function FuncFailure(InsError) {
                $find("<%= ralpKAMSInsurance.ClientID%>").hide("<%= tblInsurance.ClientID%>");
                alert(InsError.get_mesage());
            }   
        </script>
    </telerik:RadScriptBlock>
    <table id="tblInsurance" runat="server">
        <tr>
            <td>
                <table border="0" style="margin-left: 2px; width: 740px;">
                    <tr>
                        <td style="white-space: nowrap; width: 20%;">
                            <asp:Label ID="lblInsurance" runat="server" Text="Policy Number:"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox ID="rcbInsurance" runat="server"
                                ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true" AutoPostBack="false"
                                TabIndex="4" DataTextField="insurance_name" Width="300px" EmptyMessage="Select" OnClientItemsRequesting="rcbInsurance_OnClientItemsRequesting"
                                DataValueField="stu_ins_info_id" HighlightTemplatedItems="true" OnClientItemsRequested="rcbInsurance_OnClientItemsRequested"
                                OnClientSelectedIndexChanged="rcbInsurance_OnClientSelectedIndexChanged">
                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetInsurance">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td style="width: 3%;"></td>
                        <td style="width: 15%;">
                            <asp:Label ID="lblInsCarrier" runat="server" Text="Carrier Name:"></asp:Label>
                        </td>
                        <td style="width: 20%;">
                            <asp:Label ID="lblTxtInsCarrier" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                </table>
                <div>
                    <hr />
                </div>
                <table border="0" style="margin-left: 2px; width: 740px;">
                    <tr>
                        <td style="white-space: nowrap; width: 20%;">
                            <asp:Label ID="lblAddress1" runat="server" Text="Address 1: "></asp:Label>
                        </td>
                        <td style="width: 25%;">
                            <asp:Label ID="lblTxtAddress1" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="width: 20%;"></td>
                        <td style="width: 20%;">
                            <asp:Label ID="lblAddress2" runat="server" Text="Address 2:"></asp:Label>
                        </td>
                        <td style="width: 30%;">
                            <asp:Label ID="lblTxtAddress2" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap; width: 20%;">
                            <asp:Label ID="lblCity" runat="server" Text="City: "></asp:Label>
                        </td>
                        <td style="width: 25%;">
                            <asp:Label ID="lblTxtCity" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="width: 20%;"></td>
                        <td style="width: 20%;">
                            <asp:Label ID="lblState" runat="server" Text="State:"></asp:Label>
                        </td>
                        <td style="width: 30%;">
                            <asp:Label ID="lblTxtState" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap; width: 20%;">
                            <asp:Label ID="lblZip" runat="server" Text="Zip: "></asp:Label>
                        </td>
                        <td style="width: 25%;">
                            <asp:Label ID="lblTxtZip" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                </table>
                <div>
                    <hr />
                </div>
                <table border="0" style="margin-left: 2px; width: 740px;">
                    <tr>
                        <td style="white-space: nowrap; width: 20%;">
                            <asp:Label ID="lblInsCategory" runat="server" Text="Insurance Priority:"></asp:Label>
                        </td>
                        <td style="width: 25%;">
                            <asp:Label ID="lblTxtInsCategory" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="width: 20%;"></td>
                        <td style="width: 20%;">
                            <asp:Label ID="lblGroupNumber" runat="server" Text="Group Number:"></asp:Label>
                        </td>
                        <td style="width: 30%;">
                            <asp:Label ID="lblTxtGroupNumber" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap; width: 20%;">
                            <asp:Label ID="lblEffDate" runat="server" Text="Effective Date:"></asp:Label>
                        </td>
                        <td style="width: 25%;">
                            <asp:Label ID="lblTxtEffDate" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="width: 20%;"></td>
                        <td style="width: 20%;">
                            <asp:Label ID="lblExpDate" runat="server" Text="Expiration Date:"></asp:Label>
                        </td>
                        <td style="width: 30%;">
                            <asp:Label ID="lblTxtExpDate" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap; width: 10%;">
                            <asp:Label ID="lblCounselFlag" runat="server" Text="Counsel Carrier Only?"></asp:Label>
                        </td>
                        <td style="width: 17%;">
                            <asp:CheckBox ID="ChkCounselFlag" Checked="false" runat="server" />
                        </td>
                        <td style="width: 10%;"></td>
                        <td>
                            <asp:Label ID="lblPreAuthReqFlag" runat="server" Text="Pre Auth Req?"></asp:Label>
                        </td>
                        <td>
                            <asp:CheckBox ID="ChkPreAuthReqFlag" Checked="false" runat="server" />
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap; width: 15%;">
                            <asp:Label ID="lblReferralFlag" runat="server" Text="Referral Req? "></asp:Label>
                        </td>
                        <td style="width: 20%;">
                            <asp:CheckBox ID="ChkReferralFlag" Checked="false" runat="server" />
                        </td>
                    </tr>

                </table>
                <div>
                    <hr />
                </div>
                <table border="0" style="margin-left: 2px; width: 740px;">
                    <tr>
                        <td style="white-space: nowrap; width: 18%;">
                            <asp:Label ID="lblPhoneNo" runat="server" Text="Phone Numbers: "></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap; width: 10%;">
                            <asp:Label ID="lblBenefitNo" runat="server" Text="Benefit"></asp:Label>
                        </td>
                        <td style="width: 15%;">
                            <asp:Label ID="lblTxtBenefitNo" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="width: 5%;"></td>
                        <td style="width: 10%;">
                            <asp:Label ID="lblStatusNo" runat="server" Text="Status"></asp:Label>
                        </td>
                        <td style="width: 20%;">
                            <asp:Label ID="lblTxtStatusNo" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="width: 5%;"></td>
                        <td style="width: 10%;">
                            <asp:Label ID="lblPreAuthNo" runat="server" Text="Pre Auth"></asp:Label>
                        </td>
                        <td style="width: 20%;">
                            <asp:Label ID="lblTxtPreAuthNo" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                </table>
                <div>
                    <hr />
                </div>
                <table border="0" style="margin-left: 2px; width: 740px;">
                    <tr>
                        <td style="white-space: nowrap; width: 18%;">
                            <asp:Label ID="lblSubscriber" runat="server" Text="Subscriber Details: "></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap; width: 20%;">
                            <asp:Label ID="lblRelationship" runat="server" Text="Relationship:"></asp:Label>
                        </td>
                        <td style="width: 25%;">
                            <asp:Label ID="lblTxtRelationship" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="width: 20%;"></td>
                        <td style="width: 20%;">
                            <asp:Label ID="lblDOB" runat="server" Text="Date of Birth:"></asp:Label>
                        </td>
                        <td style="width: 30%;">
                            <asp:Label ID="lblTxtDOB" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap; width: 20%;">
                            <asp:Label ID="lblFirstName" runat="server" Text="First Name:"></asp:Label>
                        </td>
                        <td style="width: 25%;">
                            <asp:Label ID="lblTxtFirstNAme" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="width: 20%;"></td>
                        <td style="width: 20%;">
                            <asp:Label ID="lblLastName" runat="server" Text="Last Name:"></asp:Label>
                        </td>
                        <td style="width: 30%;">
                            <asp:Label ID="lblTxtLastName" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap; width: 20%;">
                            <asp:Label ID="lblGender" runat="server" Text="Gender:"></asp:Label>
                        </td>
                        <td style="width: 25%;">
                            <asp:Label ID="lblTxtGender" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="width: 20%;"></td>
                        <td style="width: 20%;">
                            <asp:Label ID="lblSSN" runat="server" Text="SSN:"></asp:Label>
                        </td>
                        <td style="width: 30%;">
                            <asp:Label ID="lblTxtSSN" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap; width: 20%;">
                            <asp:Label ID="lblSubAddress1" runat="server" Text="Address 1:"></asp:Label>
                        </td>
                        <td style="width: 25%;">
                            <asp:Label ID="lblTxtSubAddress1" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="width: 20%;"></td>
                        <td style="width: 20%;">
                            <asp:Label ID="lblSubAddress2" runat="server" Text="Address 2:"></asp:Label>
                        </td>
                        <td style="width: 30%;">
                            <asp:Label ID="lblTxtSubAddress2" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap; width: 20%;">
                            <asp:Label ID="lblSubCity" runat="server" Text="City:"></asp:Label>
                        </td>
                        <td style="width: 25%;">
                            <asp:Label ID="lblTxtSubCity" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="width: 20%;"></td>
                        <td style="width: 20%;">
                            <asp:Label ID="lblSubState" runat="server" Text="State:"></asp:Label>
                        </td>
                        <td style="width: 30%;">
                            <asp:Label ID="lblTxtSubState" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap; width: 20%;">
                            <asp:Label ID="lblSubZip" runat="server" Text="Zip:"></asp:Label>
                        </td>
                        <td style="width: 25%;">
                            <asp:Label ID="lblTxtSubZip" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                </table>
                <div>
                    <hr />
                </div>
                <table border="0" style="margin-left: 2px; width: 740px;">
                    <tr style="vertical-align: middle;">
                        <td style="white-space: nowrap; width: 20%;">
                            <asp:Label ID="lblHipaaFlag" runat="server" Text="HIPAA/FERPA release on file?"></asp:Label>
                        </td>
                        <td style="width: 20%;">
                            <asp:CheckBox ID="ChkHipaaFlag" Checked="false" runat="server" />
                        </td>
                        <td style="width: 24%;"></td>
                        <td style="width: 25%;">
                            <asp:Label ID="lblMedSignedFlag" runat="server" Text="Medical Release form signed?"></asp:Label>
                        </td>
                        <td style="width: 20%;">
                            <asp:CheckBox ID="ChkMedSignedFlag" Checked="false" runat="server" />
                        </td>
                    </tr>
                </table>
                <div>
                    <hr />
                </div>
                <table border="0" style="margin-left: 2px; width: 740px;">
                    <tr>
                        <td style="white-space: nowrap; width: 20%;">
                            <asp:Label ID="lblNotes" runat="server" Text="Notes:"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <telerik:RadTextBox ID="rtbNotes" TextMode="MultiLine" runat="server" Width="750px" Height="75px"></telerik:RadTextBox>                            
                        </td>
                        <td style="width: 2%"></td>
                        <td>

                            <telerik:RadButton ID="ImgFront" ButtonType="LinkButton" runat="server" Width="200px" Text="Insurance Card Front Image" OnClick="ImgFront_Click">
                            </telerik:RadButton>

                            <telerik:RadButton ID="ImgBack" ButtonType="LinkButton" runat="server" Width="200px" Style="margin-top: 2px;" OnClick="ImgBack_Click" Text="Insurance Card Back Image">
                            </telerik:RadButton>
                        </td>
                    </tr>
                     <tr>
                       <td align="center">
                           <asp:Label ID="lblError" runat="server" ForeColor="Red" BackColor="White">
                           </asp:Label>
                       </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <asp:HiddenField ID="hfBillStuId" runat="server" />
                <asp:HiddenField ID="hfStudentName" runat="server" />
                <asp:HiddenField ID="hfStuInsInfoID" runat="server" />
            </td>
        </tr>
    </table>
</div>
