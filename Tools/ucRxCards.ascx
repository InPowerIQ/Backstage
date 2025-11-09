<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucRxCards.ascx.vb" Inherits="Tools_ucRxCards" %>
<telerik:RadAjaxLoadingPanel ID="ralpRxCards" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbRxCard" runat="server">
    <script type="text/javascript">
        var principal_pty_id = '', selected_pty_id = '', GrpInsId='';
        var EMPSSN = '';
        var EmpFirstName = '';
        var EmpLastName = '';
        var MEMBERID = '', ptyIdXml;

        function ucRxCards(pty_id, rtbSSN, rtbFirstName, rtbLastName, rtbMemberID, rtbGrpInsId) {
            EMPSSN = rtbSSN;
            EmpFirstName = rtbFirstName;
            EmpLastName = rtbLastName;
            principal_pty_id = pty_id;
            MEMBERID = rtbMemberID;
            GrpInsId = rtbGrpInsId;
            RxCardEmptyGrid();    
            if (rtbMemberID != "")
                MEMBERID = " Member ID: " + rtbMemberID;
            else
                MEMBERID = '';
            $find("<%=rwRxCard.ClientID %>").set_title("Card Transactions for " + EmpLastName + ", " + EmpFirstName + " SSN: " + EMPSSN + MEMBERID);
            $find("<%=rcbRXMemberID.ClientID%>").requestItems();  
            $find("<%=rwRxCard.ClientID %>").show();  
        
        }

        function GetRXCardListSuccess(dataValues) {               
             $find('<%= ralpRxCards.ClientID %>').hide('<%= rgRXCard.ClientID %>');
            if ($find("<%= rgRXCard.ClientID %>") != null) {
                var tableView = $find("<%= rgRXCard.ClientID %>").get_masterTableView();
                tableView.clearSelectedItems();
                tableView.set_dataSource(new Array());
                tableView.dataBind();

                if (dataValues[0] != undefined) {
                    if (dataValues[0].Error_msg == "SUCCESS") {
                        tableView.set_dataSource(dataValues);
                        tableView.dataBind();
                        $find("<%=rwRxCard.ClientID %>").show();
                    }
                    else if (dataValues[0].Error_msg == "NO RECORD") {
                        RxCardEmptyGrid();
                        $find("<%=rwRxCard.ClientID %>").show();
                        tableView.dataBind();
                    }

                }

                else {
                    alert("problem in Retrieving RxCard details. Please Contact Administrator");
                }
            }              
        }


        function rgRXCard_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var gridMaxHt = 200;
            var rwRxCard = $find("<%= rwRxCard.ClientID%>");

            if (sender.get_masterTableView() != null) {
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            }

            if (scrollArea != null && dataHeight != null) {
                if (gridMaxHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = gridMaxHt + "px";
                }
            }

            if (rwRxCard != null) {
                rwRxCard.set_height(document.getElementById("<%= tblRxCardHdr.ClientID %>").clientHeight + 150 + "px");
            }
        }

        function GetRXCardListFailure(dataValues) {
            alert(dataValues);

        }

        function rwRxCard_OnClientShow(sender, args) {
            rgRXCard_OnGridCreated($find("<%= rgRXCard.ClientID %>"), "");
        }


        function rbRequestCard_OnClientClicked(sender, args) {   
             $find('<%= ralpRxCards.ClientID %>').show('<%= rgRXCard.ClientID %>');
            ptyIdXml = "";
            var rcbRXMemberID = $find("<%=rcbRXMemberID.ClientID%>");
            if (rcbRXMemberID.get_checkedItems().length > 0) {
                for (var item = 0; item < rcbRXMemberID.get_checkedItems().length; item++) {
                    FormPtyIdXml(rcbRXMemberID.get_checkedItems()[item].get_value());
                }
                if (ptyIdXml != "") {
                    var Finalxml = "<Ids>" + ptyIdXml + "</Ids>";
                    if (confirm("Are you sure want to create Rx Card Request ?")) {
                         var rtbnNoOfCards = "1";
                         var rcbSendto = $find("<%= rcbSendto.ClientID %>").get_value();
                         var rtbComments = $find("<%= rtbComments.ClientID %>").get_value();
                         wsBackStage.RequestRxCard(principal_pty_id, rtbnNoOfCards, rcbSendto, rtbComments, Finalxml, getRxCardSuccess, GetRXCardListFailure);
                    }
                }
            }
            else {                
                alert("Please select atleast one Member");
            }
        }      

        function getRxCardSuccess(result) {          
            if (result == "SUCCESS") {  
                 $find('<%= ralpRxCards.ClientID %>').hide ('<%= rgRXCard.ClientID %>');
                alert(result);
                $find("<%= rtbComments.ClientID %>").set_value("");            
                rcbRXMemberID_OnClientItemChecked($find("<%=rcbRXMemberID.ClientID%>"), '');               
            }
            else {
                 $find('<%= ralpRxCards.ClientID %>').hide ('<%= rgRXCard.ClientID %>');
                alert(result);
            }
        }     

        function RxCardEmptyGrid() {
            $find("<%= rgRXCard.ClientID  %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgRXCard.ClientID  %>").get_masterTableView().dataBind();
        }       

        function rcbRXMemberID_OnClientItemsRequesting(sender, args) {            
            args.get_context()["p_pty_id"] = principal_pty_id;
            args.get_context()["p_grp_ins_id"] = GrpInsId;

        }

        function rcbRXMemberID_OnClientItemsRequested(sender, args) {
              if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                item.set_selected(true);
                                item.select();
                            }
                            sender.commitChanges();
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert("Problem in getting Plans. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }
        }

        function rcbRXMemberID_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {                            
                    sender.set_value(sender.get_highlightedItem().get_value());                                                            
                }
            }
        }

        function rcbRXMemberID_OnClientItemChecked(sender, args) {           
            var selected_pty_id = "";
            for (var item = 0; item < sender.get_checkedItems().length; item++) {
                if (selected_pty_id == "") {
                    selected_pty_id = sender.get_checkedItems()[item].get_value();
                }
                else {
                    selected_pty_id = selected_pty_id + ',' + sender.get_checkedItems()[item].get_value();
                }
            }            
            $find('<%= ralpRxCards.ClientID %>').show('<%= rgRXCard.ClientID %>');             
            wsBackStage.GetRXCardTransactions(selected_pty_id, GetRXCardListSuccess, GetRXCardListFailure);
            sender.hideDropDown();
        }

        function FormPtyIdXml(pty_id) {            
            ptyIdXml = ptyIdXml + "<pty_id>";
            ptyIdXml = ptyIdXml + "<related_pty_id>" + pty_id + "</related_pty_id>";
            ptyIdXml = ptyIdXml + "</pty_id>";
        }
   

    </script>
</telerik:RadScriptBlock>
<table id="tblRxCard" runat="server" style="table-layout: fixed" >
    <tr>
        <td>
            <telerik:RadWindow ID="rwRxCard" runat="server" Behaviors="Close" Modal="true" VisibleStatusbar="false" 
                OnClientShow="rwRxCard_OnClientShow" Width="1350px" >
                <ContentTemplate>
                    <table id="tblRxCardHdr" runat="server" style="table-layout: fixed" >
                        <tr>
                        <td>
                        <table style="table-layout: fixed">
                        <tr>
                            <td width="250px"></td>
                            <td style ="align-content :center">
                                <asp:Label ID="lblRXMemberID" runat ="server" Text="Members"></asp:Label>
                            </td>
                            <td>
                                 <telerik:RadComboBox ID="rcbRXMemberID" runat="server" Width="400px" MarkFirstMatch="true" DropDownWidth="400px" HighlightTemplatedItems="true"  EnableCheckAllItemsCheckBox ="true" Localization-CheckAllString ="All Members"
                                     Localization-ItemsCheckedString ="Members Selected" Localization-AllItemsCheckedString ="All Members" CheckBoxes ="true" DataTextField ="pty_name" DataValueField ="pty_id"
                                    EnableLoadOnDemand="true" OnClientItemsRequesting="rcbRXMemberID_OnClientItemsRequesting" OnClientItemsRequested="rcbRXMemberID_OnClientItemsRequested"
                                     OnClientKeyPressing="rcbRXMemberID_OnClientKeyPressing" OnClientItemChecked ="rcbRXMemberID_OnClientItemChecked" OnClientCheckAllChecked ="rcbRXMemberID_OnClientItemChecked">
                                    <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetMembersList">
                                    </WebServiceSettings>                                   
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                        </table>
                        <table>
                            <tr>
                            <td align="center">
                                 <telerik:RadGrid ID="rgRXCard" runat="server" Width="1320px" AutoGenerateColumns="false" >
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true"/>
                                        <ClientEvents OnCommand="function(){}" OnGridCreated="rgRXCard_OnGridCreated" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" >
                                        <Columns>                                                                                             
                                            <telerik:GridBoundColumn DataField="Type" HeaderText="Type" SortExpression="RXCardType"
                                                UniqueName="Type">
                                                <HeaderStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="60px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ReqFrom" HeaderText="Req From" SortExpression="ReqFrom"
                                                UniqueName="ReqFrom">
                                                <HeaderStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="80px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Batch" HeaderText="Batch" SortExpression="RXBatch"
                                                UniqueName="Batch">
                                                <HeaderStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="60px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                             <telerik:GridBoundColumn DataField="PrintedDate" HeaderText="Printed Date" SortExpression="PrintedDate"
                                                UniqueName="PrintedDate">
                                                <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Status" HeaderText="Status" SortExpression="RXStatus"
                                                UniqueName="Status">
                                                <HeaderStyle Width="70px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="70px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>    
                                             <telerik:GridBoundColumn DataField="Name" HeaderText="Name" SortExpression="RXName"
                                                UniqueName="Name">
                                                <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="FirstName" HeaderText="First Name" SortExpression="RXFirstName"
                                                UniqueName="FirstName">
                                                <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false"  />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Comment" HeaderText="Comment" MaxLength="80"
                                                SortExpression="RXComment" UniqueName="Comment">
                                                <HeaderStyle Width="170px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="170px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ReqBy" HeaderText="Req. By" SortExpression="RXReqBy"
                                                UniqueName="ReqBy">
                                                <HeaderStyle Width="110px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="110px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ReqDate" HeaderText="Req. Date" SortExpression="RXReqDate"
                                                UniqueName="ReqDate">
                                                <HeaderStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Address" HeaderText="Address" SortExpression="RXAddress"
                                                UniqueName="Address">
                                                <HeaderStyle Width="70px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="70px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="MailedTo" HeaderText="Mailed To" SortExpression="RXMailedTo"
                                                UniqueName="MailedTo">
                                                <HeaderStyle Width="170px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="170px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="true"  />
                                            </telerik:GridBoundColumn>                                           
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        </table>
                        </td>
                        </tr>                        
                    </table>
                    <table id="tblRxCards" runat="server" >
                        <tr>                          
                            <td style="padding-left: 5px">
                                <asp:Label ID="lblSendto" runat="server" Text="Send to">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbSendto" runat="server" AutoPostBack="false">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Value="E" Text="Employee Address" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Value="G" Text="Group Address" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td style="padding-left: 5px">
                                <asp:Label ID="lblComments" runat="server" Text="Comments">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbComments" Width="250px" Text="" runat="server" style="text-transform:uppercase">
                                </telerik:RadTextBox>
                            </td>                     
                            <td colspan="5" style="padding-left: 5px">
                                <telerik:RadButton ID="rbRequestCard" runat="server" Text="Request Card" AutoPostBack="false"
                                    OnClientClicked="rbRequestCard_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            
        </td>
    </tr>    
</table>
