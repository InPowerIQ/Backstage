<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucICDGem.ascx.vb" Inherits="Tools_ucICDGem" %>
<telerik:RadScriptBlock ID="rsbBilling" runat="server">
    <script type="text/javascript">

        var icd = "f";
        var icdflag = "N"
        function ucICDGem() {
            icd = "f";
            if (document.getElementById("<%= hfICDType.ClientID %>").value == "ICD09") {
                document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[1].checked = true;
            }

            if (document.getElementById("<%= hfICDType.ClientID %>").value == "ICD10") {
                document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[0].checked = true;
            }
            $find("<%= rgICDGEM.ClientID %>").clearSelectedItems();
            $find("<%= rcbICD.ClientID %>").clearSelection();
            $find("<%= rcbICD.ClientID %>").set_emptyMessage("Select");
            document.getElementById("<%= trICDGEMGrid.ClientID %>").style.display = "none";

            $find("<%= rwGemClick.ClientID %>").show();

        }


        function rcbICD_OnClientItemsRequesting(sender, args) {

            args.get_context()["hc_id"] = document.getElementById("<%= hfHcIdBC.ClientID %>").value;
            args.get_context()["Combo"] = icd;

            if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[1].checked == true) {
                args.get_context()["Type"] = "ICD10";
            }
            else {
                args.get_context()["Type"] = "ICD09";
            }

            if (dxCodeReq != "btnSelect") {

                if (icdflag == "Y") {
                    args.get_context()["Text"] = "Select";
                    icdflag = "N";
                }
                else {
                    if (sender.get_text().indexOf("-") > -1) {
                        args.get_context()["Text"] = sender.get_text().split(" - ")[1];
                    }
                    else {
                        args.get_context()["Text"] = sender.get_text();
                    }
                }
            }

            else {

                if (sender.get_text().indexOf("-") > -1) {
                    args.get_context()["Text"] = sender.get_text().split(" - ")[1];
                }
                else {
                    args.get_context()["Text"] = sender.get_text();
                }
            }

            if (icd == "d" && sender.get_text().length == 0) {
                args.set_cancel(true);
            }

        }

        function rcbICD_OnClientDropDownOpening(sender, args) {
            if (icd != "d") {
                icdflag = "Y";
            }
            sender.trackChanges();
            sender.get_items().clear();
            sender.commitChanges();

            sender.requestItems();
        }

        function imgICDSearch_OnClientClick(sender, args) {

            rcbICD = $find("<%=rcbICD.ClientID %>");

            if (rcbICD.get_text() == "" || rcbICD.get_text() == "Select") {
                alert("Please type diagnosis code or description");
            } else {
                icd = "d";
                dxCodeReq = "btnSelect";
                rcbICD.showDropDown();
            }

            return false;
        }

        function rcbICD_OnClientItemsRequested(sender, args) {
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
                else {
                    if (sender.get_items().getItem(0).get_text() == "Error") {
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("err_msg"));
                            sender.get_items().clear();
                            return false;
                        }
                    }
                }
            }
            dxCodeReq = "";
        }

        function rbFindbtn_click(sender, args) {
           

            rcbICD = $find("<%=rcbICD.ClientID %>");

            if (rcbICD.get_text() == "" || rcbICD.get_text() == "Select") {
                alert("Please type diagnosis code or description");
            }

            var ICDType;
            if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[1].checked == true) {
                ICDType = "ICD10";
            }
            else {
                ICDType = "ICD09";
            }
          
            wsPMSystem.GetMappedCodes($find("<%=rcbICD.ClientID %>").get_value(), ICDType, mappedCodeSuccess, mappedCodeFailure)
        }

        function mappedCodeSuccess(ICDlist) {
            var rgICDGEM = $find("<%= rgICDGEM.ClientID %>").get_masterTableView();

            if (ICDlist.length > 0) {
                if (ICDlist[0].ErrMsg == "SUCCESS") {
                    var rgICDGEM = $find("<%= rgICDGEM.ClientID %>").get_masterTableView();

                    if (document.getElementById("<%= hfICDType.ClientID %>").value == "ICD09") {
                        if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[1].checked == true) {
                            rgICDGEM.showColumn(0);
                        }

                        if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[0].checked == true) {
                            rgICDGEM.hideColumn(0);
                        }
                    }
                    if (document.getElementById("<%= hfICDType.ClientID %>").value == "ICD10") {
                        if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[1].checked == true) {
                            rgICDGEM.hideColumn(0);
                        }

                        if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[0].checked == true) {
                            rgICDGEM.showColumn(0);
                        }
                    }
                    rgICDGEM.set_dataSource(ICDlist);
                    rgICDGEM.dataBind();

                }
                else {
                    alert(ICDlist[0].ErrMsg);
                }
            }
            else {
                rgICDGEM.set_dataSource([]);
                rgICDGEM.dataBind();
                rgICDGEM_OnGridCreated()

            }

            document.getElementById("<%= trICDGEMGrid.ClientID %>").style.display = "";
            $find("<%= rwGemClick.ClientID %>").show();
            rgICDGEM_OnGridCreated();
        }

        function mappedCodeFailure(ICDlist) {
            alert(ICDlist[0].ErrMsg);
        }

        function rgICDGEM_OnGridCreated() {
            var scrollArea = $find("<%= rgICDGEM.ClientID %>").GridDataDiv;

            var dataHeight = $find("<%= rgICDGEM.ClientID %>").get_masterTableView().get_element().clientHeight;
            if (dataHeight < 500) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = "500px";
            }

        }

        function rgICDGEM_OnCommand(sender, args) {

        }

        function rgICDGEM_OnRowSelected(sender, args) {

            if (document.getElementById("<%= hfHcIdBC.ClientID %>").value != "Template") {
                document.getElementById("<%= hfSelICDValue.ClientID %>").value = args.getDataKeyValue("Code");
                document.getElementById("<%= hfSelICDDesc.ClientID %>").value = args.getDataKeyValue("Codedescription");

                $find("<%= rwGemClick.ClientID %>").close();
                BindCodes(document.getElementById("<%= hfSelICDValue.ClientID %>").value, document.getElementById("<%= hfSelICDDesc.ClientID %>").value);
            }

        }

        function GetRadioButtonListSelectedValue(radioButtonList) {
            icd = "f";
            var rgICDGEM = $find("<%= rgICDGEM.ClientID %>").get_masterTableView();
            if (document.getElementById("<%= hfICDType.ClientID %>").value == "ICD09") {
                if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[1].checked == true) {
                    rgICDGEM.showColumn(0);
                }

                if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[0].checked == true) {
                    rgICDGEM.hideColumn(0);
                }
            }
            if (document.getElementById("<%= hfICDType.ClientID %>").value == "ICD10") {
                if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[1].checked == true) {
                    rgICDGEM.hideColumn(0);
                }

                if (document.getElementById("<%= rblICDType.ClientID %>").getElementsByTagName("input")[0].checked == true) {
                    rgICDGEM.showColumn(0);
                }
            }
            $find("<%= rcbICD.ClientID %>").clearSelection();
            $find("<%= rcbICD.ClientID %>").set_emptyMessage("Select");
            rgICDGEM.set_dataSource([]);
            rgICDGEM.dataBind();
            rgICDGEM_OnGridCreated()
        }
      
    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow ID="rwGemClick" EnableShadow="true"  Behaviors="Move, Close, Resize"
    KeepInScreenBounds="true"  Title="General Equivalence Mapping"
    Opacity="100" VisibleStatusbar="false" DestroyOnClose="true" Width="635px" Height="470px"
    runat="server" Modal="true">
    <ContentTemplate>
        <table runat="server" cellpadding="0" cellspacing="0" id="tblGemICD">
            <tr>
                <td colspan="3">
                    <table>
                        <tr>
                            <td style="padding-left: 27px;">
                                <asp:Label ID="lblGEMConvert" Text="Source : " runat="server"></asp:Label>
                            </td>
                            <td>
                                <asp:RadioButtonList ID="rblICDType" runat="server" AutoPostBack="false" RepeatDirection="Horizontal"
                                    EnableTheming="True" SkinID="rdolBold" Font-Bold="False" onclick="GetRadioButtonListSelectedValue(this);">
                                    <asp:ListItem Value="ICD09">ICD-09</asp:ListItem>
                                    <asp:ListItem Value="ICD10">ICD-10</asp:ListItem>
                                </asp:RadioButtonList>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td colspan="3">
                    <table>
                        <tr>
                            <td style="padding-left: 27px; width: 57px">
                                <asp:Label ID="lblICDtxt" runat="server" Text="ICD Code:"></asp:Label>
                            </td>
                            <td style="width: 275px" valign="top">
                                <telerik:RadComboBox ID="rcbICD" runat="server" MarkFirstMatch="false" EnableVirtualScrolling="true"
                                    Width="250px" OnClientItemsRequesting="rcbICD_OnClientItemsRequesting" AutoPostBack="false"
                                    EnableLoadOnDemand="true" EmptyMessage="Select" Enabled="true" OnClientDropDownOpening="rcbICD_OnClientDropDownOpening"
                                    OnClientItemsRequested="rcbICD_OnClientItemsRequested" AllowCustomText="false"
                                    EnableItemCaching="false" Style="vertical-align: top">
                                     <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetDiagnosis" />
                                </telerik:RadComboBox>
                                <asp:ImageButton ID="imgICDSearch" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                    ToolTip="Search" OnClientClick="return imgICDSearch_OnClientClick()" Height="21px" />
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbFindbtn" runat="server" Text="Find Mappings" AutoPostBack="false"
                                    OnClientClicked="rbFindbtn_click">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr id="trICDGEMGrid" runat="server" style="display: none">
                <td colspan="3" style="padding-left: 20px">
                    <telerik:RadGrid ID="rgICDGEM" runat="server" Width="550px" AutoGenerateColumns="false"
                        HeaderStyle-Font-Bold="true" AllowPaging="false">
                        <ClientSettings ClientEvents-OnCommand="rgICDGEM_OnCommand" ClientEvents-OnRowSelected="rgICDGEM_OnRowSelected">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                        </ClientSettings>
                        <MasterTableView Width="550px" DataKeyNames="Code" CommandItemDisplay="None" ExpandCollapseColumn-Display="false"
                            AllowSorting="false" ClientDataKeyNames="Code,codedesc,Codedescription" AlternatingItemStyle-BackColor="#DCDCDC">
                            <NoRecordsTemplate>
                                <div style="text-align: center">
                                    There are no records to display</div>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderText="Sel?" UniqueName="select">
                                    <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <HeaderStyle Width="50px" HorizontalAlign="Center" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn UniqueName="code" HeaderText="Code" DataField="Code" HeaderStyle-HorizontalAlign="Center"
                                    Display="false" ItemStyle-HorizontalAlign="Left" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn UniqueName="description" DataField="codedesc" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" ItemStyle-VerticalAlign="Top" HeaderText="Target ICD code">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td colspan="3" style="text-align: center">
                    <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<asp:HiddenField ID="hfHcIdBC" runat="server" />
<asp:HiddenField ID="hfICDType" runat="server" />
<asp:HiddenField ID="hfSelICDValue" runat="server" />
<asp:HiddenField ID="hfSelICDDesc" runat="server" />