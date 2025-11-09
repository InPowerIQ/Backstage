<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucDXProcSearch.ascx.vb" Inherits="Tools_ucDXProcSearch" %>
<telerik:RadScriptBlock ID="rsbDXSearch" runat="server">
    <script type="text/javascript">
        var imgBtnDxProcVal;
        function ucDXSearch(imgBtnDxCode) {
            $find("<%= rwDxSearch.ClientID %>").show();
            $find("<%= rcbDxcode.ClientID%>").clearSelection();
            $find("<%= rcbDxcode.ClientID%>").set_emptyMessage("Select");
            imgBtnDxProcVal = imgBtnDxCode;
        }

        function ucProcSearch(imgBtnProcCode) {
            $find("<%= rcbProcCode.ClientID%>").clearSelection();
            $find("<%= rcbProcCode.ClientID %>").set_emptyMessage("Select");
            $find("<%= rwProcSearch.ClientID %>").show();
            imgBtnDxProcVal = imgBtnProcCode;
        }

        function rcbDxcode_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
        }

        function rcbDxcode_OnClientItemsRequesting(sender, args) {
            args.get_context()["Text"] = sender.get_text();
        }

        function rbSelect_OnClientClicked(sender, args) {
           var DxcodeVal = $find("<%=rcbDxcode.ClientID%>").get_value();

            if (DxcodeVal == "" || DxcodeVal == "Select") {
                alert("Please select diagnosis code or description");
            }
            else {
                ucDXProcSearchReturn(DxcodeVal, imgBtnDxProcVal)
                $find("<%= rwDxSearch.ClientID %>").close();
           }
       }

       function rbCancel_OnClientClicked(sender, args) {
           $find("<%= rwDxSearch.ClientID %>").close();
        }

        function rcbProcCode_OnClientItemsRequesting(sender, args) {
            args.get_context()["Text"] = sender.get_text();
        }

        function rcbProcCode_OnClientDropDownOpening(sender, args) {
            sender.requestItems();
        }

        function rcbDxProcCode_OnClientItemsRequested(sender, args) {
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
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                            sender.get_items().clear();
                            return false;
                        }
                    }
                }
            }
        }

        function rcbDxProcCode_OnClientKeyPressing(sender, args) {
            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                sender.set_value(sender.get_highlightedItem().get_value());
            }
        }

        function rbProcSelect_OnClientClicked(sender, args) {
            var ProCodeVal = $find("<%=rcbProcCode.ClientID%>").get_value();
            if (ProCodeVal == "" || ProCodeVal == "Select") {
                alert("Please select DENTAL/CPT/HCPCS code or description");
            }
            else {
                ucDXProcSearchReturn(ProCodeVal, imgBtnDxProcVal)
                $find("<%= rwProcSearch.ClientID%>").close();
            }
        }

        function rbProcCancel_OnClientClicked(sender, args) {
            $find("<%= rwProcSearch.ClientID%>").close();
        }

    </script>

</telerik:RadScriptBlock>
<telerik:RadWindow ID="rwDxSearch" EnableShadow="true" Behaviors="Move,Close" Width="500px" Height="150px" Top="20"
    Title="Dx Code" Modal="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true" runat="server">
    <ContentTemplate>
        <table id="tblDXSearch" runat="server" width="100%">
            <tr>
                <td colspan="3">
                    <table>
                        <tr>
                            <td style="padding-left: 27px; width: 57px">
                                <asp:Label ID="lblICD" Text="Dx Code:" runat="server"></asp:Label>
                            </td>
                            <td style="width: 275px" valign="top">
                                <telerik:RadComboBox ID="rcbDxcode" runat="server" MarkFirstMatch="false" EnableVirtualScrolling="true" Width="270px"
                                    AutoPostBack="false" Height="300px" EnableLoadOnDemand="true" EmptyMessage="Select"
                                    Enabled="true" AllowCustomText="false" DropDownWidth="400px" OnClientDropDownOpening="rcbDxcode_OnClientDropDownOpening"
                                    OnClientKeyPressing="rcbDxProcCode_OnClientKeyPressing"
                                    OnClientItemsRequesting="rcbDxcode_OnClientItemsRequesting" OnClientItemsRequested="rcbDxProcCode_OnClientItemsRequested" EnableItemCaching="false" Style="vertical-align: top">
                                    <ExpandAnimation Type="none" />
                                    <CollapseAnimation Type="none" />
                                    <HeaderTemplate>
                                        <table width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td align="left" style="width: 10%;">
                                                    <asp:Label ID="lblDxCode" runat="server" Text="DX Code">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 25%;">
                                                    <asp:Label ID="lblDxDesc" runat="server" Text="DX Description">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table  width="100%" style="table-layout:fixed;">
                                            <tr>
                                                <td align="left" style="width: 10%; vertical-align:top">
                                                    #=  Attributes.dx_code #
                                                </td>
                                                <td align="left" style="width: 30%; vertical-align:top">
                                                    #=  Attributes.description #
                                                </td>
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="../wsBackStage.asmx" Method="GetDiagnosisCodes">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <table>
                <tr>
                    <td colspan="4" align="center" style="padding-top: 10px">
                        <telerik:RadButton ID="rbDXSelect" runat="server" Text="Select" AutoPostBack="false"
                            OnClientClicked="rbSelect_OnClientClicked">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbDXCancel" runat="server" Text="Cancel" AutoPostBack="false"
                            OnClientClicked="rbCancel_OnClientClicked">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadWindow EnableShadow="true" Behaviors="Move, Close" KeepInScreenBounds="true" ID="rwProcSearch" Title="DENTAL/CPT/HCPCS"
    Opacity="100" Width="500px" Height="150px" VisibleStatusbar="false" DestroyOnClose="true" runat="server" Modal="true">
    <ContentTemplate>
        <table id="Table1" runat="server" width="100%">
            <tr>
                <td colspan="3">
                    <table>
                        <tr style="padding-top: 10px">
                            <td style="padding-left: 27px; width: 120px">
                                <asp:Label ID="lblIPCtxt" runat="server" Text="DENTAL/CPT/HCPCS:"></asp:Label>
                            </td>
                            <td style="width: 275px" valign="top">
                                <telerik:RadComboBox ID="rcbProcCode" runat="server" MarkFirstMatch="false" EnableVirtualScrolling="true" Width="270px"
                                    AutoPostBack="false" Height="300px" EnableLoadOnDemand="true" EmptyMessage="Select"
                                    Enabled="true" AllowCustomText="false" DropDownWidth="400px" OnClientDropDownOpening="rcbProcCode_OnClientDropDownOpening"
                                    OnClientKeyPressing="rcbDxProcCode_OnClientKeyPressing"
                                    OnClientItemsRequesting="rcbProcCode_OnClientItemsRequesting" OnClientItemsRequested="rcbDxProcCode_OnClientItemsRequested" EnableItemCaching="false" Style="vertical-align: top">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblProcCode" runat="server" Text="Proc_Code">
                                                    </asp:Label>
                                                </td>
                                                <td align="left">
                                                    <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                <table>
                                      <tr>
                                            <td align="left" style="width: 80px;">
                                                #= Attributes.prc_code #
                                            </td>
                                              <td align="left" >
                                                    #= Attributes.description #     
                                               </td>
                                          </tr>
                                 </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetProcedureCode">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <table>
                <tr>
                    <td colspan="4" align="center" style="padding-top: 10px">
                        <telerik:RadButton ID="rbProcSelect" runat="server" Text="Select" AutoPostBack="false"
                            OnClientClicked="rbProcSelect_OnClientClicked">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbProcCancel" runat="server" Text="Cancel" AutoPostBack="false"
                            OnClientClicked="rbProcCancel_OnClientClicked">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </table>
    </ContentTemplate>
</telerik:RadWindow>

