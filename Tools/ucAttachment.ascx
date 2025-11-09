<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucAttachment.ascx.vb"
    Inherits="ucAttachment" %>
<%@ Register Src="~/Tools/ucImageHistory.ascx" TagName="ucImageHistory" TagPrefix="uc" %>
<telerik:RadScriptBlock ID="rsbAttachment" runat="server">
    <script type="text/javascript">
        var lockAttFlag = "Y", AtteditedIndex, AttachmentID;
        var ShowLoadingPanel = '';

        function rwAttachment_OnClientShow(sender, args) {
            rgAttachment_GridCreated($find("<%= rgAttachment.ClientID %>"), '');
            ResizeAttachmentWindow()
            document.getElementById("<%=divAttachmt.ClientID %>").style.Width = browserWinWidth - 500 + "px";
            document.getElementById("<%=divAttachmt.ClientID %>").style.Height = browserWinHeight - 100 + "px";
        }

        function rcbAttType_OnClientSelectedIndexChanged(sender, args) {
            var rcbAttType = sender.get_id();
            if (args.get_item() != null) {
                var lblAttTypeDescItem = args.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                $find(rcbAttType.replace("rcbAttType", "rtbAttTypeDesc")).set_value(lblAttTypeDescItem.replace("<em>", "").replace("</em>", ""));
            }
            else {
                $find(rcbAttType.replace("rcbAttType", "rtbAttTypeDesc")).set_value("");
            }

        }

        function ibViewAttachment_OnClientClick(att_id, ItemIndex) {
            $find("<%= ralpAttachment.ClientID %>").show("<%= tblAttachments.ClientID %>");
            //            document.getElementById("<%=hfViewAttId.ClientID %>").value = att_id;
            $find("<%= rgAttachment.ClientID %>").get_masterTableView().clearSelectedItems();
            $find("<%= rgAttachment.ClientID %>").get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
            wsClaims.GetAttachmentImage(att_id, RunAttachmentSuccess, RunAttachmentFailure);
            //            document.getElementById("<%=btnViewAttach.ClientID %>").click();
            return false;
        }

        function RunAttachmentSuccess(retval) {
            if (retval.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfViewAttId.ClientID %>").value = retval.split("|")[1];
                $find("<%= ralpAttachment.ClientID %>").hide("<%= tblAttachments.ClientID %>");
                document.getElementById("<%=btnViewAttach.ClientID %>").click();
            }
            else {
                $find("<%= ralpAttachment.ClientID %>").hide("<%= tblAttachments.ClientID %>");
                alert(retval.split("|")[0]);
            }
        }

        function RunAttachmentFailure(retval) {
            $find("<%= ralpAttachment.ClientID %>").hide("<%= tblAttachments.ClientID %>");
            alert(retval.get_message());
        }

        function rcbAttType_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                    sender.commitChanges();
                }
            }
        }

        function rwAttachment_OnClientClose(sender, eventArgs) {
            var rgAttachment = $find("<%= rgAttachment.ClientID %>").get_masterTableView();
            document.getElementById("<%=hfCurrentContextAttchmtId.ClientID %>").value = "";
            document.getElementById("<%=hfGrpId.ClientID %>").value = "";
            document.getElementById("<%=hfPlnId.ClientID %>").value = "";
            document.getElementById("<%=hfOutCorId.ClientID %>").value = "";
            document.getElementById("<%=hfLetId.ClientID %>").value = "";
            document.getElementById("<%=hfClmHdrId.ClientID %>").value = "";
            document.getElementById("<%=hfReplocid.ClientID %>").value = "";
            document.getElementById("<%=hfTryId.ClientID %>").value = "";
            document.getElementById("<%=hfGrpASOTxnId.ClientID %>").value = "";
            document.getElementById("<%=hfComRecHdrId.ClientID %>").value = "";
            document.getElementById("<%=hfRefRecId.ClientID %>").value = "";
            document.getElementById("<%=hfPortOthrLnkId.ClientID %>").value = "";
            document.getElementById("<%=hfEmpPayInfoId.ClientID %>").value = "";
            document.getElementById("<%=hfClntPayInfoId.ClientID %>").value = "";
            document.getElementById("<%=hfCommgrpId.ClientID %>").value = "";
            document.getElementById("<%=hfGrpComDocId.ClientID %>").value = "";
            document.getElementById("<%=hfReleaseNotId.ClientID %>").value = "";
            document.getElementById("<%=hfPMRecId.ClientID %>").value = "";
            document.getElementById("<%=hfShowHierarchy.ClientID %>").value = "";
            document.getElementById("<%= hfShowAccumulator.ClientID %>").value = "";
            document.getElementById("<%= hfBacMenId.ClientID %>").value = "";
            document.getElementById("<%= hfPmARQueueTxnId.ClientID %>").value = "";
            document.getElementById("<%= hfShowAttFilter.ClientID %>").value = "";

            if (rgAttachment != null) {
                rgAttachment.set_dataSource(new Array());
                rgAttachment.dataBind();
                $find("<%= ralpAttachment.ClientID %>").hide("<%= rgAttachment.ClientID %>");
                $find("<%=rwAttachment.ClientID%>").Close();
            }

            // While closing the attachment
            if (typeof ucAttachmentClose == 'function')
                ucAttachmentClose();


        }

        function rgAttachment_GridCreated(sender, args) {
            ShowLoadingPanel = "FALSE";
            $find("<%= ralpAttachment.ClientID %>").hide("<%= rgAttachment.ClientID %>");
            var scrollArea = sender.GridDataDiv;
            var gridMaxHt = 280;
            var rwAttachment = $find("<%=rwAttachment.ClientID%>");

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
            if (rwAttachment != null) {
                rwAttachment.set_height(document.getElementById("<%= tblAttachments.ClientID %>").clientHeight + 70 + "px");
                //                alert(document.getElementById("<%= tblAttachments.ClientID %>").clientWidth - 20 + "px");
                //                rwAttachment.set_width(document.getElementById("<%= tblAttachments.ClientID %>").clientWidth + "px");
            }
        }


        function ResizeAttachmentWindow() {
            if (typeof (window.innerWidth) == 'number') {
                //Non-IE                  
                browserWinHeight = window.innerHeight;
                browserWinWidth = window.innerWidth;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'                   
                browserWinHeight = document.documentElement.clientHeight;
                browserWinWidth = document.documentElement.clientWidth;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                browserWinHeight = document.body.clientHeight;
                browserWinWidth = document.body.clientWidth;
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }
        function rgAttachment_OnCommand(sender, args) {
            if (args.get_commandName() == "Filter") {
                document.getElementById("<%= hfShowAttFilter.ClientID %>").value = "YES";
            }
            else if (args.get_commandName() == "Sort") {
                if ($telerik.findElement($find("ucAttachment_rwAttachment_C_rgAttachment").get_element(), "lnkAttachFilter") != null) {
                    document.getElementById("<%= hfShowAttFilter.ClientID %>").value = "";
                }
                else if ($telerik.findElement($find("ucAttachment_rwAttachment_C_rgAttachment").get_element(), "lnkHideFltr") != null) {
                    document.getElementById("<%= hfShowAttFilter.ClientID %>").value = "YES";
                }
            }
            $find("<%= ralpAttachment.ClientID %>").show("<%= rgAttachment.ClientID %>");
        }

        function PerformInsert_OnClientClick(sender) {
            if (!Page_ClientValidate("ValidateAttchmt")) {
                Page_BlockSubmit = false;
                return false;
            }
            else {
                $find("<%= ralpAttachment.ClientID %>").show("<%= rgAttachment.ClientID %>");
                return true;
            }

        }

        function insCancel_OnClientClick(sender) {
            $find("<%= ralpAttachment.ClientID %>").show("<%= rgAttachment.ClientID %>");
        }


        //To validate the radupload
        function validateRadUpload(source, e) {
            e.IsValid = false;
            var ruAttachment = source.id.split("cvAttachment")[0] + "ruAttachment";
            var upload = $find(ruAttachment);
            e.IsValid = upload.getUploadedFiles().length != 0;
        }

        function ruAttachment_OnClientFileUploadFailed(sender, args) {
            alert("Problem while uploading. Please contact Administrator");
        }

        function validate_rtbAttDesc(sender, args) {
            var rtbAttDesc = $find(sender.id.replace("cvAttDesc", "rtbAttDesc"));
            if (rtbAttDesc.get_value() == "") {
                sender.innerHTML = "Please enter Description"
                args.isValid = false;
                return false;
            }
        }

        function rgAttachment_OnRowSelected(sender, args) {
            var AttHistryCnt = args._dataKeyValues.AttachmentHistory
            AttachmentID = args._dataKeyValues.att_id;
            var rbAttachHstry = $find(sender.get_id().replace("rgAttachment", "rbAttachHstry"));
            if (AttHistryCnt > 0) {
                rbAttachHstry.get_element().style.display = '';
            }
        }

        function rbAttachHstry_OnClientClicked(sender, args) {
            var rgAttachment = $find("<%=rgAttachment.ClientID %>").get_masterTableView();
            if (AttachmentID != undefined) {
                ucLoadImageHistory(AttachmentID);
            }
        }

        function AddNewRecordButton_OnClientClick(sender) {
            if (ShowLoadingPanel == "TRUE") {
                $find("<%= ralpAttachment.ClientID %>").hide("<%= rgAttachment.ClientID %>");
            }
            else {
                $find("<%= ralpAttachment.ClientID %>").show("<%= rgAttachment.ClientID %>");
            }
        }

        function lnkAttachFilter_OnClientClick(sender) {
            $find("<%= ralpAttachment.ClientID %>").show("<%= rgAttachment.ClientID %>");
        }

        function rcbFltrBAttType_OnClientSelectedIndexChanging(sender, args) {
            document.getElementById("<%= hfShowAttFilter.ClientID %>").value = "YES";
            $find("<%= ralpAttachment.ClientID %>").show("<%= rgAttachment.ClientID %>");
        }

        function rcbFltrBAttType_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
                else if (args.get_domEvent().keyCode == "13") {
                    if (navigator.userAgent.indexOf("Chrome") != -1) {
                        ShowLoadingPanel = "TRUE"
                        $find("<%= ralpAttachment.ClientID %>").show("<%= rgAttachment.ClientID %>");
                    }

                }
            }
        }

        function rbEDIImage_OnClientClicking(sender, args) {
            $find("<%= ralpAttachment.ClientID %>").show("<%= tblAttachments.ClientID %>");
            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                wsClaims.GetAttachmentEDIImage(document.getElementById("<%= hfClmHdrId.ClientID %>").value,"trdx" RunReportSuccess, RunReportFailure);
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsClaims.GetAttachmentEDIImage(document.getElementById("<%= hfClmHdrId.ClientID %>").value,"rdf" RunReportSuccess, RunReportFailure);                            
                            }
                        }
                    }
            }
              //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                               wsClaims.GetAttachmentEDIImage(document.getElementById("<%= hfClmHdrId.ClientID %>").value,"rdf" RunReportSuccess, RunReportFailure);
                            }
                            else {
                              wsClaims.GetAttachmentEDIImage(document.getElementById("<%= hfClmHdrId.ClientID %>").value,"trdx" RunReportSuccess, RunReportFailure);
                            }
                        }
            

        }
        function RunReportSuccess(retval) {
            if (retval.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfFileName.ClientID %>").value = retval.split("|")[1];
                $find("<%= ralpAttachment.ClientID %>").hide("<%= tblAttachments.ClientID %>");
                document.getElementById("<%=btnEDIImage.ClientID %>").click();
            }
            else {
                $find("<%= ralpAttachment.ClientID %>").hide("<%= tblAttachments.ClientID %>");
                alert(retval.split("|")[0]);
            }
        }

        function RunReportFailure(retval) {
            $find("<%= ralpAttachment.ClientID %>").hide("<%= tblAttachments.ClientID %>");
            alert(retval.get_message());
        }
        function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }
    </script>
</telerik:RadScriptBlock>
<div id="divAttachmt" runat="server" class="AttchmtrestrictionZone">
    <table runat="server" cellpadding="0" cellspacing="0" width="100%">
        <tr>
            <td>
                <table id="tblAttach" runat="server" cellpadding="0" cellspacing="0" width="100%">
                    <tr>
                        <td>
                            <asp:HiddenField ID="hfShowAttFilter" runat="server" />
                            <asp:HiddenField ID="hfCurrentContextAttchmtId" runat="server" />
                            <asp:HiddenField ID="hfGrpId" runat="server" />
                            <asp:HiddenField ID="hfPlnId" runat="server" />
                            <asp:HiddenField ID="hfPtyId" runat="server" />
                            <asp:HiddenField ID="hfOutCorId" runat="server" />
                            <asp:HiddenField ID="hfLetId" runat="server" />
                            <asp:HiddenField ID="hfClmHdrId" runat="server" />
                            <asp:HiddenField ID="hfReplocid" runat="server" />
                            <asp:HiddenField ID="hfTryId" runat="server" />
                            <asp:HiddenField ID="hfGrpASOTxnId" runat="server" />
                            <asp:HiddenField ID="hfComRecHdrId" runat="server" />
                            <asp:HiddenField ID="hfRefRecId" runat="server" />
                            <asp:HiddenField ID="hfPortOthrLnkId" runat="server" />
                            <asp:HiddenField ID="hfEmpPayInfoId" runat="server" />
                            <asp:HiddenField ID="hfClntPayInfoId" runat="server" />
                            <asp:HiddenField ID="hfCommgrpId" runat="server" />
                            <asp:HiddenField ID="hfGrpComDocId" runat="server" />
                            <asp:HiddenField ID="hfReleaseNotId" runat="server" />
                            <asp:HiddenField ID="hfPMRecId" runat="server" />
                            <asp:HiddenField ID="hfPmInvRecId" runat="server" />
                            <asp:HiddenField ID="hfBacMenId" runat="server" />
                            <asp:HiddenField ID="hfShowHierarchy" runat="server" />
                            <asp:HiddenField ID="hfFilterExpression" runat="server" />
                            <asp:HiddenField ID="hfShowAccumulator" runat="server" />
                            <asp:HiddenField ID="hfPmARQueueTxnId" runat="server" />
                            <asp:HiddenField ID="hfFileName" runat="server" />
                            <telerik:RadWindow ID="rwAttachment" EnableShadow="true" Behaviors="Close" OnClientClose="rwAttachment_OnClientClose"
                                Title="Attachments" Modal="true" Opacity="100" VisibleStatusbar="false" EnableViewState="false"
                                DestroyOnClose="true" KeepInScreenBounds="true" Width="900px" runat="server"
                                OnClientShow="rwAttachment_OnClientShow">
                                <ContentTemplate>
                                    <asp:UpdatePanel ID="upAttach" runat="server" UpdateMode="Conditional">
                                        <ContentTemplate>
                                            <table id="tblAttachments" runat="server" cellpadding="0" cellspacing="0" width="100%"
                                                style="table-layout: fixed">
                                                <tr>
                                                    <td>
                                                        <table id="tblAttachmtHdr" runat="server" cellpadding="0" cellspacing="0" width="100%">
                                                            <tr id="trGrpAttchmt" runat="server" visible="false">
                                                                <td style="padding-top: 5px; padding-left: 20px">
                                                                    <asp:Label ID="lblGrpAttachmt" runat="server" Text="Group:"></asp:Label>&nbsp;
                                                                    <asp:Label ID="lblGrpName" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                                                </td>
                                                            </tr>
                                                            <tr id="trPlnAttchmt" runat="server" style="display: none">
                                                                <td style="padding-top: 5px; padding-left: 30px">
                                                                    <asp:Label ID="lblPlnAttachmt" runat="server" Text="Plan:"></asp:Label>
                                                                    &nbsp;<asp:Label ID="lblPlanName" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                                                </td>
                                                            </tr>
                                                            <tr id="trPtyAttchmt" runat="server" visible="false">
                                                                <td style="padding-top: 5px; padding-left: 23px">
                                                                    <asp:Label ID="lblPtyAttachmt" runat="server" Text="Party:"></asp:Label>&nbsp;
                                                                    <asp:Label ID="lblPtyName" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                        <table id="tblAttachmtDtl" runat="server" cellpadding="0" cellspacing="0" width="100%"
                                                            style="padding-top: 3px">
                                                            <tr>
                                                                <td style="padding-top: 5px; padding-left: 15px; padding-right: 15px">
                                                                    <table id="tblAttachmt" runat="server" cellpadding="0" cellspacing="0" style="table-layout: fixed">
                                                                        <tr>
                                                                            <td align="center">
                                                                                <telerik:RadGrid ID="rgAttachment" runat="server" Width="820px" AutoGenerateColumns="false"
                                                                                    PagerStyle-Visible="true" PagerStyle-AlwaysVisible="true" AllowPaging="true"
                                                                                    AllowFilteringByColumn="true" GridLines="None" AllowSorting="true" PageSize="10">
                                                                                    <ValidationSettings CommandsToValidate="PerformInsert,Update" ValidationGroup="ValidateAttchmt"
                                                                                        EnableModelValidation="true" />
                                                                                    <GroupingSettings CaseSensitive="false" />
                                                                                    <ClientSettings>
                                                                                        <Selecting AllowRowSelect="true" />
                                                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                                                        <ClientEvents OnGridCreated="rgAttachment_GridCreated" />
                                                                                    </ClientSettings>
                                                                                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" EditMode="EditForms"
                                                                                        CurrentResetPageIndexAction="SetPageIndexToFirst" Width="100%" DataKeyNames="att_id,att_typ_id"
                                                                                        ClientDataKeyNames="att_id,att_typ_id">
                                                                                        <CommandItemSettings ShowAddNewRecordButton="true" AddNewRecordText="Add Attachment" />
                                                                                        <CommandItemTemplate>
                                                                                            <table id="tblAttachCmItmTmplte" runat="server" width="100%">
                                                                                                <tr>
                                                                                                    <td style="width: 1%">
                                                                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                                            CommandName="InitInsert" OnClientClick="return AddNewRecordButton_OnClientClick(this); " />
                                                                                                    </td>
                                                                                                    <td style="white-space: nowrap; width: 5%;">
                                                                                                        <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Attachment" ForeColor="White"
                                                                                                            CommandName="InitInsert" OnClientClick="return AddNewRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                                                    </td>
                                                                                                    <td align="right" width="80%">
                                                                                                        <asp:LinkButton ID="lnkAttClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                                            OnClientClick="return lnkAttachFilter_OnClientClick(this);" Visible="false">
                                                                                                        </asp:LinkButton>
                                                                                                    </td>
                                                                                                    <td align="right" style="white-space: nowrap; width: 80%;">
                                                                                                        <asp:LinkButton ID="lnkAttachFilter" runat="server" Text="Show Filter" OnClick="lnkAttachFilter_Click"
                                                                                                            CommandName="ShowFilter" Visible="false" OnClientClick="return lnkAttachFilter_OnClientClick(this);"> 
                                                                                                        </asp:LinkButton>
                                                                                                    </td>
                                                                                                    <td align="right" style="width: 80%; white-space: nowrap;">
                                                                                                        <asp:LinkButton ID="lnkHideFltr" runat="server" Text="Hide Filter" OnClick="lnkHideFltr_Click"
                                                                                                            CommandName="RemoveFilter" Visible="false" OnClientClick="return lnkAttachFilter_OnClientClick(this);"> 
                                                                                                        </asp:LinkButton>
                                                                                                    </td>
                                                                                                </tr>
                                                                                            </table>
                                                                                        </CommandItemTemplate>
                                                                                        <Columns>
                                                                                            <telerik:GridBoundColumn DataField="attachment_type" HeaderText="Type" ItemStyle-VerticalAlign="Top"
                                                                                                UniqueName="AttachmentType" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                                                                SortExpression="attachment_type" ItemStyle-Width="150px" HeaderStyle-Width="150px"
                                                                                                HeaderStyle-Wrap="false" ItemStyle-HorizontalAlign="Left" FilterControlWidth="50px"
                                                                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                                                                                <FilterTemplate>
                                                                                                    <telerik:RadComboBox ID="rcbFltrBAttType" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("AttachmentType").CurrentFilterValue %>'
                                                                                                        ErrorMessage="" OnSelectedIndexChanged="rcbFltrAttType_OnSelectedIndexChanged"
                                                                                                        OnClientKeyPressing="rcbFltrBAttType_OnClientKeyPressing" HighlightTemplatedItems="true"
                                                                                                        MarkFirstMatch="true" Filter="StartsWith" OnClientSelectedIndexChanging="rcbFltrBAttType_OnClientSelectedIndexChanging"
                                                                                                        DropDownWidth="150px" AppendDataBoundItems="true" AutoPostBack="true" DataTextField="att_typ_code"
                                                                                                        DataSourceID="sdsAttType" DataValueField="att_typ_code">
                                                                                                        <Items>
                                                                                                            <telerik:RadComboBoxItem Text="All" runat="server" Value="" BackColor="LightGreen" />
                                                                                                        </Items>
                                                                                                    </telerik:RadComboBox>
                                                                                                </FilterTemplate>
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="context_type" HeaderText="Context" ItemStyle-Wrap="false"
                                                                                                CurrentFilterFunction="StartsWith" SortExpression="context_type" HeaderStyle-Wrap="false"
                                                                                                HeaderStyle-VerticalAlign="Top" ItemStyle-Width="100px" HeaderStyle-Width="100px"
                                                                                                AutoPostBackOnFilter="true" FilterControlWidth="50px" ItemStyle-VerticalAlign="Top"
                                                                                                HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true">
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="Date_Created" HeaderText="Date" ItemStyle-Wrap="true"
                                                                                                HeaderStyle-Wrap="false" SortExpression="Date_Created" HeaderStyle-Width="100px"
                                                                                                FilterControlWidth="50px" AutoPostBackOnFilter="true" ItemStyle-Width="100px"
                                                                                                ItemStyle-VerticalAlign="Top" CurrentFilterFunction="StartsWith" HeaderStyle-Font-Bold="true"
                                                                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center">
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditAttachCommandColumn"
                                                                                                InsertText="Save" UpdateText="Update" Visible="false" HeaderStyle-Wrap="false"
                                                                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="50px">
                                                                                                <ItemStyle Wrap="false" VerticalAlign="Top" Width="50px" HorizontalAlign="Center" />
                                                                                            </telerik:GridEditCommandColumn>
                                                                                            <telerik:GridBoundColumn DataField="att_desc" HeaderText="Description" ItemStyle-Wrap="false"
                                                                                                FilterControlAltText="att_desc" HeaderStyle-Wrap="false" SortExpression="att_desc"
                                                                                                ItemStyle-Width="250px" HeaderStyle-Width="250px" AllowFiltering="true" FilterControlWidth="150px"
                                                                                                ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top" AutoPostBackOnFilter="true"
                                                                                                CurrentFilterFunction="StartsWith" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left"
                                                                                                HeaderStyle-Font-Bold="true">
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridTemplateColumn UniqueName="ViewAttach" HeaderStyle-HorizontalAlign="Center"
                                                                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-Wrap="false" HeaderStyle-Font-Bold="true"
                                                                                                AllowFiltering="false" HeaderStyle-Width="50px" ItemStyle-HorizontalAlign="center"
                                                                                                ItemStyle-VerticalAlign="Top" ItemStyle-Width="50px" ItemStyle-Wrap="false">
                                                                                                <ItemTemplate>
                                                                                                    <asp:ImageButton ID="ibViewAttachment" runat="server" ToolTip="View" ImageUrl="~/Picture/ViewIcon.png"
                                                                                                        Width="18px" Height="18px" />
                                                                                                </ItemTemplate>
                                                                                            </telerik:GridTemplateColumn>
                                                                                            <telerik:GridTemplateColumn DataField="portal_view_flag" HeaderText="Portal?" SortExpression="portal_view_flag"
                                                                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderStyle-Width="70px"
                                                                                                FilterControlWidth="30px" UniqueName="portal_view_flag">
                                                                                                <ItemTemplate>
                                                                                                    <asp:CheckBox ID="ChkPortaViewFlag" runat="server" Enabled="false" Checked='<%#IF(Eval("portal_view_flag")is DBNull.Value,"False",IIF(Eval("portal_view_flag")="Y","True","False")) %>' />
                                                                                                </ItemTemplate>
                                                                                                <EditItemTemplate>
                                                                                                </EditItemTemplate>
                                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                            </telerik:GridTemplateColumn>
                                                                                            <telerik:GridBoundColumn DataField="created_by" HeaderText="Created By" ItemStyle-Wrap="false"
                                                                                                SortExpression="created_by" ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top"
                                                                                                FilterControlWidth="55px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                                                                HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                                                                                ItemStyle-Width="100px" HeaderStyle-Width="100px">
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="portal_user" HeaderText="Portal User" ItemStyle-Wrap="false"
                                                                                                AutoPostBackOnFilter="true" SortExpression="portal_user" ItemStyle-VerticalAlign="Top"
                                                                                                FilterControlWidth="65px" HeaderStyle-VerticalAlign="Top" CurrentFilterFunction="StartsWith"
                                                                                                HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                                                                                ItemStyle-Width="100px" HeaderStyle-Width="100px">
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridButtonColumn Text="Delete" CommandName="Delete" ButtonType="ImageButton"
                                                                                                ConfirmTextFields="att_desc" Visible="false" HeaderStyle-Wrap="false" UniqueName="AttachmtDeleteColumn"
                                                                                                ConfirmTextFormatString="Are you sure you want to delete the Attachment - {0}?">
                                                                                                <HeaderStyle Width="50px"></HeaderStyle>
                                                                                                <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top"></ItemStyle>
                                                                                            </telerik:GridButtonColumn>
                                                                                        </Columns>
                                                                                        <EditFormSettings EditFormType="Template">
                                                                                            <FormTableItemStyle Wrap="False"></FormTableItemStyle>
                                                                                            <FormMainTableStyle GridLines="None" CellSpacing="0" Width="100%" />
                                                                                            <FormTableStyle CellSpacing="0" Width="100%" />
                                                                                            <FormTableAlternatingItemStyle Wrap="False"></FormTableAlternatingItemStyle>
                                                                                            <FormStyle Width="100%"></FormStyle>
                                                                                            <EditColumn UpdateText="Update record" UniqueName="SaveCancel" CancelText="Cancel edit"
                                                                                                ButtonType="ImageButton">
                                                                                            </EditColumn>
                                                                                            <FormTableButtonRowStyle HorizontalAlign="Center"></FormTableButtonRowStyle>
                                                                                            <FormTemplate>
                                                                                                <table id="tblAttachmtDetails" runat="server" style="padding-top: 2px; width: 680px;
                                                                                                    vertical-align: top; font-family: Segoe UI; font-size: 9pt">
                                                                                                    <tr>
                                                                                                        <td valign="top" style="padding-left: 0px;">
                                                                                                            <table width="680px" style="vertical-align: top; font-family: Segoe UI; font-size: 9pt">
                                                                                                                <tr>
                                                                                                                    <td valign="top" style="padding-top: 2px; padding-left: 3px;">
                                                                                                                        <asp:Label ID="lblAttType" runat="server" Text="Type"></asp:Label>
                                                                                                                    </td>
                                                                                                                    <td valign="top" style="padding-top: 2px;">
                                                                                                                        <telerik:RadComboBox ID="rcbAttType" runat="server" AppendDataBoundItems="true" Width="200px"
                                                                                                                            HighlightTemplatedItems="true" AutoPostBack="false" DataSourceID="sdsAttachmentType"
                                                                                                                            ChangeTextOnKeyBoardNavigation="true" TabIndex="551" Filter="StartsWith" MarkFirstMatch="true"
                                                                                                                            EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbAttType_OnClientSelectedIndexChanged"
                                                                                                                            DropDownWidth="550px" DataTextField="att_typ_code" DataValueField="att_typ_id"
                                                                                                                            OnClientKeyPressing="rcbAttType_OnClientKeyPressing" EmptyMessage="Select" SelectedValue='<%# Eval("att_typ_id")%>'>
                                                                                                                            <HeaderTemplate>
                                                                                                                                <table width="450px">
                                                                                                                                    <tr>
                                                                                                                                        <td align="left" style="width: 100px;">
                                                                                                                                            <asp:Label ID="lblAttTypeCodeHdr" runat="server" Text="Code"></asp:Label>
                                                                                                                                        </td>
                                                                                                                                        <td align="left" style="width: 350px;">
                                                                                                                                            <asp:Label ID="lblAttTypeDescHdr" runat="server" Text="Description">
                                                                                                                                            </asp:Label>
                                                                                                                                        </td>
                                                                                                                                    </tr>
                                                                                                                                </table>
                                                                                                                            </HeaderTemplate>
                                                                                                                            <ItemTemplate>
                                                                                                                                <table width="425px">
                                                                                                                                    <tr>
                                                                                                                                        <td align="left" style="width: 100px;">
                                                                                                                                            <asp:Label ID="lblAttTypeCodeItem" runat="server" Text='<%#Eval("att_typ_code")%>'
                                                                                                                                                SkinID="NoBold"></asp:Label>
                                                                                                                                        </td>
                                                                                                                                        <td align="left" style="width: 325px;">
                                                                                                                                            <asp:Label ID="lblAttTypeDescItem" runat="server" Text='<%#Eval("description")%>'
                                                                                                                                                SkinID="NoBold">
                                                                                                                                            </asp:Label>
                                                                                                                                        </td>
                                                                                                                                    </tr>
                                                                                                                                </table>
                                                                                                                            </ItemTemplate>
                                                                                                                        </telerik:RadComboBox>
                                                                                                                        <asp:Label ID="lblAttImpCode" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                                                                                        <telerik:RadTextBox ID="rtbAttTypeDesc" runat="server" Width="350px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                                                            TabIndex="552">
                                                                                                                        </telerik:RadTextBox>
                                                                                                                        <%--   <asp:Label ID="rtbAttTypeDesc" runat="server" Width="350px" SkinID="NoBold"></asp:Label>--%>
                                                                                                                        <br />
                                                                                                                        <asp:RequiredFieldValidator ID="rfvAttType" runat="server" ControlToValidate="rcbAttType"
                                                                                                                            ForeColor="Red" ValidationGroup="ValidateAttchmt" ErrorMessage="Please select Attachment Type"
                                                                                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td valign="top" style="padding-left: 2px">
                                                                                                                        <asp:Label ID="lblDesc" runat="server" Text="Desc"></asp:Label>
                                                                                                                    </td>
                                                                                                                    <td>
                                                                                                                        <telerik:RadTextBox ID="rtbAttDesc" runat="server" MaxLength="60" TabIndex="552"
                                                                                                                            Width="420px" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%#Eval("att_desc")%>'>
                                                                                                                        </telerik:RadTextBox>
                                                                                                                        <asp:Label ID="lblAttImpDes" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                                                                                        <br />
                                                                                                                        <asp:RequiredFieldValidator ID="rfvAttDesc" runat="server" EnableClientScript="true"
                                                                                                                            ControlToValidate="rtbAttDesc" ForeColor="Red" ValidationGroup="ValidateAttchmt"
                                                                                                                            ErrorMessage="Please enter Description" Display="Dynamic"></asp:RequiredFieldValidator>
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td valign="top" style="padding-left: 2px">
                                                                                                                        <asp:Label ID="lblPortal" runat="server" Text="Portal" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "False", "True")%>'></asp:Label>
                                                                                                                    </td>
                                                                                                                    <td>
                                                                                                                        <asp:CheckBox ID="chkEditPortalViewFlag" runat="server" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "False", "True")%>'
                                                                                                                            TabIndex="553" />
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td valign="top" style="padding-left: 3px">
                                                                                                                        <asp:Label ID="lblFileName" runat="server" Text="Filename" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'></asp:Label>
                                                                                                                    </td>
                                                                                                                    <td>
                                                                                                                        <telerik:RadAsyncUpload ID="ruAttachment" runat="server" OnClientFileUploadFailed="ruAttachment_OnClientFileUploadFailed"
                                                                                                                            TabIndex="553" MaxFileInputsCount="1" Style="background: none;" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'>
                                                                                                                        </telerik:RadAsyncUpload>
                                                                                                                        <asp:CustomValidator ID="cvAttachment" runat="server" ClientValidationFunction="validateRadUpload"
                                                                                                                            Display="Dynamic" ErrorMessage="Please upload the Attachment" ValidateEmptyText="true"
                                                                                                                            ForeColor="Red" ValidationGroup="ValidateAttchmt" Visible='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "True", "False")%>'>
                                                                                                                        </asp:CustomValidator>
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                                <tr>
                                                                                                                    <td align="center" style="padding-top: 5px; padding-left: 0px" colspan="2">
                                                                                                                        <asp:ImageButton ID="PerformInsert" runat="server" CommandName='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "PerformInsert", "Update")%>'
                                                                                                                            TabIndex="554" CausesValidation="true" ImageUrl="~/Picture/update.GIF" ValidationGroup="ValidateAttchmt"
                                                                                                                            OnClientClick="return PerformInsert_OnClientClick(this)" ToolTip='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "Save", "Update")%>' />
                                                                                                                        <asp:ImageButton ID="insCancel" ImageUrl="~/Picture/cancel.GIF" CommandName='Cancel'
                                                                                                                            TabIndex="555" ToolTip="Cancel" runat="server" OnClientClick="return insCancel_OnClientClick(this)" />
                                                                                                                    </td>
                                                                                                                </tr>
                                                                                                            </table>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </table>
                                                                                            </FormTemplate>
                                                                                        </EditFormSettings>
                                                                                    </MasterTableView>
                                                                                </telerik:RadGrid>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="center" style="padding-top: 4px;">
                                                        <telerik:RadButton ID="rbAttachHstry" runat="server" Text="History" OnClientClicked="rbAttachHstry_OnClientClicked"
                                                            AutoPostBack="false" Style="display: none">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbEDIImage" runat="server" Text="EDI Image" AutoPostBack="false"
                                                            OnClientClicking="rbEDIImage_OnClientClicking" Visible="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="center">
                                                        <asp:Label ID="lblErrMsg" runat="server" Text="" SkinID="clserror"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                            <asp:SqlDataSource ID="sdsAttachment" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT 
    att_id
    , att_typ_id
    , attachment_type
    , context_type
    , TO_CHAR(creation_date,'MM-DD-YYYY') Date_Created
    , att_desc
    , portal_view_flag
    , context_desc
    , created_by 
    , context_column
    , portal_user
FROM 
    vw_backstage_attachments vw
WHERE "></asp:SqlDataSource>
                                            <asp:SqlDataSource ID="sdsAttachmentType" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT 
           att_typ_id
           , att_typ_code
           , description
        from
              attachment_types
         ORDER BY
               att_typ_code"></asp:SqlDataSource>
                                            <asp:SqlDataSource ID="sdsAttType" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT 
          at.att_typ_id
       ,  at.att_typ_code
FROM
             attachment_types at
WHERE "></asp:SqlDataSource>
                                        </ContentTemplate>
                                    </asp:UpdatePanel>
                                    <asp:Button ID="btnViewAttach" runat="server" Style="display: none" />
                                    <asp:Button ID="btnEDIImage" runat="server" Style="display: none" />
                                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                                </ContentTemplate>
                            </telerik:RadWindow>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <uc:ucImageHistory ID="ucImageHistory" runat="server" />
            </td>
        </tr>
        <tr>
            <td>
                <asp:HiddenField ID="hfViewAttId" runat="server"></asp:HiddenField>
            </td>
        </tr>
    </table>
</div>
<telerik:RadAjaxLoadingPanel ID="ralpAttachment" runat="server">
</telerik:RadAjaxLoadingPanel>
