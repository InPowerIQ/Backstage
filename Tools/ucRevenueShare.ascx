<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucRevenueShare.ascx.vb"
    Inherits="Tools_ucRevenueShare" %>
<asp:HiddenField ID="hfContractID" runat="server" />
<asp:HiddenField ID="hfProcGroupID" runat="server" />
<asp:HiddenField ID="hfRevHealthCenterid" runat="server" />
<asp:HiddenField ID="hfTierType" runat="server" />
<asp:HiddenField ID="hfcodefrom" runat="server" />
<asp:HiddenField ID="hfcodeto" runat="server" />
<asp:HiddenField ID="hfContractMode" runat="server" />
<asp:HiddenField ID="hfProcGroupMode" runat="server" />
<asp:HiddenField ID="hfRevShareEditInsert" runat="server" />
<asp:HiddenField ID="hfRangesEditInsert" runat="server" />
<asp:HiddenField ID="hfContractEditInsert" runat="server" />
<asp:HiddenField ID="hfProcGroupKeyValue" runat="server" />
<asp:HiddenField ID="hfRevShareKeyValue" runat="server" />
<asp:HiddenField ID="hfRangesKeyValue" runat="server" />
<asp:HiddenField ID="hfdefault" runat="server" />
<telerik:RadScriptBlock ID="rsbRevShare" runat="server">
    <script type="text/javascript" language="javascript">
        var rtbschoolper;
        var rtbourper;
        var alertFlag = "YES";
        var gridCmdName = "";
        var editedProcCodeFrom;
        var editedProcCodeTo;
        var ProcGroupID;
        var ProcGroupName;
        var IsProcGroupEdit = false
        var IsRangeEdit = false
        var IsRevenueEdit = false
        var ProcCodeFrom;
        var ProcCodeTo, TierToValue, TierFromValue;
        var ValidCodeFromCount = "";
        var ValidCodeToCount = "";
        var AllowProcGrpRowSelect = "Y";
        var SelectedIndex;

        function radgrid_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }


        function radgrid_OnRowSelecting(sender, args) {

            if (AllowProcGrpRowSelect == "Y") {

                if (document.getElementById("<%= hfRevShareEditInsert.ClientID %>").value == "True" || document.getElementById("<%= hfRangesEditInsert.ClientID %>").value == "True" || document.getElementById("<%= hfContractEditInsert.ClientID %>").value == "True") {
                    alert("Please save or cancel the Changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowProcGrpRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                    AllowProcGrpRowSelect = "Y"
                }
            }
        }

        // Procedure Group grid OnCommand

        function rgProcGroup_OnCommand(sender, args) {


            if (args.get_commandName() == "InitInsert") {

                var rtbProcGroupName = document.getElementById("rtbProcGroupName");

                if (rtbProcGroupName != null) {
                    rtbProcGroupName.focus();
                }
            }



            if (args.get_commandName() == "InitInsert" || args.get_commandName() == "Edit") {

                if (document.getElementById("<%= hfRevShareEditInsert.ClientID %>").value == "True") {

                    alert("Please save or cancel Revenue Share");
                    args.set_cancel(true);
                }

                if (document.getElementById("<%= hfRangesEditInsert.ClientID %>").value == "True") {

                    alert("Please save or cancel Ranges");
                    args.set_cancel(true);
                }


                if (document.getElementById("<%= hfContractMode.ClientID %>").value == "Edit") {

                    alert("Please save or cancel the Contract");
                    args.set_cancel(true);
                }
            }
            if (document.getElementById("<%= hfContractID.ClientID %>").value == "") {
                alert("Please select a Contract");
                args.set_cancel(true);

            }
            if (document.getElementById("<%= hfRevHealthCenterid.ClientID %>").value == "") {
                alert("Please select a HealthCenter");
                args.set_cancel(true);
            }


            if (args.get_commandName() == "Edit" || args.get_commandName() == "Delete") {

                if (!IsProcGroupEdit) {
                    args.set_cancel(true);

                    ProcGroupID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PM_PROC_GROUP_ID");


                    wsPMSystem.GetProcGroupCount(ProcGroupID, "ProcedureGroup",
                   function GetProcGrpNameSuccess(result) {

                       if (result == "Error") {
                           alert("Problem in getting Procedure Group");
                           args.set_cancel(true);

                       }



                       if (result > 0) {

                           if (args.get_commandName() == "Edit") {

                               alert("Invoice transactions are created, cannot able to modify.");
                               args.set_cancel(true);

                           }

                           else {
                               alert("Invoice transactions are created, cannot able to delete.");
                               args.set_cancel(true);
                           }

                       }
                       if (result == 0) {


                           if (args.get_commandName() == "Edit") {
                               args.set_cancel(false);
                               IsProcGroupEdit = true;
                               $find("<%= rgProcGroup.ClientID %>").get_masterTableView().fireCommand("Edit", args.get_commandArgument());


                           }
                           if (args.get_commandName() == "Delete") {

                               ProcGroupName = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PM_PROC_GROUP_NAME");
                               var confirmProcgroup = confirm("Are you sure you want to delete this Procedure Group - " + ProcGroupName + "?");
                               if (confirmProcgroup) {
                                   IsProcGroupEdit = true;
                                   $find("<%= rgProcGroup.ClientID %>").get_masterTableView().fireCommand("Delete", args.get_commandArgument());

                               }

                               else {
                                   IsProcGroupEdit = false;
                                   args.set_cancel(true);
                               }




                           }
                       }
                   }


, function GetProcGrpNameFailure(result) {
    alert(result.get_message());
});
                }

            }

            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("vgProcGroup")) {
                    args.set_cancel(true);
                }
            }
        }





        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        //Ranges grid OnCommand

        function rgRanges_OnCommand(sender, args) {


            gridCmdName = args.get_commandName();


            if (args.get_commandName() == "Edit" || args.get_commandName() == "InitInsert") {
                if (document.getElementById("<%= hfProcGroupMode.ClientID %>").value == "Edit") {

                    alert("Please save or cancel the Procedure Group");
                    args.set_cancel(true);
                }

                if (document.getElementById("<%= hfContractMode.ClientID %>").value == "Edit") {

                    alert("Please save or cancel the Contract");
                    args.set_cancel(true);
                }

            }

            if (document.getElementById("<%= hfContractID.ClientID %>").value == "") {
                alert("Please select a Contract");
                args.set_cancel(true);

            }


            if (args.get_commandName() == "InitInsert") {

                editedProcCodeFrom = undefined;
                editedProcCodeTo = undefined;
            }


            if (document.getElementById("<%= hfRevHealthCenterid.ClientID %>").value == "") {
                alert("Please select a HealthCenter");
                args.set_cancel(true);
            }

            if (document.getElementById("<%= hfProcGroupID.ClientID %>").value == "" && document.getElementById("<%= hfContractID.ClientID %>").value != "" && document.getElementById("<%= hfContractMode.ClientID %>").value == "") {

                alert("Please select Procedure Group");
                args.set_cancel(true);

            }
            if (args.get_commandName() == "PerformInsert") {

                var CodeFrom = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbcodefrom").get_text();
                var CodeTo = $telerik.findControl(sender.get_masterTableView().get_insertItem(), "rcbcodeto").get_text();

                if (CodeTo < CodeFrom) {
                    alert("Code To Should be greater than Code From");
                    args.set_cancel(true);
                }

            }


            if (args.get_commandName() == "Update") {

                var CodeFrom = sender.get_masterTableView().get_editItems()[0].findControl("rcbcodefrom").get_text(); ;
                var CodeTo = sender.get_masterTableView().get_editItems()[0].findControl("rcbcodeto").get_text(); ;

                if (CodeTo < CodeFrom) {
                    alert("Code To Should be greater than Code From");
                    args.set_cancel(true);
                }

            }

            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("vgProcGroupRange")) {
                    args.set_cancel(true);
                }

            }
            if (args.get_commandName() == "PerformInsert") {

                if (ValidCodeFromCount == "0" || ValidCodeToCount == "0") {
                    args.set_cancel(true);

                }

            }

            if (args.get_commandName() == "Update") {

                if (ValidCodeFromCount == "0" || ValidCodeToCount == "0") {

                    args.set_cancel(true);
                }

            }

            if (args.get_commandName() == "Edit") {

                editedProcCodeFrom = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PROC_CODE_FROM");
                editedProcCodeTo = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PROC_CODE_TO");
            }

            if (args.get_commandName() == "Edit" || args.get_commandName() == "Delete") {

                if (!IsRangeEdit) {
                    args.set_cancel(true);
                    ProcGroupID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PM_PROC_GROUP_ID");
                    wsPMSystem.GetProcGroupCount(ProcGroupID, "ProcGroupRanges",
                   function GetProcGrpNameSuccess(result) {



                       if (result == "Error") {
                           alert("Problem in getting Procedure Group Ranges");
                           args.set_cancel(true);

                       }

                       if (result > 0) {


                           if (args.get_commandName() == "Edit") {

                               alert("Invoice transactions are created, cannot able to modify.");
                               args.set_cancel(true);

                           }

                           else {
                               alert("Invoice transactions are created, cannot able to delete.");
                               args.set_cancel(true);
                           }



                       }
                       if (result == 0) {
                           if (args.get_commandName() == "Edit") {
                               IsRangeEdit = true;
                               args.set_cancel(false);

                               $find("<%= rgRanges.ClientID %>").get_masterTableView().fireCommand("Edit", args.get_commandArgument());
                           }

                           if (args.get_commandName() == "Delete") {
                               ProcCodeFrom = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PROC_CODE_FROM");
                               ProcCodeTo = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PROC_CODE_TO");

                               var confirmProcgroup = confirm("Are you sure you want to delete this Procedure Group Range  " + ProcCodeFrom + " - " + ProcCodeTo + "?");
                               if (confirmProcgroup) {
                                   IsRangeEdit = true;
                                   $find("<%= rgRanges.ClientID %>").get_masterTableView().fireCommand("Delete", args.get_commandArgument());

                               }

                               else {
                                   IsRangeEdit = false;
                                   args.set_cancel(true);
                               }

                           }
                       }
                   }
, function GetProcGrpNameFailure(result) {

    alert(result.get_message());

});
                }


            }


        }


        //Revenue Share grid OnCommand

        function rgRevenueShare_OnCommand(sender, args) {

            if (args.get_commandName() == "Edit" || args.get_commandName() == "InitInsert") {
                if (document.getElementById("<%= hfProcGroupMode.ClientID %>").value == "Edit") {

                    alert("Please save or cancel the Procedure Group");
                    args.set_cancel(true);
                }

                if (document.getElementById("<%= hfContractMode.ClientID %>").value == "Edit") {

                    alert("Please save or cancel the Contract");
                    args.set_cancel(true);
                }

            }

            if (document.getElementById("<%= hfContractID.ClientID %>").value == "") {
                alert("Please select a Contract");
                args.set_cancel(true);
            }

            if (document.getElementById("<%= hfProcGroupID.ClientID %>").value == "" && document.getElementById("<%= hfContractID.ClientID %>").value != "" && document.getElementById("<%= hfContractMode.ClientID %>").value == "") {
                alert("Please Select Procedure Group");
                args.set_cancel(true);

            }
            if (args.get_commandName() == "Edit" || args.get_commandName() == "Delete") {
                if (!IsRevenueEdit) {
                    args.set_cancel(true);

                    RevShareID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PM_REV_SHARE_ID");
                    wsPMSystem.GetProcGroupCount(RevShareID, "RevenueShare",
                   function GetProcGrpNameSuccess(result) {

                       if (result == "Error") {
                           alert("Problem in getting Procedure Group");
                           args.set_cancel(true);

                       }


                       if (result > 0) {
                           if (args.get_commandName() == "Edit") {

                               alert("Invoice transactions are created, cannot able to modify.");
                               args.set_cancel(true);

                           }

                           else {
                               alert("Invoice transactions are created, cannot able to delete.");
                               args.set_cancel(true);
                           }



                       }
                       if (result == 0) {


                           if (args.get_commandName() == "Edit") {
                               IsRevenueEdit = true;
                               args.set_cancel(false);

                               $find("<%= rgRevenueShare.ClientID %>").get_masterTableView().fireCommand("Edit", args.get_commandArgument());


                           }

                           if (args.get_commandName() == "Delete") {
                               TierFromValue = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].findElement("lblTierFrom").innerHTML;
                               TierToValue = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].findElement("lblTierto").innerHTML;

                               var confirmRevShare = confirm("Are you sure you want to delete this Revenue Share " + TierFromValue + " - " + TierToValue + "?");
                               if (confirmRevShare) {
                                   IsRevenueEdit = true;
                                   $find("<%= rgRevenueShare.ClientID %>").get_masterTableView().fireCommand("Delete", args.get_commandArgument());

                               }

                               else {
                                   IsRevenueEdit = false;
                                   args.set_cancel(true);
                               }

                           }
                       }
                   }




, function GetProcGrpNameFailure(result) {
    alert(result.get_message());
});
                }

            }


            if (document.getElementById("<%= hfRevHealthCenterid.ClientID %>").value == "") {
                alert("Please select a HealthCenter");
                args.set_cancel(true);

            }

            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("vgRevShare")) {
                    args.set_cancel(true);
                }
            }
        }

        function VaildatePercentage(sender, args) {

            var rtbschoolper = $find(sender.id.replace("cvOurPer", "rtbschoolper")).get_value();
            var rtbourper = $find(sender.id.replace("cvOurPer", "rtbOurPer")).get_value();
            if (rtbschoolper + rtbourper != 100) {
                alert("The Total Percentage Should be Equal to 100");
                args.IsValid = false;
            }

        }

        // Codefrom 


        function rcbCodefrom_OnClientSelectedIndexChanged(sender, args) {

            if (sender.get_text() != "" && sender.get_value() != "") {
                document.getElementById("<%=hfcodefrom.ClientID %>").value = args.get_item().get_attributes().getAttribute("prc_code");

            }

        }

        function rcbCodefrom_OnClientItemRequesting(sender, args) {
            sender.trackChanges();

            if (editedProcCodeFrom == undefined) {

                args.get_context()["match"] = sender.get_text();
            }
            else {
                args.get_context()["match"] = editedProcCodeFrom;
            }
            args.get_context()["mode"] = gridCmdName;
        }


        function rcbCodefrom_OnClientItemsRequested(sender, args) {

            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {

                    if (editedProcCodeFrom != undefined) {

                        var item = sender.get_items().getItem(0);
                        if (item != null) {
                            item.select();
                        }
                        editedProcCodeFrom = undefined;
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
                            alert("Problem in getting procedure codes. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }



        function rcbCodefrom_OnClientLoad(sender, args) {
            sender.requestItems();
        }


        function rcbCodefrom_OnClientDropDownClosed(sender, args) {

            if (sender.get_selectedItem() != null) {
                sender.set_text(sender.get_selectedItem().get_attributes().getAttribute("prc_code"));
            }
        }


        function rcbCodefrom_OnClientSelectedIndexChanging(sender, args) {

            if (args.get_item() != null) {

                args.get_item().set_text(args.get_item().get_attributes().getAttribute("prc_code"));
            }
        }

        function rcbCodefrom_OnClientDropDownClosing(sender, args) {
            ValidCodeFromCount = sender.get_items().get_count();

            if (sender.get_items().get_count() == 0 && sender.get_text() != "Select") {

                alert("Please select valid Procedure Code");
                args.set_cancel(false);

            }


        }


        // Code to
        function rcbCodeto_OnClientSelectedIndexChanged(sender, args) {


            if (sender.get_text() != "" && sender.get_value() != "") {
                document.getElementById("<%=hfcodeto.ClientID %>").value = args.get_item().get_attributes().getAttribute("prc_code");

            }
            else {
                sender.set_text("");
                sender.set_value("");
            }
        }

        function rcbCodeto_OnClientItemRequesting(sender, args) {
            sender.trackChanges();
            if (editedProcCodeTo == undefined) {
                args.get_context()["match"] = sender.get_text();
            }
            else {
                args.get_context()["match"] = editedProcCodeTo;
            }
            args.get_context()["mode"] = gridCmdName;
        }


        function rcbCodeto_OnClientItemsRequested(sender, args) {

            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {

                    if (editedProcCodeTo != undefined) {
                        var item = sender.get_items().getItem(0);
                        if (item != null) {
                            item.select();
                        }
                        editedProcCodeTo = undefined;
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
                            alert("Problem in getting procedure codes. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }

        function rcbCodeto_OnClientLoad(sender, args) {

            sender.requestItems();
        }

        function rcbCodeto_OnClientDropDownClosed(sender, args) {
            if (sender.get_selectedItem() != null) {


                sender.findItemByValue(sender.get_selectedItem().get_value()).select();
                sender.set_text(sender.get_selectedItem().get_attributes().getAttribute("prc_code"));
            }
        }

        function rcbCodeto_OnClientSelectedIndexChanging(sender, args) {

            args.get_item().set_text(args.get_item().get_attributes().getAttribute("prc_code"));


        }


        function rcbcodeto_OnClientDropDownClosing(sender, args) {
            ValidCodeToCount = sender.get_items().get_count();

            if (sender.get_items().get_count() == 0 && sender.get_text() != "Select") {

                alert("Please select valid Procedure Code");
                args.set_cancel(false);

            }

        }


        //Validation for SchoolCost be positive
        function Validate_SchoolCost(sender, args) {

            var SchoolCost = $find(sender.id.replace("cvSchoolCost", "rtbProcCost")).get_value();

            if (SchoolCost < 0)
                args.IsValid = false;

        }


        function rtbProcGroupName_Onload(sender) {
            sender.focus();
        }


        function rtbtierfrom_OnLoad(sender) {
            sender.focus();

        }
    </script>
</telerik:RadScriptBlock>
<table width="100%" style="table-layout: fixed;">
    <tr>
        <td valign="top">
            <telerik:RadGrid ID="rgProcGroup" runat="server" DataSourceID="edsProcGroups" GridLines="none"
                AllowSorting="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                AllowAutomaticDeletes="true" Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                <ClientSettings EnablePostBackOnRowClick="true">
                    <ClientEvents OnCommand="rgProcGroup_OnCommand" OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                    <Selecting AllowRowSelect="true" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                </ClientSettings>
                <ValidationSettings ValidationGroup="vgProcGroup" />
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PM_PROC_GROUP_ID,PM_PROC_GROUP_NAME,DEFAULT_FLAG"
                    DataSourceID="edsProcGroups" EditMode="InPlace" AllowMultiColumnSorting="true"
                    ClientDataKeyNames="PM_PROC_GROUP_ID,PM_PROC_GROUP_NAME" CommandItemDisplay="Top"
                    Width="100%">
                    <CommandItemSettings AddNewRecordText="Add Procedure Group" RefreshText="" />
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="PM_PROC_GROUP_NAME" FilterControlAltText="Filter PM_PROC_GROUP_NAME column"
                            HeaderText="Group Name" SortExpression="PM_PROC_GROUP_NAME" UniqueName="PM_PROC_GROUP_NAME">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbProcGroupName" runat="server" TabIndex="201" Width="80%"
                                    ClientEvents-OnLoad="rtbProcGroupName_Onload" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Text='<%# Bind("PM_PROC_GROUP_NAME") %>'>
                                </telerik:RadTextBox>
                                <asp:Label ID="lblProcName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvProcGroup" runat="server" ControlToValidate="rtbProcGroupName"
                                    Display="Dynamic" SkinID="Nobold" ErrorMessage="Please enter Group Name" ForeColor="Red"
                                    ValidationGroup="vgProcGroup"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblProcGroupName" runat="server" SkinID="NoBold" Text='<%# Eval("PM_PROC_GROUP_NAME") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="180px" />
                            <ItemStyle Font-Bold="true" HorizontalAlign="Left" Width="180px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DEFAULT_FLAG" FilterControlAltText="Filter DEFAULT_FLAG column"
                            HeaderText="Default?" SortExpression="DEFAULT_FLAG" UniqueName="DEFAULT_FLAG">
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkDefault" TabIndex="202" runat="server" Checked='<%# IF(Eval("DEFAULT_FLAG") Is DBNull.Value, "False", IIF(Eval("DEFAULT_FLAG") = "Y", "True", "False")) %>' />
                                <asp:Label ID="lblEditDefault" runat="server" Checked='<%# IF(Eval("DEFAULT_FLAG") Is DBNull.Value, "False", IIF(Eval("DEFAULT_FLAG") = "Y", "True", "False")) %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkDefault" runat="server" Enabled="false" Checked='<%# IF(Eval("DEFAULT_FLAG") Is DBNull.Value, "False", IIF(Eval("DEFAULT_FLAG") = "Y", "True", "False")) %>' />
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="60px" />
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="60px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="NOTES" FilterControlAltText="Filter NOTES column"
                            HeaderText="Notes" SortExpression="NOTES" UniqueName="NOTES">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbNotes" runat="server" TabIndex="203" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="80%" Text='<%# Bind("NOTES") %>'>
                                </telerik:RadTextBox>
                                <asp:Label ID="lblEditNotes" runat="server" SkinID="NoBold" Visible="false" Text='<%# Eval("NOTES") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblNotes" runat="server" SkinID="NoBold" Text='<%# Eval("NOTES") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="200px" />
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="200px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PM_PROC_GRP_PER_MET_VAL.PERIOD_MET_VALUE"
                            DataType="System.Decimal" FilterControlAltText="Filter PM_PROC_GRP_PER_MET_VAL.PERIOD_MET_VALUE column"
                            HeaderText="Met Value" SortExpression="PM_PROC_GRP_PER_MET_VAL.PERIOD_MET_VALUE"
                            UniqueName="PM_PROC_GRP_PER_MET_VAL.PERIOD_MET_VALUE">
                            <ItemTemplate>
                                <asp:Label ID="lblPeriodMetValue" runat="server" SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="90px" />
                            <ItemStyle HorizontalAlign="Right" Width="90px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="DeleteColumn">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
        <td valign="top">
            <telerik:RadGrid ID="rgRanges" runat="server" Width="100%" DataSourceID="edsProcGroupRanges"
                AllowSorting="true" AllowAutomaticInserts="true" AllowAutomaticDeletes="true"
                GridLines="none" GroupPanelPosition="Top" AllowAutomaticUpdates="true" ResolvedRenderMode="Classic">
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnCommand="rgRanges_OnCommand" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                </ClientSettings>
                <ValidationSettings ValidationGroup="vgProcGroupRange" />
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="InPlace"
                    AllowMultiColumnSorting="true" ClientDataKeyNames="PROC_CODE_FROM,PROC_CODE_TO,PM_PROC_GRP_RANGE_ID,PM_PROC_GROUP_ID"
                    DataKeyNames="PM_PROC_GRP_RANGE_ID,PROC_CODE_FROM,PROC_CODE_TO" DataSourceID="edsProcGroupRanges"
                    Width="100%">
                    <CommandItemSettings AddNewRecordText="Add Procedure Group Range" RefreshText="" />
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="PROC_CODE_FROM" FilterControlAltText="Filter PROC_CODE_FROM column"
                            HeaderText="Code From" SortExpression="PROC_CODE_FROM" UniqueName="PROC_CODE_FROM">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbcodefrom" DropDownWidth="300px" runat="server" TabIndex="301"
                                    EnableItemCaching="false" OnPreRender="rcbcodefrom_PreRender" EnableVirtualScrolling="true"
                                    OnClientDropDownClosed="rcbCodefrom_OnClientDropDownClosed" MaxLength="10" OnClientLoad="rcbCodefrom_OnClientLoad"
                                    EnableLoadOnDemand="true" OnClientDropDownClosing="rcbCodefrom_OnClientDropDownClosing"
                                    EmptyMessage="Select" Height="250px" HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbCodefrom_OnClientSelectedIndexChanged"
                                    OnClientDropDownOpening="rcbCodefrom_OnClientLoad" OnClientItemsRequesting="rcbCodefrom_OnClientItemRequesting"
                                    OnClientItemsRequested="rcbCodefrom_OnClientItemsRequested" Width="88%" OnClientSelectedIndexChanging="rcbCodefrom_OnClientSelectedIndexChanging">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblCode" runat="server" Text="Code">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 270px;">
                                                    <asp:Label ID="lblDescription" runat="server" Text="Description">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td align="left" style="width: 80px;">
                                                                               #= Text #
                                                                         </td>
                                                                             <td align="left" >
                                                                                   #= Attributes.description #     
                                                                                  </td>
                                                                              </tr>
                                                                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetProccodes">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblReqProcodefrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvProcode" runat="server" ControlToValidate="rcbcodefrom"
                                    Display="Dynamic" ErrorMessage="Please enter Code From" ForeColor="Red" ValidationGroup="vgProcGroupRange"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblProcCodeFrom" SkinID="NoBold" runat="server" Text='<%# Bind("PROC_CODE_FROM") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="100px" />
                            <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PROC_CODE_TO" FilterControlAltText="Filter PROC_CODE_TO column"
                            HeaderText="Code To" SortExpression="PROC_CODE_TO" UniqueName="PROC_CODE_TO">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbcodeto" DropDownWidth="300px" runat="server" TabIndex="302"
                                    EnableVirtualScrolling="true" OnClientDropDownClosed="rcbCodeto_OnClientDropDownClosed"
                                    OnClientDropDownClosing="rcbcodeto_OnClientDropDownClosing" OnPreRender="rcbcodeto_PreRender"
                                    OnClientLoad="rcbCodeto_OnClientLoad" HighlightTemplatedItems="true" EnableLoadOnDemand="true"
                                    EmptyMessage="Select" OnClientItemsRequesting="rcbCodeto_OnClientItemRequesting"
                                    Height="250px" OnClientSelectedIndexChanged="rcbCodeto_OnClientSelectedIndexChanged"
                                    OnClientDropDownOpening="rcbCodeto_OnClientLoad" OnClientItemsRequested="rcbCodeto_OnClientItemsRequested"
                                    Width="84%" OnClientSelectedIndexChanging="rcbCodeto_OnClientSelectedIndexChanging">
                                    <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetProccodes">
                                    </WebServiceSettings>
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblCode" runat="server" Text="Code">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 270px;">
                                                    <asp:Label ID="lblDescription" runat="server" Text="Description">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td align="left" style="width: 80px;">
                                                                               #= Text #
                                                                         </td>
                                                                             <td align="left" >
                                                                                   #= Attributes.description #     
                                                                                  </td>
                                                                              </tr>
                                                                                        </table>
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblReqProcodeto" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvProcodeto" runat="server" ControlToValidate="rcbcodeto"
                                    Display="Dynamic" ErrorMessage="Please enter Code To" ForeColor="Red" ValidationGroup="vgProcGroupRange"></asp:RequiredFieldValidator>
                                <asp:CustomValidator ID="cvCodeto" runat="server" ControlToValidate="rcbcodeto" ErrorMessage=""
                                    ValidationGroup="vgProcGroupRange"></asp:CustomValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblProcCodeto" SkinID="NoBold" runat="server" Text='<%# Bind("PROC_CODE_TO") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="110px" />
                            <ItemStyle Width="110px" HorizontalAlign="Left" VerticalAlign="Top" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PROC_COST" DataType="System.Decimal" FilterControlAltText="Filter PROC_COST column"
                            HeaderText="School Cost" SortExpression="PROC_COST" UniqueName="PROC_COST">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rtbProcCost" runat="server" NumberFormat-DecimalDigits="2"
                                    TabIndex="303" OnPreRender="rtbProcCost_PreRender" NumberFormat-GroupSeparator=","
                                    Width="70px" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("PROC_COST") %>'
                                    Style="text-align: right;">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblReqProcodeCOST" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvProcCost" runat="server" ControlToValidate="rtbProcCost"
                                    Display="Dynamic" ErrorMessage="Please enter School Cost" ForeColor="Red" ValidationGroup="vgProcGroupRange"></asp:RequiredFieldValidator>
                                <asp:CustomValidator ID="cvSchoolCost" runat="server" ForeColor="Red" ControlToValidate="rtbProcCost"
                                    ErrorMessage="School Cost Should be Positive" ClientValidationFunction="Validate_SchoolCost"
                                    Display="Dynamic" ValidationGroup="vgProcGroupRange"></asp:CustomValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblProccost" SkinID="NoBold" runat="server" Text='<%# string.Format("{0:n2}",Eval("PROC_COST")) %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="100px" />
                            <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="Top" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                            HeaderText="Active?" SortExpression="ACTIVE_FLAG" UniqueName="ACTIVE_FLAG">
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkEditActiveFlag" runat="server" OnPreRender="chkActiveFlag_PreRender"
                                    TabIndex="304" Checked='<%# IF(Eval("ACTIVE_FLAG") Is DBNull.Value, "False", IIF(Eval("ACTIVE_FLAG") = "Y", "True", "False")) %>' /></EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkItemActiveFlag" runat="server" Checked='<%# IF(Eval("ACTIVE_FLAG") Is DBNull.Value, "False", IIF(Eval("ACTIVE_FLAG") = "Y", "True", "False")) %>'
                                    Enabled="false" /></ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="50px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="DeleteColumn">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsProcGroupRanges" runat="server" DefaultContainerName="PMContractSetup"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="PM_PROC_GROUP_RANGES" OrderBy="it.PROC_CODE_TO ASC" Where="it.PM_PROC_GROUP_ID=@PM_PROC_GROUP_ID">
                <WhereParameters>
                    <asp:ControlParameter ControlID="rgProcGroup" Name="PM_PROC_GROUP_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="rgProcGroup" Name="PM_PROC_GROUP_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                    <asp:Parameter Name="PROC_CODE_TO" DbType="String" />
                    <asp:Parameter Name="PROC_CODE_FROM" DbType="String" />
                    <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:ControlParameter ControlID="rgProcGroup" Name="PM_PROC_GROUP_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                    <asp:Parameter Name="PROC_CODE_FROM" DbType="String" />
                    <asp:Parameter Name="PROC_CODE_TO" DbType="String" />
                    <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                </UpdateParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgRevenueShare" runat="server" DataSourceID="edsRevenueShare"
                AllowSorting="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                AllowAutomaticDeletes="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                Width="100%">
                <ValidationSettings ValidationGroup="vgRevShare" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnCommand="rgRevenueShare_OnCommand" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PM_REV_SHARE_ID" CommandItemDisplay="Top"
                    AllowMultiColumnSorting="true" EditMode="InPlace" DataSourceID="edsRevenueShare"
                    ClientDataKeyNames="PM_PROC_GROUP_ID,PM_REV_SHARE_ID,TIER_FROM_VALUE,TIER_TO_VALUE"
                    Width="100%">
                    <CommandItemSettings AddNewRecordText="Add Revenue Share" RefreshText="" />
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="" DataType="System.Decimal" FilterControlAltText="Filter TIER_FROM_VALUE column"
                            HeaderText="Type" SortExpression="" UniqueName="">
                            <EditItemTemplate>
                                <asp:Label ID="lblEtype" SkinID="NoBold" runat="server"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblType" runat="server" SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="80px" VerticalAlign="Top" />
                            <ItemStyle VerticalAlign="Top" Width="80px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TIER_FROM_VALUE" DataType="System.Decimal"
                            FilterControlAltText="Filter TIER_FROM_VALUE column" HeaderText="Tier From Value"
                            SortExpression="TIER_FROM_VALUE" UniqueName="TIER_FROM_VALUE">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rtbtierfrom" runat="server" ClientEvents-OnLoad="rtbtierfrom_OnLoad"
                                    TabIndex="101" Text='<%# Bind("TIER_FROM_VALUE") %>' Width="90%" MaxLength="12"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right;">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblReqtierfrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvtierfrom" runat="server" ControlToValidate="rtbTierfrom"
                                    Display="Dynamic" ErrorMessage="Please enter Tier From Value" ForeColor="Red"
                                    ValidationGroup="vgRevShare"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTierFrom" SkinID="NoBold" runat="server" Text='<%# Eval("TIER_FROM_VALUE") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="120px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TIER_TO_VALUE" DataType="System.Decimal" FilterControlAltText="Filter TIER_TO_VALUE column"
                            HeaderText="Tier To Value" SortExpression="TIER_TO_VALUE" UniqueName="TIER_TO_VALUE">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rtbTierTo" runat="server" TabIndex="102" MaxLength="12"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="85%" Text='<%# Bind("TIER_TO_VALUE") %>'
                                    Style="text-align: right;">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblReqtierto" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvtierTo" runat="server" ControlToValidate="rtbTierTo"
                                    Display="Dynamic" ErrorMessage="Please enter Tier To Value" ForeColor="Red" ValidationGroup="vgRevShare"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvTierto" runat="server" Display="Dynamic" ForeColor="Red"
                                    ControlToValidate="rtbTierTo" Type="Double" ValidationGroup="vgRevShare" ErrorMessage="Tier To value should be greater than Tier From value"
                                    ControlToCompare="rtbtierfrom" Operator="GreaterThanEqual"></asp:CompareValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTierto" runat="server" SkinID="NoBold" Text='<%# Eval("TIER_TO_VALUE") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="120px" VerticalAlign="Top" />
                            <ItemStyle HorizontalAlign="Right" Width="120px" VerticalAlign="Top" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="SCHOOL_PERCENTAGE" DataType="System.Decimal"
                            FilterControlAltText="Filter SCHOOL_PERCENTAGE column" HeaderText="School %"
                            SortExpression="SCHOOL_PERCENTAGE" UniqueName="SCHOOL_PERCENTAGE">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rtbschoolper" NumberFormat-DecimalDigits="2" Width="80%"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="103" MaxLength="6" runat="server"
                                    Text='<%# Bind("SCHOOL_PERCENTAGE") %>' Style="text-align: right;">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblSchoolper" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvSchoolPer" runat="server" ControlToValidate="rtbschoolper"
                                    Display="Dynamic" ErrorMessage="Please enter School %" ForeColor="Red" ValidationGroup="vgRevShare"></asp:RequiredFieldValidator>
                                <asp:RangeValidator ID="ragOurPer" runat="server" ControlToValidate="rtbschoolper"
                                    Type="Double" Display="Dynamic" MinimumValue="0.00" MaximumValue="100" ErrorMessage="School % should be 0.00 to 100"
                                    ForeColor="Red" ValidationGroup="vgRevShare"></asp:RangeValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblSchoolper" runat="server" SkinID="NoBold" Text='<%# string.Format("{0:n2}", Eval("SCHOOL_PERCENTAGE")) %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="true" VerticalAlign="Top"
                                Width="100px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="OUR_PERCENTAGE" DataType="System.Decimal"
                            FilterControlAltText="Filter OUR_PERCENTAGE column" HeaderText="Vivature %" SortExpression="OUR_PERCENTAGE"
                            UniqueName="OUR_PERCENTAGE">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rtbOurPer" NumberFormat-DecimalDigits="2" runat="server"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="104" MaxLength="6" Width="80%"
                                    Text='<%# Bind("OUR_PERCENTAGE") %>' Style="text-align: right;">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblOurper" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvOurPer" runat="server" ControlToValidate="rtbOurPer"
                                    Display="Dynamic" ErrorMessage="Please enter Vivature %" ForeColor="Red" ValidationGroup="vgRevShare"></asp:RequiredFieldValidator>
                                <asp:CustomValidator ID="cvOurPer" runat="server" ControlToValidate="rtbOurPer" ClientValidationFunction="VaildatePercentage"
                                    ErrorMessage="" ValidationGroup="vgRevShare"></asp:CustomValidator>
                                <asp:RangeValidator ID="rgOurPer" runat="server" ControlToValidate="rtbOurPer" Type="Double"
                                    Display="Dynamic" MinimumValue="0.00" MaximumValue="100" ErrorMessage="Vivature % should be 0.00 to 100"
                                    ForeColor="Red" ValidationGroup="vgRevShare"></asp:RangeValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblOurper" runat="server" SkinID="NoBold" Text='<%# string.Format("{0:n2}", Eval("OUR_PERCENTAGE")) %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="true" VerticalAlign="Top"
                                Width="100px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="DeleteColumn">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsRevenueShare" runat="server" DefaultContainerName="PMContractSetup"
                EnableDelete="True" EnableFlattening="False" OrderBy="it.TIER_TO_VALUE ASC" EnableInsert="True"
                EnableUpdate="True" EntitySetName="PM_REVENUE_SHARES" Where="it.PM_PROC_GROUP_ID=@PM_PROC_GROUP_ID">
                <WhereParameters>
                    <asp:ControlParameter ControlID="rgProcGroup" Name="PM_PROC_GROUP_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="rgProcGroup" Name="PM_PROC_GROUP_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:ControlParameter ControlID="rgProcGroup" Name="PM_PROC_GROUP_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                </UpdateParameters>
            </asp:EntityDataSource>
        </td>
    </tr>
    <tr>
        <td align="center">
            <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>
        </td>
    </tr>
</table>
<asp:EntityDataSource ID="edsProcGroups" runat="server" DefaultContainerName="PMContractSetup"
    EnableDelete="True" EnableFlattening="False" Include="PM_PROC_GRP_PER_MET_VAL"
    EnableInsert="True" EnableUpdate="True" EntitySetName="PM_PROC_GROUPS" Where="it.PM_CONTRACT_ID=@PM_CONTRACT_ID">
    <WhereParameters>
        <asp:ControlParameter ControlID="hfContractID" Name="PM_CONTRACT_ID" DbType="Int32"
            PropertyName="Value" />
    </WhereParameters>
    <InsertParameters>
        <asp:ControlParameter ControlID="hfContractID" Name="PM_CONTRACT_ID" DbType="Int32"
            PropertyName="Value" />
        <asp:Parameter Name="DEFAULT_FLAG" DbType="String" />
    </InsertParameters>
    <UpdateParameters>
        <asp:ControlParameter ControlID="hfContractID" Name="PM_CONTRACT_ID" DbType="Int32"
            PropertyName="Value" />
        <asp:Parameter Name="DEFAULT_FLAG" DbType="String" />
    </UpdateParameters>
</asp:EntityDataSource>
