<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucBenefitVerification.ascx.vb"
    Inherits="Tools_ucBenefitVerification" %>
<asp:HiddenField ID="hfShow" runat="server" />
<telerik:RadScriptBlock ID="rsbBenifit" runat="server">
    <script language="javascript" type="text/javascript">

        function ucBenefitVerification(custCallID, windowID) {
            document.getElementById("<%= hfCustBeneFitId.ClientID %>").value = custCallID;
            $find(windowID).show();
            document.getElementById("<%= btnHidderMore.ClientID %>").click();
            return false;
        }

        function rcbRespCode_OnClientSelectedIndexChanged(sender, eventArgs) {
            var rcbResp = sender.get_id();
            var senderID = sender.get_element().id;
            var lblDesc = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
            document.getElementById(senderID.replace("rcbRespCode", "lblDescriptions")).innerHTML = lblDesc
        }

        function rgBenefit_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (110 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = (110 * 0.67) + "px";
            }
        }

        function rcbBenCode_OnClientSelectedIndexChanged(sender, args) {
            var rcbBenCode = $find(sender.get_id());
            var rcbAccLevel = $find(sender.get_id().replace("rcbBenCode", "rcbAccLevel"));
            var rtbCopay = $find(sender.get_id().replace("rcbBenCode", "rtbCopay"));
            var rtbDeduct = $find(sender.get_id().replace("rcbBenCode", "rtbDeduct"));
            var rtbCo = $find(sender.get_id().replace("rcbBenCode", "rtbCo"));
            var rtbOOP = $find(sender.get_id().replace("rcbBenCode", "rtbOOP"));
            var rtbMaxLimits = $find(sender.get_id().replace("rcbBenCode", "rtbMaxLimits"));

            if (rcbBenCode.get_value() != "" && rcbAccLevel.get_value() != "") {
                wsBackStage.GetbenCodeValue(rcbBenCode.get_value(), rcbAccLevel.get_value(), document.getElementById('<%=hfPtyId.ClientID %>').value, getSuccess, getFailure)
            }
            return false;


            function getSuccess(result) {
                var BenfitValue = result.split("|");
                rtbCopay.set_value(BenfitValue[0]);
                rtbDeduct.set_value(BenfitValue[1]);
                rtbCo.set_value(BenfitValue[2]);
                rtbOOP.set_value(BenfitValue[3]);
                rtbMaxLimits.set_value(BenfitValue[4]);

                if (BenfitValue[5] != " ") {
                    alert(BenfitValue[5]);
                }

            }

            function getFailure(result) {
                alert(result.get_message());
            }
        }

        function rcbAccLevel_OnClientSelectedIndexChanged(sender, args) {
            var rcbAccLevel = $find(sender.get_id());
            var rcbBenCode = $find(sender.get_id().replace("rcbAccLevel", "rcbBenCode"));
            var rtbCopay = $find(sender.get_id().replace("rcbAccLevel", "rtbCopay"));
            var rtbDeduct = $find(sender.get_id().replace("rcbAccLevel", "rtbDeduct"));
            var rtbCo = $find(sender.get_id().replace("rcbAccLevel", "rtbCo"));
            var rtbOOP = $find(sender.get_id().replace("rcbAccLevel", "rtbOOP"));
            var rtbMaxLimits = $find(sender.get_id().replace("rcbAccLevel", "rtbMaxLimits"));

            if (rcbAccLevel.get_value() != "" && rcbBenCode.get_value() != "") {
                wsBackStage.GetbenCodeValue(rcbBenCode.get_value(), rcbAccLevel.get_value(), document.getElementById('<%=hfPtyId.ClientID %>').value, getSuccess, getFailure)

            }
            return false;


            function getSuccess(result) {
                var BenfitValue = result.split("|");
                rtbCopay.set_value(BenfitValue[0]);
                rtbDeduct.set_value(BenfitValue[1]);
                rtbCo.set_value(BenfitValue[2]);
                rtbOOP.set_value(BenfitValue[3]);
                rtbMaxLimits.set_value(BenfitValue[4]);

                if (BenfitValue[5] != " ") {
                    alert(BenfitValue[5]);
                }

            }

            function getFailure(result) {
                alert(result.get_message());
            }
        }

        function rcbSuggBenCode_OnClientSelectedIndexChanged(sender, args) {
            var rcbSuggBenCode = $find(sender.get_id());
            var rcbAccLevel = $find(sender.get_id().replace("rcbSuggBenCode", "rcbAccLevel"));
            var rtbCopay = $find(sender.get_id().replace("rcbSuggBenCode", "rtbCopay"));
            var rtbDeduct = $find(sender.get_id().replace("rcbSuggBenCode", "rtbDeduct"));
            var rtbCo = $find(sender.get_id().replace("rcbSuggBenCode", "rtbCo"));
            var rtbOOP = $find(sender.get_id().replace("rcbSuggBenCode", "rtbOOP"));
            var rtbMaxLimits = $find(sender.get_id().replace("rcbSuggBenCode", "rtbMaxLimits"));

            if (rcbSuggBenCode.get_value() != "" && rcbAccLevel.get_value() != "") {
                wsBackStage.GetbenCodeValue(rcbBenCode.get_value(), rcbAccLevel.get_value(), document.getElementById('<%=hfPtyId.ClientID %>').value, getSuccess, getFailure)

            }
            return false;


            function getSuccess(result) {
                var BenfitValue = result.split("|");
                rtbCopay.set_value(BenfitValue[0]);
                rtbDeduct.set_value(BenfitValue[1]);
                rtbCo.set_value(BenfitValue[2]);
                rtbOOP.set_value(BenfitValue[3]);
                rtbMaxLimits.set_value(BenfitValue[4]);

                if (BenfitValue[5] != " ") {
                    alert(BenfitValue[5]);
                }

            }

            function getFailure(result) {
                alert(result.get_message());
            }
        }

        function rcbPosCode_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function rcbAccLevel_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function rcbBenCode_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function rcbRespCode_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function rcbSuggBenCode_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }
    </script>
</telerik:RadScriptBlock>
<table id="tblBenefitVerification" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <asp:HiddenField ID="hfCustBeneFitId" runat="server" />
            <asp:HiddenField ID="hfBenVerId" runat="server" />
            <asp:HiddenField ID="hfPtyID" runat="server" />
            <asp:HiddenField ID="hfEmpPtyId" runat="server" />
            <asp:HiddenField ID="hfProcCode" runat="server" />
            <asp:HiddenField ID="hfPosCode" runat="server" />
            <asp:HiddenField ID="hfDxCodes" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgBenefit" runat="server" DataSourceID="edsBenefitVerifications"
                GridLines="None" AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                Width="100%">
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <Scrolling AllowScroll="true" FrozenColumnsCount="2" UseStaticHeaders="true" />
                    <ClientEvents OnGridCreated="rgBenefit_OnGridCreated" />
                </ClientSettings>
                <MasterTableView DataSourceID="edsBenefitVerifications" AutoGenerateColumns="false"
                    EditMode="InPlace" CommandItemDisplay="Top" DataKeyNames="BEN_VER_ID">
                    <CommandItemSettings AddNewRecordText="Add Benefit Verification" />
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter BenefitEditColumn column"
                            InsertText="Save" UpdateText="Update" HeaderButtonType="PushButton" UniqueName="BenefitEditColumn">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="QUESTION" FilterControlAltText="Filter QUESTION column"
                            HeaderText="Question" SortExpression="QUESTION" UniqueName="QUESTION">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbQuestn" runat="server" Style="text-transform: uppercase"
                                    MaxLength="60" Resize="None" Text='<%# Bind("QUESTION") %>' Width="90%" TabIndex="71">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblQuestn" runat="server" SkinID="NoBold" Text='<%# Eval("QUESTION") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="180px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="180px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ENTERED_PROC_CODE" FilterControlAltText="Filter ENTERED_PROC_CODE column"
                            HeaderText="Proc Code" SortExpression="ENTERED_PROC_CODE" UniqueName="ENTERED_PROC_CODE">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbProcCode" runat="server" Style="text-transform: uppercase"
                                    MaxLength="10" Resize="None" Text='<%# Bind("ENTERED_PROC_CODE") %>' Width="100%"
                                    TabIndex="72">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblProcCode" runat="server" SkinID="NoBold" Text='<%# Eval("ENTERED_PROC_CODE") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ENTERED_POS_CODE" FilterControlAltText="Filter ENTERED_POS_CODE column"
                            HeaderText="POS code" SortExpression="ENTERED_POS_CODE" UniqueName="ENTERED_POS_CODE">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbPosCode" runat="server" DataSourceID="sdsPosCode" DataTextField="POS_CODE"
                                    Filter="StartsWith" EmptyMessage="Select" Width="90%" DataValueField="POS_CODE"
                                    OnClientKeyPressing="rcbPosCode_OnClientKeyPressing" SelectedValue='<%# Bind("ENTERED_POS_CODE") %>'
                                    DropDownWidth="400px" MarkFirstMatch="true" HighlightTemplatedItems="true" TabIndex="73">
                                    <HeaderTemplate>
                                        <table width="25%" style="white-space: nowrap; table-layout: fixed">
                                            <tr>
                                                <td align="left" style="width: 10%">
                                                    <asp:Label ID="lblHdrCode" runat="server" Width="100%" Text="Code"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 15%">
                                                    <asp:Label ID="lblHdrDescription" runat="server" Width="100%" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="25%" style="white-space: nowrap; table-layout: fixed">
                                            <tr>
                                                <td align="left" style="width: 10%">
                                                    <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Width="100%" Text='<%# Eval("pos_code") %>'></asp:Label>
                                                </td>
                                                <td align="left" style="width: 15%">
                                                    <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Width="100%" Text='<%# Eval("description") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPOSCode" runat="server" SkinID="NoBold" Text='<%# Eval("ENTERED_POS_CODE") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="100px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ENTERED_DX_CODE" FilterControlAltText="Filter ENTERED_DX_CODE column"
                            HeaderText="Dx Code" SortExpression="ENTERED_DX_CODE" UniqueName="ENTERED_DX_CODE">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbDxCode" runat="server" OnTextChanged="rtbDxCode_TextChanged"
                                    AutoPostBack="true" Style="text-transform: uppercase" MaxLength="10" Resize="None"
                                    Text='<%# Bind("ENTERED_DX_CODE") %>' Width="100%" TabIndex="74">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDxCode" runat="server" SkinID="NoBold" Text='<%# Eval("ENTERED_DX_CODE") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="100px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ACC_LVL_ID" DataType="System.Int32" FilterControlAltText="Filter ACC_LVL_ID column"
                            HeaderText="Level" SortExpression="ACC_LVL_ID" UniqueName="ACC_LVL_ID">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbAccLevel" runat="server" DataSourceID="edsAccLevel" DataTextField="ACC_LVL_CODE"
                                    OnClientKeyPressing="rcbAccLevel_OnClientKeyPressing" DataValueField="ACC_LVL_ID"
                                    HighlightTemplatedItems="true" AutoPostBack="false" Width="80%" EmptyMessage="Select"
                                    MarkFirstMatch="true" Filter="StartsWith" TabIndex="75" OnClientSelectedIndexChanged="rcbAccLevel_OnClientSelectedIndexChanged"
                                    SelectedValue='<%# Bind("ACC_LVL_ID") %>'>
                                    <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetbenCodeValue">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblAccLvl" runat="server" SkinID="NoBold" Text='<%# Eval("ACCRUAL_LEVELS.ACC_LVL_CODE") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="100px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="BEN_ID" DataType="System.Int32" FilterControlAltText="Filter BEN_ID column"
                            HeaderText="Benefit" SortExpression="BEN_ID" UniqueName="BEN_ID">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbBenCode" runat="server" DataSourceID="edsBenefitCodes"
                                    OnClientKeyPressing="rcbBenCode_OnClientKeyPressing" Filter="StartsWith" AutoPostBack="false"
                                    OnClientSelectedIndexChanged="rcbBenCode_OnClientSelectedIndexChanged" EmptyMessage="Select"
                                    DataTextField="BEN_CODE" DataValueField="BEN_ID" SelectedValue='<%# Bind("BEN_ID") %>'
                                    MarkFirstMatch="true" HighlightTemplatedItems="true" DropDownWidth="550px" Width="100%"
                                    TabIndex="76">
                                    <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetbenCodeValue">
                                    </WebServiceSettings>
                                    <HeaderTemplate>
                                        <table width="35%" style="table-layout: fixed; white-space: nowrap">
                                            <tr>
                                                <td align="left" style="width: 20%; white-space: nowrap">
                                                    <asp:Label ID="lblHdrCode" runat="server" Text="Benefit Code"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 15%; white-space: nowrap">
                                                    <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="35%" style="table-layout: fixed; white-space: nowrap">
                                            <tr>
                                                <td align="left" style="width: 20%; white-space: nowrap">
                                                    <asp:Label ID="lblCbrCodeValue" runat="server" SkinID="NoBold" Text='<%# Eval("BEN_CODE") %>'></asp:Label>
                                                </td>
                                                <td align="left" style="width: 15%; white-space: nowrap">
                                                    <asp:Label ID="lblDesValue" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblBenefit" runat="server" SkinID="NoBold" Text='<%# Eval("BENEFIT_CODES.BEN_CODE") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="120px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn FilterControlAltText="Filter TemplateColumn2 column"
                            HeaderText="" UniqueName="TemplateColumn2">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbSuggBenCode" runat="server" DataSourceID="sdsCsSuggBenCodes"
                                    Filter="StartsWith" OnClientSelectedIndexChanged="rcbSuggBenCode_OnClientSelectedIndexChanged"
                                    Enabled="true" EnableTextSelection="false" EmptyMessage="Select" DataTextField="ben_code"
                                    DataValueField="ben_id" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                    DropDownWidth="550px" Width="1%" TabIndex="77">
                                    <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetbenCodeValue">
                                    </WebServiceSettings>
                                    <HeaderTemplate>
                                        <table width="35%" style="table-layout: fixed; white-space: nowrap">
                                            <tr>
                                                <td align="left" style="width: 20%; white-space: nowrap">
                                                    <asp:Label ID="lblHdrCodes" runat="server" Text="Benefit Code"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 15%; white-space: nowrap">
                                                    <asp:Label ID="lblHdrDescriptions" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="35%" style="table-layout: fixed; white-space: nowrap">
                                            <tr>
                                                <td align="left" style="width: 20%; white-space: nowrap">
                                                    <asp:Label ID="lblCbrCodeValues" runat="server" SkinID="NoBold" Text='<%# Eval("ben_code") %>'></asp:Label>
                                                </td>
                                                <td align="left" style="width: 15%; white-space: nowrap">
                                                    <asp:Label ID="lblDesValues" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <telerik:RadComboBox ID="rcbSuggBenCode" runat="server" DataSourceID="sdsCsSuggBenCodes"
                                    OnClientKeyPressing="rcbSuggBenCode_OnClientKeyPressing" Filter="StartsWith"
                                    OnClientSelectedIndexChanged="rcbSuggBenCode_OnClientSelectedIndexChanged" Enabled="false"
                                    EnableTextSelection="false" EmptyMessage="Select" DataTextField="ben_code" DataValueField="ben_id"
                                    MarkFirstMatch="true" HighlightTemplatedItems="true" DropDownWidth="650px" Width="1%">
                                    <HeaderTemplate>
                                        <table width="35%" style="table-layout: fixed; white-space: nowrap">
                                            <tr>
                                                <td align="left" style="width: 20%; white-space: nowrap">
                                                    <asp:Label ID="lblHdrCodes" runat="server" Text="Benefit Code"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 15%; white-space: nowrap">
                                                    <asp:Label ID="lblHdrDescriptions" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="35%" style="table-layout: fixed; white-space: nowrap">
                                            <tr>
                                                <td align="left" style="width: 20%; white-space: nowrap">
                                                    <asp:Label ID="lblCbrCodeValues" runat="server" SkinID="NoBold" Text='<%# Eval("ben_code") %>'></asp:Label>
                                                </td>
                                                <td align="left" style="width: 15%; white-space: nowrap">
                                                    <asp:Label ID="lblDesValues" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="50px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="50px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="COPAY" FilterControlAltText="Filter COPAY column"
                            HeaderText="Copay" SortExpression="COPAY" UniqueName="COPAY">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbCopay" runat="server" Style="text-transform: uppercase"
                                    MaxLength="60" Resize="None" Text='<%# Bind("COPAY") %>' Width="100%" TabIndex="78">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCopay" runat="server" SkinID="NoBold" Text='<%# Eval("COPAY") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DEDUCTIBLE" FilterControlAltText="Filter DEDUCTIBLE column"
                            HeaderText="Deductible" SortExpression="DEDUCTIBLE" UniqueName="DEDUCTIBLE">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbDeduct" runat="server" Style="text-transform: uppercase"
                                    MaxLength="60" Resize="None" Text='<%# Bind("DEDUCTIBLE") %>' Width="100%" TabIndex="79">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDeduct" runat="server" SkinID="NoBold" Text='<%# Eval("DEDUCTIBLE") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CO_INSURANCE" FilterControlAltText="Filter CO_INSURANCE column"
                            HeaderText="CO-INS%" SortExpression="CO_INSURANCE" UniqueName="CO_INSURANCE">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbCo" runat="server" Style="text-transform: uppercase" MaxLength="60"
                                    Text='<%# Bind("CO_INSURANCE") %>' Width="80%" TabIndex="80">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCo" runat="server" SkinID="NoBold" Text='<%# Eval("CO_INSURANCE") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="OOP" FilterControlAltText="Filter OOP column"
                            HeaderText="OOP" SortExpression="OOP" UniqueName="OOP">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbOOP" runat="server" Style="text-transform: uppercase"
                                    MaxLength="60" Resize="None" Text='<%# Bind("OOP") %>' Width="80%" TabIndex="81">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblOOP" runat="server" SkinID="NoBold" Text='<%# Eval("OOP") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="MAX_LIMITS" FilterControlAltText="Filter MAX_LIMITS column"
                            HeaderText="Max Limits" SortExpression="MAX_LIMITS" UniqueName="MAX_LIMITS">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbMaxLimits" runat="server" Style="text-transform: uppercase"
                                    MaxLength="1024" Resize="None" Text='<%# Bind("MAX_LIMITS") %>' Width="100%"
                                    TabIndex="82">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblMaxLimits" runat="server" SkinID="NoBold" Text='<%# Eval("MAX_LIMITS") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="200px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="200px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CST_RESP_ID" DataType="System.Int32" FilterControlAltText="Filter CST_RESP_ID column"
                            HeaderText="Resp" SortExpression="CST_RESP_ID" UniqueName="CST_RESP_ID">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbRespCode" runat="server" DataSourceID="edsResponseCodes"
                                    OnClientKeyPressing="rcbRespCode_OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                    HighlightTemplatedItems="true" EmptyMessage="Select" DataTextField="CST_RESPONSE_CODE"
                                    DataValueField="CST_RESP_ID" SelectedValue='<%# Bind("CST_RESP_ID") %>' Width="100%"
                                    DropDownWidth="550px" OnClientSelectedIndexChanged="rcbRespCode_OnClientSelectedIndexChanged"
                                    TabIndex="83">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 100px">
                                                    <asp:Label ID="lblHdrCode" runat="server" Text="Code"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 300px">
                                                    <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 100px">
                                                    <asp:Label ID="lblCbrCodeValue" runat="server" SkinID="NoBold" Text='<%# Eval("CST_RESPONSE_CODE") %>'></asp:Label>
                                                </td>
                                                <td align="left" style="width: 300px">
                                                    <asp:Label ID="lblDesValue" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblResponse" runat="server" SkinID="NoBold" Text='<%# Eval("CUST_SERVICE_RESPONSE_CODES.CST_RESPONSE_CODE") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="100px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn FilterControlAltText="Filter TemplateColumn column" HeaderText="Description"
                            UniqueName="TemplateColumn">
                            <EditItemTemplate>
                                <asp:Label ID="lblDescriptions" runat="server" SkinID="NoBold" TabIndex="84"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("CUST_SERVICE_RESPONSE_CODES.DESCRIPTION") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CS_REP_COMMENT" FilterControlAltText="Filter CS_REP_COMMENT column"
                            HeaderText="Comment" SortExpression="CS_REP_COMMENT" UniqueName="CS_REP_COMMENT">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbComment" runat="server" Style="text-transform: uppercase"
                                    MaxLength="1024" Resize="None" Text='<%# Bind("CS_REP_COMMENT") %>' Width="100%"
                                    TabIndex="85">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCOmment" runat="server" SkinID="NoBold" Text='<%# Eval("CS_REP_COMMENT") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="200px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="200px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure want to delete the Question - {0}?"
                            UniqueName="BenefitDeletecolumn" ConfirmTextFields="QUESTION">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
    <tr>
        <td>
            <asp:Button ID="btnHidderMore" runat="server" Style="display: none;" />
        </td>
    </tr>
</table>
<asp:EntityDataSource ID="edsBenefitVerifications" runat="server" ConnectionString="name=CustServiceEntities"
    DefaultContainerName="CustServiceEntities" EnableDelete="True" EnableFlattening="False"
    EnableInsert="True" EnableUpdate="True" EntitySetName="CUST_BENEFIT_VERIFICATIONS"
    OrderBy="it.[LAST_UPDATE_DATE]DESC" Include="ACCRUAL_LEVELS, CUST_SERVICE_RESPONSE_CODES, BENEFIT_CODES"
    Where="it.CST_CALL_ID=@CST_CALL_ID">
    <WhereParameters>
        <asp:ControlParameter ControlID="hfCustBeneFitId" Name="CST_CALL_ID" PropertyName="Value"
            DbType="Int32" />
    </WhereParameters>
    <InsertParameters>
        <asp:ControlParameter ControlID="hfCustBeneFitId" Name="CST_CALL_ID" PropertyName="Value"
            DbType="Int32" />
    </InsertParameters>
    <UpdateParameters>
        <asp:ControlParameter ControlID="hfCustBeneFitId" Name="CST_CALL_ID" PropertyName="Value"
            DbType="Int32" />
    </UpdateParameters>
</asp:EntityDataSource>
<asp:EntityDataSource ID="edsAccLevel" runat="server" ConnectionString="name=CustServiceEntities"
    DefaultContainerName="CustServiceEntities" EnableDelete="True" EnableFlattening="False"
    EnableInsert="True" EnableUpdate="True" EntitySetName="ACCRUAL_LEVELS">
</asp:EntityDataSource>
<asp:EntityDataSource ID="edsResponseCodes" runat="server" ConnectionString="name=CustServiceEntities"
    DefaultContainerName="CustServiceEntities" EnableDelete="True" EnableFlattening="False"
    EnableInsert="True" EnableUpdate="True" EntitySetName="CUST_SERVICE_RESPONSE_CODES">
</asp:EntityDataSource>
<asp:EntityDataSource ID="edsBenefitCodes" runat="server" ConnectionString="name=CustServiceEntities"
    DefaultContainerName="CustServiceEntities" EnableDelete="True" EnableFlattening="False"
    EnableInsert="True" EnableUpdate="True" EntitySetName="BENEFIT_CODES" OrderBy="it.BEN_CODE">
</asp:EntityDataSource>
<asp:SqlDataSource ID="sdsPosCode" runat="server" ProviderName="System.Data.OracleClient"
    SelectCommand="SELECT  
                        pos_code
                      , description
                    FROM
                        place_of_services"></asp:SqlDataSource>
<asp:SqlDataSource ID="sdsCsSuggBenCodes" runat="server" ProviderName="System.Data.OracleClient"
    SelectCommand="SELECT 
                          csbc.cs_sugg_ben_id      
                        , bc.ben_id             
                        , bc.ben_code            
                        , bc.description          
                    FROM  
                         cs_sugg_ben_codes    	csbc                                                
                         JOIN benefit_codes     bc    ON  (csbc.ben_id=bc.ben_id) 
                    WHERE
                          csbc.ben_ver_id = :P_BEN_VER_ID
	 ">
    <SelectParameters>
        <asp:ControlParameter ControlID="hfBenVerId" Name="P_BEN_VER_ID" PropertyName="Value"
            DbType="Int32" />
    </SelectParameters>
</asp:SqlDataSource>
<telerik:RadAjaxLoadingPanel ID="ralpBenefit" runat="server">
</telerik:RadAjaxLoadingPanel>
