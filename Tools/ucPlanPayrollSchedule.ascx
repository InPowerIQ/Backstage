<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPlanPayrollSchedule.ascx.vb"
    Inherits="Tools_ucPlanPayrollSchedule" %>
      <style type="text/css">
        .RadGrid .item-style td
        {
        padding-top: 0;
        padding-bottom: 0;       
        }
    </style>
<telerik:RadScriptBlock ID="rsbPaySch" runat="server">
    <script language="javascript" type="text/javascript">
        var paySchMode = "", PlnPayID = "";

        function ucPlanPayrollSchedule() {
            rgPaySched_AssignValues();
        }
        function rwPayrolSchedule_OnClientShow(sender, args) {
            document.getElementById("<%= tblPayrollSchedule.ClientID%>").style.display = "";
            // rgPaySched_OnGridCreated($find("<%=  rgPaySched.ClientID %>"), '');
        }

        function rgPaySched_AssignValues() {
            if (($find("<%=rgPaySched.ClientID%>").get_batchEditingManager().hasChanges($find("<%=rgPaySched.ClientID%>").get_masterTableView()) == true) || ($find("<%= rlbPlnPayrollSchDelete.ClientID %>").get_items().get_count() > 0)) {
                ClearBatchEditingChanges($find("<%= rgPaySched.ClientID%>"));
                DeleteNegativeIndexItem($find("<%= rgPaySched.ClientID%>"));
            }
            $find("<%= ralpPlnPayrollSch.ClientID %>").show("<%= rwPayrolSchedule.ClientID%>_C");
            wsGroups.PayrollSchedule(document.getElementById("<%= hfPayCyId.ClientID %>").value, getPaySchSuccess, getPaySchfailure);

        }

        function getPaySchSuccess(dataValues) {
            if ($find("<%= rgPaySched.ClientID %>") != null) {
                var tableView = $find("<%= rgPaySched.ClientID %>").get_masterTableView();
                tableView.clearSelectedItems();
                tableView.set_dataSource(new Array());
                tableView.dataBind();

                if (dataValues[0] != undefined) {
                    if (dataValues[0].ErrMsg == "SUCCESS") {
                        tableView.set_dataSource(dataValues);
                        tableView.dataBind();
                        $find("<%=rwPayrolSchedule.ClientID %>").show();
                    }
                    else if (dataValues[0] != undefined) {
                        if (dataValues[0].ErrMsg == "NO RECORD") {
                            BindEmptyPaySch();
                        }
                    }
                }
                else {
                    alert("Problem in Retrieving Payroll Schedule. Please Contact Administrator");
                }
            }
            $find("<%= ralpPlnPayrollSch.ClientID %>").hide("<%= rwPayrolSchedule.ClientID%>_C");
            // rgPaySched_OnGridCreated($find("<%= rgPaySched.ClientID %>"), '');      
        }

        function getPaySchfailure(result) {
            alert(result);
        }

        function BindEmptyPaySch() {
            var rgPaySched = $find("<%= rgPaySched.ClientID %>").get_masterTableView();
            rgPaySched.set_virtualItemCount(0);
            rgPaySched.set_dataSource(new Array());
            rgPaySched.dataBind();
            $find("<%=rwPayrolSchedule.ClientID %>").show();
            //rgPaySched_OnGridCreated($find("<%= rgPaySched.ClientID %>"), '');       
        }


        //        function rgPaySched_OnGridCreated(sender, args) {   
        //            var scrollArea = sender.GridDataDiv;
        //            var gridMaxHt = 280;
        //            var rwPayrolSchedule = $find("<%=rwPayrolSchedule.ClientID%>");        

        //            if (sender.get_masterTableView() != null) {
        //                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
        //            }
        //          
        //            if (scrollArea != null && dataHeight != null) {
        //                if (gridMaxHt > dataHeight) {
        //                    scrollArea.style.height = dataHeight + 0 + "px";
        //                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
        //                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
        //                }
        //                else {
        //                    scrollArea.style.height = gridMaxHt + "px";
        //                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
        //                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%"; ;
        //                }
        //            }


        //            if (rwPayrolSchedule != null) {                
        //                if (document.getElementById("<= tblPaySchedule.ClientID %>").clientHeight < 50) {
        //                    rwPayrolSchedule.set_height(document.getElementById("<= tblPaySchedule.ClientID %>").clientHeight + 50 + "px");
        //                }
        //                else {
        //                    rwPayrolSchedule.set_height(document.getElementById("<= tblPaySchedule.ClientID %>").clientHeight + 70 + "px");
        //                }

        //            }
        //        }

        function rgPaySched_OnCommand(sender, args) {
            args.set_cancel(true);
        }

        function rwPayrolSchedule_OnClientClose(sender, args) {
            document.getElementById("<%= tblPayrollSchedule.ClientID%>").style.display = "";
            //  rgPaySched_OnGridCreated($find("<%=  rgPaySched.ClientID %>"), '');

        }

        function rgPaySched_OnRowDataBound(sender, args) {
            if (args.get_item().findElement("DeleteColumn") != null) {
                document.getElementById(args.get_item().findElement("DeleteColumn").id).setAttribute("PlnPayID", args.get_dataItem()["PlnPayID"]);
                document.getElementById(args.get_item().findElement("DeleteColumn").id).setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                document.getElementById(args.get_item().findElement("DeleteColumn").id).setAttribute("onclick", "javascript:return DeleteSchedule(this);");
            }
        }

        function DeleteSchedule(sender) {
            var masterTableView = $find("<%=rgPaySched.ClientID %>").get_masterTableView();
            var PlnPayID = sender.getAttribute("PlnPayID");
            var rgPaySched = $find("<%= rgPaySched.ClientID%>");

            if (GetAddedRecordCount() != 0) {
                masterTableView.selectItem(masterTableView.get_dataItems()[parseInt(sender.getAttribute("INDEX")) + GetAddedRecordCount()].get_element());
            }
            else {
                masterTableView.selectItem(masterTableView.get_dataItems()[sender.getAttribute("INDEX")].get_element());
            }


            if (GetAddedRecordCount() != 0) {
                masterTableView.get_dataItems()[parseInt(sender.getAttribute("INDEX")) + GetAddedRecordCount()].get_element().style.textDecoration = "line-through";
                masterTableView.get_dataItems()[parseInt(sender.getAttribute("INDEX")) + GetAddedRecordCount()].get_element().style.color = "red";
            }
            else {
                masterTableView.get_dataItems()[sender.getAttribute("INDEX")].get_element().style.textDecoration = "line-through";
                masterTableView.get_dataItems()[sender.getAttribute("INDEX")].get_element().style.color = "red";
            }
            var rlbPlnPayrollSchDelete = $find("<%= rlbPlnPayrollSchDelete.ClientID %>");
            var matchItem = rlbPlnPayrollSchDelete.findItemByValue(PlnPayID);
            if (matchItem == null) {
                var item = new Telerik.Web.UI.RadListBoxItem();
                item.set_text(PlnPayID);
                item.set_value(PlnPayID);
                rlbPlnPayrollSchDelete.trackChanges();
                rlbPlnPayrollSchDelete.get_items().add(item);
                rlbPlnPayrollSchDelete.commitChanges();
            }

            return false;
        }

        function GetAddedRecordCount() {
            var count = 0;
            var totItemCount = $find("<%= rgPaySched.ClientID %>").get_masterTableView().get_dataItems().length;
            for (itemIndex = 0; itemIndex < totItemCount; itemIndex++) {
                if ($find("<%= rgPaySched.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0)
                    count++;
                else
                    break;
            }
            return count;
        }

        function rgPaySched_OnBatchEditOpened(sender, args) {
            if (args.get_columnUniqueName() == "ScheduleSeq") {
                $telerik.findControl(args.get_cell(), "rtbSeq").focus();
            }
        }

        function rgPaySched_OnBatchEditClosed(sender, args) {
        }

        function rgPaySched_OnBatchEditCellValueChanged(sender, args) {
            if (args.get_row().id.toString().indexOf("-") == -1) {
                if (args.get_columnUniqueName() == "ScheduleSeq" || args.get_columnUniqueName() == "ScheduleDate") {
                    var dataItem = args.get_row().control;
                    var PlnPayID = dataItem.getDataKeyValue("PlnPayID");
                    var old_ScheduleSeq = dataItem.getDataKeyValue("ScheduleSeq");
                    var Sch_seq, Sch_Date;
                    if (dataItem.getDataKeyValue("ScheduleDate") != null) {
                        var old_ScheduleDate = new Date(dataItem.getDataKeyValue("ScheduleDate")).format("MM-dd-yyyy");
                    }
                    if (args.get_columnUniqueName() == "ScheduleSeq") {
                        Sch_seq = args.get_editorValue();
                        Sch_Date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ScheduleDate"));
                    }

                    if (args.get_columnUniqueName() == "ScheduleDate") {
                        Sch_Date = args.get_editorValue();
                        Sch_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ScheduleSeq"));
                    }

                    var rlbPlnPayrollSch = $find("<%= rlbPlnPayrollSch.ClientID %>");
                    var matchItem = rlbPlnPayrollSch.findItemByValue(PlnPayID);
                    if (matchItem == null) {
                        var item = new Telerik.Web.UI.RadListBoxItem();
                        item.set_text(Sch_seq + "|" + Sch_Date);
                        item.set_value(PlnPayID);
                        rlbPlnPayrollSch.trackChanges();
                        rlbPlnPayrollSch.get_items().add(item);
                        rlbPlnPayrollSch.commitChanges();
                    }
                    else {
                        if (old_ScheduleSeq != Sch_seq || old_ScheduleDate != Sch_Date) {
                            matchItem.set_text(Sch_seq + "|" + Sch_Date)
                        }
                        else {
                            rlbPlnPayrollSch.trackChanges();
                            rlbPlnPayrollSch.get_items().remove(matchItem); ;
                            rlbPlnPayrollSch.commitChanges();
                        }
                    }
                }
            }
        }

        function ibSaveChanges_OnClientClick() {
            $find("<%= ralpPlnPayrollSch.ClientID %>").show("<%= rwPayrolSchedule.ClientID%>_C");
            PayrollSchXML = "";
            var rgPaySched = $find("<%=rgPaySched.ClientID %>");
            var masterTableView = $find("<%= rgPaySched.ClientID %>").get_masterTableView();
            var result;
            if ((rgPaySched.get_batchEditingManager().hasChanges(masterTableView) == true) || ($find("<%= rlbPlnPayrollSchDelete.ClientID %>").get_items().get_count() > 0)) {
                result = FormPayrollSchXML();
                if (result == false) {
                    return false;
                }
                wsGroups.ManagePayrollScheduleXML("<payroll_schs>" + PayrollSchXML + "</payroll_schs>", ManagePayrollScheduleXMLSuccess, ManagePayrollScheduleXMLFailure);
            }
            else {
                alert("No changes to save");
                $find("<%= ralpPlnPayrollSch.ClientID %>").hide("<%= rwPayrolSchedule.ClientID%>_C");
            }
            return false;
        }
        function ManagePayrollScheduleXMLSuccess(result) {            
            if (result.split("|")[0] == "ERROR") {
                alert(result.split("|")[1]);
            }
            else {
                var rlbPlnPayrollSch = $find("<%=rlbPlnPayrollSch.ClientID %>").get_items();
                rlbPlnPayrollSch.clear();
                $find("<%= ralpPlnPayrollSch.ClientID %>").hide("<%= rwPayrolSchedule.ClientID%>_C");
                rgPaySched_AssignValues();
            }
        }

        function ManagePayrollScheduleXMLFailure(result) {
            $find("<%= ralpPlnPayrollSch.ClientID %>").hide("<%= rwPayrolSchedule.ClientID%>_C");
            alert(result.get_message());
        }

        function FormPayrollSchXML() {
            var result;
            PayrollSchXML = "";
            // Insert Items
            var masterTableView = $find("<%= rgPaySched.ClientID %>").get_masterTableView();
            var rgPaySched = $find("<%= rgPaySched.ClientID %>");
            var dataItemCount = masterTableView.get_dataItems().length;
            var sch_seq, sch_date;
            for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                var dataItem = masterTableView.get_dataItems()[itemIndex];
                if (dataItem.get_itemIndexHierarchical() < 0) {
                    sch_seq = rgPaySched.get_batchEditingManager().getCellValue(dataItem.get_cell("ScheduleSeq"));
                    sch_date = rgPaySched.get_batchEditingManager().getCellValue(dataItem.get_cell("ScheduleDate"));
                    PayrollSch_XMLForm(sch_seq, sch_date, document.getElementById("<%= hfPayCyId.ClientID %>").value, "", "INSERT");
                }
                else
                    break;
            }
            // Update Items
            var item;
            var rlbPlnPayrollSch = $find("<%= rlbPlnPayrollSch.ClientID %>");
            var listBoxItemCnt = rlbPlnPayrollSch.get_items().get_count();
            for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                 item = rlbPlnPayrollSch.getItem(listItemIndex);
                PayrollSch_XMLForm(item.get_text().split("|")[0], item.get_text().split("|")[1], document.getElementById("<%= hfPayCyId.ClientID %>").value, item.get_value(), "UPDATE");
            }

            //Delete Items
            var itemDel;
            var rlbPlnPayrollSchDelete = $find("<%= rlbPlnPayrollSchDelete.ClientID %>");
            if (rlbPlnPayrollSchDelete.get_items().get_count() > 0) {
                var listBoxItemCount = rlbPlnPayrollSchDelete.get_items().get_count();
                for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                     itemDel = rlbPlnPayrollSchDelete.getItem(listItemIndex);
                     PayrollSch_XMLForm("", "", "", itemDel.get_value(), "DELETE");
                }
            }

        }

        function PayrollSch_XMLForm(schSeq, schDate, plnCycID, plnPayID, Mode) {
            PayrollSchXML = PayrollSchXML + "<payroll_sch><schedule_seq>" + schSeq + "</schedule_seq>";
            PayrollSchXML = PayrollSchXML + "<scheduled_date>" + new Date(schDate).format("dd-MMM-yyyy") + "</scheduled_date>";
            PayrollSchXML = PayrollSchXML + "<pln_cyc_id>" + plnCycID + "</pln_cyc_id>";
            PayrollSchXML = PayrollSchXML + "<pln_pay_id>" + plnPayID + "</pln_pay_id>";
            PayrollSchXML = PayrollSchXML + "<mode>" + Mode + "</mode></payroll_sch>";
        }

        function ClearBatchEditingChanges(sender) {
            PayrollSchXML = "";
            $find("<%=rlbPlnPayrollSch.ClientID%>").get_items().clear();
            $find("<%=rlbPlnPayrollSchDelete.ClientID%>").get_items().clear();
            sender.get_batchEditingManager()._changes = {};
            $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
            sender.repaint();
            return false;
        }

        function DeleteNegativeIndexItem(sender) {
            var masterTableView = sender.get_masterTableView();
            var itemCount = masterTableView.get_dataItems().length;
            if (itemCount > 0) {
                for (var itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                    if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                    }
                    else
                        break;
                }
            }

            var itemCount = masterTableView.get_dataItems().length;
            if (itemCount > 0) {
                for (var itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                    masterTableView.get_dataItems()[itemIndex].get_element().style.textDecoration = "";
                    masterTableView.get_dataItems()[itemIndex].get_element().style.color = "";
                }
            }
        }

        function lnkAddButton_OnClientClick(sender) {
            var rgPaySched = $find("<%= rgPaySched.ClientID%>");
            rgPaySched.get_batchEditingManager().addNewRecord(rgPaySched.get_masterTableView());
            return false;
        }

        function ibCancelChanges_OnClientClick(sender) {
            var rgPaySched = $find("<%=rgPaySched.ClientID %>");
            if (rgPaySched.get_batchEditingManager().hasChanges(rgPaySched.get_masterTableView()) == true) {
                if (confirm("There are unsaved changes.Are you sure you want to continue?") == false) {
                    return false;
                }
                else {
                    rgPaySched_AssignValues();
                    return false; ;
                }
            }
            else {
                DeleteNegativeIndexItem(rgPaySched);
                rgPaySched_AssignValues();
                return false;
            }
        }

        function rtbSeq_OnKeyDown(sender,event) {
            if ((!event.shiftKey) && (event.keyCode == 9)) {
                setTimeout(function () {
                    $find(sender.id.replace("ScheduleSeq_rtbSeq", "ScheduleDate_rdpSchDate")).get_dateInput().focus();
                }, 10);
            }
        }
         function rbClose_OnClientClicked(sender, args) {
                    $find("<%= rwPayrolSchedule.ClientID %>").close();
                    return false;
                }
    </script>
</telerik:RadScriptBlock>
<div id="divPaySch" runat="server">
    <table id="tb1PayrollSch" runat="server" width="100%">
        <tr>
            <td>
                <table>
                    <tr>
                        <td>
                            <asp:HiddenField ID="hfPayCyId" runat="server" Value="0" />
                            <telerik:RadWindow ID="rwPayrolSchedule" runat="server" Modal="true" VisibleStatusbar="false"
                                Height="570px" Behaviors="Close, Move" Width="420px" EnableViewState="false"
                                Title="Payroll Schedule" OnClientShow="rwPayrolSchedule_OnClientShow" OnClientClose="rwPayrolSchedule_OnClientClose">
                                <ContentTemplate>
                                    <table id="tblPayrollSchedule" runat="server" width="100%" style="table-layout: fixed;">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgPaySched" runat="server" CellSpacing="-1" GridLines="None" PageSize="100"
                                                    Height="510px" Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                    AutoGenerateColumns="false">
                                                    <ClientSettings ClientEvents-OnCommand="rgPaySched_OnCommand" ClientEvents-OnBatchEditOpened="rgPaySched_OnBatchEditOpened"
                                                        ClientEvents-OnBatchEditCellValueChanged="rgPaySched_OnBatchEditCellValueChanged"
                                                        ClientEvents-OnRowDataBound="rgPaySched_OnRowDataBound" ClientEvents-OnBatchEditClosed="rgPaySched_OnBatchEditClosed">
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" />
                                                    </ClientSettings>
                                                    <MasterTableView Width="100%" CommandItemDisplay="Top" AutoGenerateColumns="False"
                                                        EditMode="Batch" ClientDataKeyNames="PlnPayID,ScheduleSeq,ScheduleDate">
                                                        <ItemStyle CssClass="item-style" />
                                                        <AlternatingItemStyle CssClass="item-style" />
                                                        <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                                        <CommandItemSettings AddNewRecordText="Add Payroll Schedule" ShowRefreshButton="false" />
                                                        <CommandItemTemplate>
                                                            <table width="100%" runat="server" id="tblCmdItemTemplate">
                                                                <tr>
                                                                    <td style="width: 20px;">
                                                                        <asp:ImageButton ID="imgAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            CommandName="InitInsert" Visible="true" ToolTip="Add Payroll Schedule" OnClientClick="return lnkAddButton_OnClientClick(this);">
                                                                        </asp:ImageButton>
                                                                    </td>
                                                                    <td style="width: 57px; white-space: nowrap">
                                                                        <asp:LinkButton ID="lnkAddButton" runat="server" Text="Add Payroll Schedule" CommandName="InitInsert"
                                                                            SkinID="NoBold" Visible="true" OnClientClick="return lnkAddButton_OnClientClick(this);">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td style="width: 20px; white-space: nowrap">
                                                                        <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                            ToolTip="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                                    </td>
                                                                    <td style="width: 75px; white-space: nowrap">
                                                                        <asp:LinkButton ID="lnkSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                            ToolTip="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                                                    </td>
                                                                    <td align="left" style="white-space: nowrap">
                                                                        <asp:LinkButton ID="lnkCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            
                                                            <telerik:GridTemplateColumn DataField="ScheduleSeq" HeaderText="Seq" UniqueName="ScheduleSeq"
                                                                SortExpression="ScheduleSeq">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbSeq" runat="server" Width="50px" MaxLength="3" TabIndex="100" onkeydown="rtbSeq_OnKeyDown(this, event);">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblSchSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvSchSeq" runat="server" ControlToValidate="rtbSeq"
                                                                        ErrorMessage="Please enter Seq" Display="Dynamic" ForeColor="Red" ValidationGroup="vgPaySchedule"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ClientItemTemplate>
                                                                                        #=ScheduleSeq#
                                                                </ClientItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" Font-Bold="true"
                                                                    Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="55px" Wrap="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="ScheduleDate" HeaderText="Sch Date" UniqueName="ScheduleDate"
                                                                SortExpression="ScheduleDate">
                                                                <EditItemTemplate>
                                                                    <telerik:RadDatePicker ID="rdpSchDate" runat="server" Width="100px">
                                                                        <DateInput ID="diSchDate" runat="server" DateFormat="MM-dd-yyyy" Width="5px" TabIndex="101">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                    <asp:Label ID="lblSchDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvSchDate" runat="server" ControlToValidate="rdpSchDate"
                                                                        ValidationGroup="vgPaySchedule" ForeColor="Red" ErrorMessage="Please enter Sch Date"
                                                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ClientItemTemplate>
                                                                                        #=ScheduleDate#
                                                                </ClientItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Font-Bold="true"
                                                                    Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="PlnPayID" HeaderText="" UniqueName="PlnPayID">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbplnpayid" runat="server" Width="0px">
                                                                    </telerik:RadTextBox>
                                                                </EditItemTemplate>
                                                                <ClientItemTemplate>
                                                                                    #=PlnPayID #
                                                                </ClientItemTemplate>
                                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteColumn">
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="true" />
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="true" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <telerik:RadListBox ID="rlbPlnPayrollSch" runat="server" Style="display: none;">
                                                </telerik:RadListBox>
                                                <telerik:RadListBox ID="rlbPlnPayrollSchDelete" runat="server" Style="display: none;">
                                                </telerik:RadListBox>
                                            </td>
                                        </tr>
                                         <tr align="center">
                                                            <td valign="top" >
                                                                <telerik:RadButton ID="rbClose" runat="server" ToolTip="Close" Text="Close" AutoPostBack="false"
                                                                    Width="70px"  OnClientClicked="rbClose_OnClientClicked" >
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                    </table>
                                    </table>
                                </ContentTemplate>
                            </telerik:RadWindow>
                        </td>
                    </tr>
                    <tr>
                        <td>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    <telerik:RadAjaxLoadingPanel ID="ralpPlnPayrollSch" runat="server">
    </telerik:RadAjaxLoadingPanel>
</div>
