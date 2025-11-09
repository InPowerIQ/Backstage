<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucVWAttachmentsNew.ascx.vb"
    Inherits="Tools_ucVWAttachmentsNew" %>
<telerik:RadAjaxLoadingPanel ID="ralpucVWAttachmentsNew" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbVWAttachment" runat="server">
    <script type="text/javascript">

        var browserWinViewWidth;
        var browserWinViewHeight;

        function rwVWAttachment_OnClientShow(sender, args) {
            ResizeAttachmentWindow();
            rgVwAttachment_GridCreated($find("<%= rgVWAttachment.ClientID %>"), '');
            document.getElementById("<%=tblVWAttach.ClientID %>").style.Width = browserWinViewWidth - 500 + "px";
            document.getElementById("<%=tblVWAttach.ClientID %>").style.Height = browserWinViewHeight - 100 + "px";
        }

        function ibVwAttachment_OnClientClick(sender) {
            $find("<%= ralpucVWAttachmentsNew.ClientID%>").show("<%= tblVWCAttachments.ClientID %>");
            var rgVWAttachment = $find("<%= rgVWAttachment.ClientID %>");
            var ItemIndex = sender.parentElement.parentElement.rowIndex - 1;
            rgVWAttachment.get_masterTableView().clearSelectedItems();
            rgVWAttachment.get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
            var att_id = rgVWAttachment.get_masterTableView().get_dataItems()[ItemIndex].getDataKeyValue("att_id")

            wsARQueue.ExportAttachmentSave(att_id, ExportAttachmentNewSuccess, ExportAttachmentNewFailure);
            return false;
        }

        function ExportAttachmentNewSuccess(result) {
            document.getElementById("<%= hfVWAttFileName.ClientID %>").value = result;
            $find("<%= rbVwAttach.ClientID %>").click();
            $find("<%= ralpucVWAttachmentsNew.ClientID%>").hide("<%= tblVWCAttachments.ClientID %>");
        }

        function ExportAttachmentNewFailure(result) {
            $find("<%= ralpucVWAttachmentsNew.ClientID%>").hide("<%= tblVWCAttachments.ClientID %>");
            alert(result.get_message());
        }

        function ucVWAttachments() {
            var context = document.getElementById("<%=hfCurrentContextAttchmtId.ClientID %>").value;
            var ShowHierarchy = document.getElementById("<%=hfShowHierarchy.ClientID %>").value
            var grp_id = document.getElementById("<%=hfGrpId.ClientID %>").value;
            var pln_id = document.getElementById("<%=hfPlnId.ClientID %>").value;
            var pty_id = document.getElementById("<%=hfPtyId.ClientID %>").value;
            var OutCorID = document.getElementById("<%=hfOutCorId.ClientID %>").value;
            var LetID = document.getElementById("<%=hfLetId.ClientID %>").value;
            var clm_hdr_id = document.getElementById("<%=hfClmHdrId.ClientID %>").value;
            var RepLocId = document.getElementById("<%=hfReplocid.ClientID %>").value;
            var TryID = document.getElementById("<%=hfTryId.ClientID %>").value;
            var GrpASOId = document.getElementById("<%=hfGrpASOTxnId.ClientID %>").value;
            var ComRecHdrId = document.getElementById("<%=hfComRecHdrId.ClientID %>").value;
            var RefRecId = document.getElementById("<%=hfRefRecId.ClientID %>").value;
            var PortOthrLnkId = document.getElementById("<%=hfPortOthrLnkId.ClientID %>").value;
            var EmpPayInfoId = document.getElementById("<%=hfEmpPayInfoId.ClientID %>").value;
            var ClntPayInfoId = document.getElementById("<%=hfClntPayInfoId.ClientID %>").value;
            var CommgrpId = document.getElementById("<%=hfCommgrpId.ClientID %>").value;
            var GrpComDocId = document.getElementById("<%=hfGrpComDocId.ClientID %>").value;
            var ReleaseNotId = document.getElementById("<%=hfReleaseNotId.ClientID %>").value;
            var PMRecId = document.getElementById("<%=hfPMRecId.ClientID %>").value;
            var PmInvRecId = document.getElementById("<%=hfPmInvRecId.ClientID %>").value;
            var BacMenId = document.getElementById("<%= hfBacMenId.ClientID %>").value;
            var PmARQueueTxnId = document.getElementById("<%= hfPmARQueueTxnId.ClientID %>").value;
            var CurrentPageIndex = $find("<%= rgVWAttachment.ClientID %>").get_masterTableView().get_currentPageIndex();

            wsPMSystem.GetVWAttachments(CurrentPageIndex, context, ShowHierarchy, grp_id, pln_id, pty_id, OutCorID, LetID, clm_hdr_id, RepLocId, TryID, GrpASOId, ComRecHdrId, RefRecId, PortOthrLnkId, EmpPayInfoId, ClntPayInfoId, CommgrpId, GrpComDocId, ReleaseNotId, PMRecId, PmInvRecId, BacMenId, PmARQueueTxnId, "", GetVWAttachmentsSuccess, GetVWAttachmentsFailure)
        }

        function GetVWAttachmentsSuccess(AttachList) {
            var rwVWAttachment = $find("<%= rwVWAttachment.ClientID %>");
            var AttachGrid = $find("<%= rwVWAttachment.ClientID %>" + "_C_rgVWAttachment").get_masterTableView();
            AttachGrid.set_dataSource(new Array());
            AttachGrid.dataBind();

            if (AttachList.length > 0) {
                if (AttachList[0].ErrMsg == "SUCCESS") {
                    AttachGrid.set_virtualItemCount(AttachList[0].RowCount);
                    AttachGrid.set_dataSource(AttachList);
                    AttachGrid.dataBind();
                    if (document.getElementById("<%= hfWindowTitle.ClientID %>").value == "") {

                        rwVWAttachment.set_title(AttachList[0].context_column);
                    }
                    else {
                        rwVWAttachment.set_title(document.getElementById("<%=hfWindowTitle.ClientID %>").value);
                    }
                    rwVWAttachment.show();
                }
                else {
                    alert(AttachList[0].ErrMsg);
                }
            }
            else {
                AttachGrid.set_dataSource(new Array());
                AttachGrid.dataBind();
                AttachGrid.set_virtualItemCount(0);
                rwVWAttachment.set_title(document.getElementById("<%=hfWindowTitle.ClientID %>").value);
                rwVWAttachment.show();
            }
        }

        function GetVWAttachmentsFailure(AttachList) {
            alert(AttachList.get_message());
        }


        function rgVWAttachment_OnCommand(sender, args) {
            if (args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                ucVWAttachments()
                args.set_cancel(true);
            }
        }

        function rwVWAttachment_OnClientClose(sender, eventArgs) {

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
            document.getElementById("<%= hfBacMenId.ClientID %>").value = "";
            document.getElementById("<%= hfPmARQueueTxnId.ClientID %>").value = "";
            document.getElementById("<%= hfShowAttFilter.ClientID %>").value = "";

        }

        function rgVwAttachment_GridCreated(sender, args) {

            var scrollArea = sender.GridDataDiv;
            var gridMaxHt = 250;
            var rwVWAttachment = $find("<%=rwVWAttachment.ClientID%>");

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
            if (rwVWAttachment != null) {
                rwVWAttachment.set_height(document.getElementById("<%= tblVWCAttachments.ClientID %>").clientHeight + 55 + "px");

            }
        }


        function ResizeAttachmentWindow() {
            if (typeof (window.innerWidth) == 'number') {
                //Non-IE                  
                browserWinViewHeight = window.innerHeight;
                browserWinViewWidth = window.innerWidth;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant mode'                   
                browserWinViewHeight = document.documentElement.clientHeight;
                browserWinViewWidth = document.documentElement.clientWidth;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                browserWinViewHeight = document.body.clientHeight;
                browserWinViewWidth = document.body.clientWidth;
            }
        }

     
           
    </script>
</telerik:RadScriptBlock>
<table id="tblVWAttach" runat="server" cellpadding="0" cellspacing="0" width="100%">
    <tr>
        <td>
            <telerik:RadWindow ID="rwVWAttachment" EnableShadow="true" Behaviors="Close,Move"
                Title="Attachments" OnClientShow="rwVWAttachment_OnClientShow" Modal="true" VisibleStatusbar="false"
                OnClientClose="rwVWAttachment_OnClientClose" Width="900px" runat="server">
                <ContentTemplate>
                    <table id="tblVWCAttachments" runat="server" cellpadding="0" cellspacing="0" width="100%"
                        style="table-layout: fixed">
                        <tr>
                            <td>
                                <table id="tblVWAttachmtHdr" runat="server" cellpadding="0" cellspacing="0" width="100%">
                                    <tr id="trGrpAttchmt" runat="server" visible="false">
                                        <td style="padding-top: 5px; padding-left: 20px">
                                            <asp:Label ID="lblVwGrpAttac" runat="server" Text="Group:"></asp:Label>&nbsp;
                                            <asp:Label ID="lblVWGrpName" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr id="trVWPlnAttchmt" runat="server" style="display: none">
                                        <td style="padding-top: 5px; padding-left: 30px">
                                            <asp:Label ID="lblVWPlnAttach" runat="server" Text="Plan:"></asp:Label>
                                            &nbsp;<asp:Label ID="lblVWPlanName" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr id="trVWPtyAttchmt" runat="server" visible="false">
                                        <td style="padding-top: 5px; padding-left: 23px">
                                            <asp:Label ID="lblVWPtyAttach" runat="server" Text="Party:"></asp:Label>&nbsp;
                                            <asp:Label ID="lblVWPtyName" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                                <table id="tblVWAttachmtDtl" runat="server" cellpadding="0" cellspacing="0" width="100%"
                                    style="padding-top: 3px">
                                    <tr>
                                        <td align="center" style="padding-top: 5px; padding-left: 15px; padding-right: 15px">
                                            <telerik:RadGrid ID="rgVWAttachment" runat="server" Width="820px" AutoGenerateColumns="false"
                                                PagerStyle-Visible="true" PagerStyle-AlwaysVisible="true" AllowPaging="true"
                                                AllowFilteringByColumn="false" GridLines="None" AllowSorting="true" PageSize="10">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                    <ClientEvents OnGridCreated="rgVwAttachment_GridCreated" OnCommand="rgVWAttachment_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" Width="100%" DataKeyNames="att_id,att_typ_id"
                                                    ClientDataKeyNames="att_id,att_typ_id">
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="attachment_type" HeaderText="Type" ItemStyle-VerticalAlign="Top"
                                                            UniqueName="AttachmentType" AllowSorting="false" SortExpression="attachment_type"
                                                            ItemStyle-Width="150px" HeaderStyle-Width="150px" HeaderStyle-Wrap="false" ItemStyle-HorizontalAlign="Left"
                                                            HeaderStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="context_type" HeaderText="Context" ItemStyle-Wrap="false"
                                                            AllowSorting="false" SortExpression="context_type" HeaderStyle-Wrap="false" HeaderStyle-VerticalAlign="Top"
                                                            ItemStyle-Width="100px" HeaderStyle-Width="100px" ItemStyle-VerticalAlign="Top"
                                                            HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Date_Created" HeaderText="Date" ItemStyle-Wrap="true"
                                                            AllowSorting="false" HeaderStyle-Wrap="false" SortExpression="Date_Created" HeaderStyle-Width="100px"
                                                            ItemStyle-Width="100px" ItemStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="att_desc" HeaderText="Description" ItemStyle-Wrap="false"
                                                            AllowSorting="false" FilterControlAltText="att_desc" HeaderStyle-Wrap="false"
                                                            SortExpression="att_desc" ItemStyle-Width="250px" HeaderStyle-Width="250px" AllowFiltering="true"
                                                            ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn UniqueName="ViewAttach" HeaderStyle-HorizontalAlign="Center"
                                                            HeaderStyle-VerticalAlign="Top" HeaderStyle-Wrap="false" HeaderStyle-Font-Bold="true"
                                                            AllowFiltering="false" HeaderStyle-Width="50px" ItemStyle-HorizontalAlign="center"
                                                            ItemStyle-VerticalAlign="Top" ItemStyle-Width="50px" ItemStyle-Wrap="false">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="ibVwAttachment" runat="server" ToolTip="View" ImageUrl="~/Picture/ViewIcon.png"
                                                                    OnClientClick="return ibVwAttachment_OnClientClick(this);" Width="18px" Height="18px" />
                                                            </ItemTemplate>
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridCheckBoxColumn DataField="portal_view_flag" HeaderText="Portal?" AllowSorting="false"
                                                            SortExpression="portal_view_flag" ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top"
                                                            DataType="System.Boolean" CurrentFilterFunction="StartsWith" HeaderStyle-HorizontalAlign="Center"
                                                            ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-Width="70px"
                                                            HeaderStyle-Width="70px">
                                                        </telerik:GridCheckBoxColumn>
                                                        <telerik:GridBoundColumn DataField="created_by" HeaderText="Created By" ItemStyle-Wrap="false"
                                                            AllowSorting="false" SortExpression="created_by" ItemStyle-VerticalAlign="Top"
                                                            HeaderStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left"
                                                            HeaderStyle-Font-Bold="true" ItemStyle-Width="100px" HeaderStyle-Width="100px">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="portal_user" HeaderText="Portal User" ItemStyle-Wrap="false"
                                                            AllowSorting="false" SortExpression="portal_user" ItemStyle-VerticalAlign="Top"
                                                            HeaderStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left"
                                                            HeaderStyle-Font-Bold="true" ItemStyle-Width="100px" HeaderStyle-Width="100px">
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
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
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
            <asp:HiddenField ID="hfPmARQueueTxnId" runat="server" />
            <asp:HiddenField ID="hfWindowTitle" runat="server" />
            <asp:HiddenField ID="hfVWAttFileName" runat="server" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadButton ID="rbVwAttach" runat="server" UseSubmitBehavior="false" Style="display: none;">
            </telerik:RadButton>
        </td>
    </tr>
</table>
