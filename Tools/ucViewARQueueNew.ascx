<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucViewARQueueNew.ascx.vb"
    Inherits="Tools_ucViewARQueueNew" %>
<telerik:RadAjaxLoadingPanel ID="ralpucARQueue" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbVWARTxns" runat="server">
    <script type="text/javascript" language="javascript">

        var ARStudentName = "";
        var StuSchool = "";
        var MainARTxnId;
        var Pm_Ar_Queue_Txn_Id_Val;
        var stu_ins_info_id_Val;
        var MainStuIns_info_ID_val;
        var MainOwnerVal;
        var MainAppVal;
        var RelAppVal;

        function GetVWARInfoRecords(Stu_Id, stu_ins_info_id, Pm_Ar_Queue_Txn_Id, StudentName, CarrierName, School, MainARTxnID, Owner, MainARTxnOwner, MainApplication, Application, MainStuIns_info_ID, MainCarrName) {
            ARStudentName = StudentName;
            StuSchool = School;
            MainARTxnId = MainARTxnID;
            Pm_Ar_Queue_Txn_Id_Val = Pm_Ar_Queue_Txn_Id;
            stu_ins_info_id_Val = stu_ins_info_id;
            MainStuIns_info_ID_val = MainStuIns_info_ID;
            MainOwnerVal = MainARTxnOwner;
            MainAppVal = MainApplication;
            RelAppVal = Application;

            document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblOwnerDisp").innerHTML = Owner;
            document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblApplicationDisp").innerHTML = RelAppVal;
            document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblVWStuCarrierDisp").innerHTML = CarrierName;

            document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblWrkAppDisp").innerHTML = MainAppVal;
            document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblWrkOwnerDisp").innerHTML = MainOwnerVal;
            document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblWrkCarrierDisp").innerHTML = MainCarrName;

            document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblWorkingAR").innerHTML = "Working AR Ref# " + MainARTxnID;
            document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblRelAR").innerHTML = "Related AR Ref# " + Pm_Ar_Queue_Txn_Id;

            var rgVWClaimDetail = $find("<%= rwVWARQueueTxns.ClientID%>" + "_C_rgVWClaimDetail");

            if (('<%= Session("Username") %>') != MainOwnerVal)
                document.getElementById("<%= rbAssignMe.ClientID %>").style.display = "none";
            else if (MainAppVal != RelAppVal)
                document.getElementById("<%= rbAssignMe.ClientID %>").style.display = "none";
            else
                document.getElementById("<%= rbAssignMe.ClientID %>").style.display = "";


            PageMethods.GetStudentInfo(Stu_Id, MainStuIns_info_ID_val, MainARTxnId, GetWrkStudentInfoSuccess, GetWrkStudentInfoFailure)

            PageMethods.GetStudentInfo(Stu_Id, stu_ins_info_id, Pm_Ar_Queue_Txn_Id, GetStudentInfoSuccess, GetStudentInfoFailure)

            PageMethods.GetVwClmDetails(Pm_Ar_Queue_Txn_Id, GetVwClmDetailsSuccess, GetVwClmDetailsFailure)
            return false;
        }

        function GetWrkStudentInfoSuccess(GetStudentList) {

            if (GetStudentList[0].ErrMsg == "SUCCESS") {

                if (GetStudentList[0].SubscriberName != null) {
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblWrkSubDsip").innerHTML = GetStudentList[0].SubscriberName;
                }
                else {
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblWrkSubDsip").innerHTML = "";
                }
                if (GetStudentList[0].policyNum != null) {
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblWrkPolicyDisp").innerHTML = GetStudentList[0].policyNum;
                }
                else {
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblWrkPolicyDisp").innerHTML = "";
                }

                if (GetStudentList[0].GRPNUM != null) {
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblGrpNumDisp").innerHTML = GetStudentList[0].GRPNUM;
                }
                else {
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblGrpNumDisp").innerHTML = "";
                }

                document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblWrkFDateDisp").innerHTML = GetStudentList[0].Followup_date;
                document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblWrkARAgeDsip").innerHTML = GetStudentList[0].ar_age;
                document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblWrkCategoryDisp").innerHTML = GetStudentList[0].Category;

                if ((GetStudentList[0].ins_front_att_id != null) && (GetStudentList[0].ins_front_att_id != ""))
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lnkViewPreviewDoc").style.display = "";
                else
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lnkViewPreviewDoc").style.display = "none";

                if ((GetStudentList[0].ins_back_att_id != null) && (GetStudentList[0].ins_back_att_id != ""))
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lnkViewPosted").style.display = "";
                else
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lnkViewPosted").style.display = "none";


                if (GetStudentList[0].AR_Out_att_count != "0")
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_tdWrkAttCorres").style.backgroundColor = "#FFB6C1";
                else
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_tdWrkAttCorres").style.backgroundColor = "";

                document.getElementById("<%= hfWrkAttIdFront.ClientID %>").value = GetStudentList[0].ins_front_att_id;
                document.getElementById("<%= hfWrkAttIdBack.ClientID %>").value = GetStudentList[0].ins_back_att_id;
            }

        }

        function GetStudentInfoSuccess(GetStudentList) {

            if (GetStudentList[0].ErrMsg == "SUCCESS") {

                if (GetStudentList[0].SubscriberName != null) {
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblVWSubNameDisp").innerHTML = GetStudentList[0].SubscriberName;
                }
                else {
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblVWSubNameDisp").innerHTML = "";
                }
                if (GetStudentList[0].policyNum != null) {
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblVWPolicyDisp").innerHTML = GetStudentList[0].policyNum;
                }
                else {
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblVWPolicyDisp").innerHTML = "";
                }

                if (GetStudentList[0].GRPNUM != null) {
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblVwgrpNumDisp").innerHTML = GetStudentList[0].GRPNUM;
                }
                else {
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblVwgrpNumDisp").innerHTML = "";
                }

                document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblFollowupDateDisp").innerHTML = GetStudentList[0].Followup_date;
                document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblARAgeDisp").innerHTML = GetStudentList[0].ar_age;
                document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lblCategoryDisp").innerHTML = GetStudentList[0].Category;

                if ((GetStudentList[0].ins_front_att_id != null) && (GetStudentList[0].ins_front_att_id != ""))
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lnkViewAttachDoc").style.display = "";
                else
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lnkViewAttachDoc").style.display = "none";

                if ((GetStudentList[0].ins_back_att_id != null) && (GetStudentList[0].ins_back_att_id != ""))
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lnkViewAttachDoc_2").style.display = "";
                else
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_lnkViewAttachDoc_2").style.display = "none";

                if (GetStudentList[0].AR_Out_att_count != "0")
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_tdAttCorres").style.backgroundColor = "#FFB6C1";
                else
                    document.getElementById("<%= rwVWARQueueTxns.ClientID %>" + "_C_tdAttCorres").style.backgroundColor = "";

                document.getElementById("<%= hfAttIdFront.ClientID %>").value = GetStudentList[0].ins_front_att_id;
                document.getElementById("<%= hfAttIdBack.ClientID %>").value = GetStudentList[0].ins_back_att_id;
            }

            $find("<%= rwVWARQueueTxns.ClientID %>").set_title("Student Name: " + ARStudentName + " / DOB: " + GetStudentList[0].student_dob + " / School: " + StuSchool);

        }

        function GetVwClmDetailsSuccess(ClaimList) {
            var rgVWClaimDetail = $find("<%= rwVWARQueueTxns.ClientID%>" + "_C_rgVWClaimDetail");

            if (ClaimList.length > 0) {
                if (ClaimList[0].ErrMsg == "SUCCESS") {
                    rgVWClaimDetail.get_masterTableView().set_virtualItemCount(ClaimList[0].RowCount);
                    rgVWClaimDetail.get_masterTableView().set_dataSource(ClaimList);

                    if (('<%= Session("Username") %>') != MainOwnerVal)
                        rgVWClaimDetail.get_masterTableView().hideColumn(1);
                    else if (MainAppVal != RelAppVal)
                        rgVWClaimDetail.get_masterTableView().hideColumn(1);
                    else
                        rgVWClaimDetail.get_masterTableView().showColumn(1);

                    rgVWClaimDetail.get_masterTableView().dataBind();
                    rgVWClaimDetail.get_masterTableView().clearSelectedItems();

                }
                else {
                    alert(ClaimList[0].ErrMsg);
                }
            }
            else {
                rgVWClaimDetail.get_masterTableView().set_dataSource(new Array());
                rgVWClaimDetail.get_masterTableView().dataBind();
                rgVWClaimDetail.get_masterTableView().clearSelectedItems();
            }
            $find("<%= rwVWARQueueTxns.ClientID%>").show();

        }

        function GetVwClmDetailsFailure(ClaimList) {
            alert(ClaimList.get_message());
        }

        function GetWrkStudentInfoFailure(GetStudentList) {
            alert(GetStudentList.get_message());
        }

        function GetStudentInfoFailure(GetStudentList) {
            alert(GetStudentList.get_message());
        }

        function rwVWARQueueTxns_OnClientBeforeShow(sender, args) {

            VwResizeARWindow();

        }
        var VwClaimListHeight = ""
        function VwResizeARWindow() {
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
            var divResHt = document.getElementById("<%= divVwARResponse.ClientID %>");
            var decideHt = browserWinHeight - (divResHt.clientHeight + 150);
            if (decideHt < 100)
                decideHt = 100;

            if (decideHt != 0)
                VwClaimListHeight = decideHt * 0.80;
            rgVWClaimDetail_GridCreated($find("<%= rgVWClaimDetail.ClientID %>"), "");

            $find("<%= rwVWARQueueTxns.ClientID%>").set_width(browserWinWidth - 50);
            $find("<%= rwVWARQueueTxns.ClientID%>").set_height(browserWinHeight - 50);
        }





        function rgVWClaimDetail_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (scrollArea != null) {
                if (VwClaimListHeight > dataHeight) {
                    if (dataHeight == 0)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else {
                        scrollArea.style.height = dataHeight + 1 + "px";
                        $find("<%= rgVWClaimDetail.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgVWClaimDetail.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
                else {
                    scrollArea.style.height = VwClaimListHeight + "px";
                    $find("<%= rgVWClaimDetail.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgVWClaimDetail.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "99%";
                }
            }

            if ($find("<%= rgVWClaimDetail.ClientID %>").get_masterTableView().get_selectedItems().length > 0)
                scrollArea.scrollTop = $find("<%= rgVWClaimDetail.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;

        }
        function rgVWClaimDetail_OnCommand(sender, args) {

        }


        function rgVWClaimDetail_OnRowClick(sender, args) {

        }


        function rgVWClaimDetail_OnHierarchyCollapsed(sender, args) {
            VwResizeARWindow();
            rgVWClaimDetail_GridCreated($find("<%=rgVWClaimDetail.ClientID %>"), "");
        }
        function rgVWClaimDetail_OnHierarchyExpanded(sender, args) {

            var rgVWClaimLineDetails = $telerik.findControl(args.get_nestedViewItem(), "rgVWClaimLineDetails");

            var Index = args.get_itemIndexHierarchical();

            rgVWClaimLineDetails.get_masterTableView().clearSelectedItems();

            //if (rgVWClaimLineDetails.get_masterTableView().get_virtualItemCount() == 0) {
            rgVWClaimLineDetails.get_masterTableView().set_dataSource(new Array());

            rgVWClaimLineDetails.get_masterTableView().dataBind();
            var ClmHdrId = sender.get_masterTableView().get_dataItems()[Index].getDataKeyValue("claimNo");
            PageMethods.getClmLineDetails(ClmHdrId, GetLineDetailsVWSuccess, GetLineDetailsVWFailure);
            function GetLineDetailsVWSuccess(ClaimLineList) {

                if (ClaimLineList.length > 0) {
                    if (ClaimLineList[0].ErrMsg == "SUCCESS") {
                        rgVWClaimLineDetails.get_masterTableView().set_virtualItemCount(ClaimLineList[0].RowCount);
                        rgVWClaimLineDetails.get_masterTableView().set_dataSource(ClaimLineList);
                        rgVWClaimLineDetails.get_masterTableView().dataBind();

                    }
                    else {
                        alert(ClaimLineList[0].ErrMsg);
                    }
                }
                else {
                    rgVWClaimLineDetails.get_masterTableView().set_dataSource(new Array());
                    rgVWClaimLineDetails.get_masterTableView().dataBind();
                }

                VwResizeARWindow();
                rgVWClaimLineDetails_OnGridCreated(rgVWClaimLineDetails, "");
            }
            //            }
            //            else {
            //                rgVWClaimDetail_GridCreated($find("<%=rgVWClaimDetail.ClientID %>"), "");
            //            }

            function GetLineDetailsVWFailure(GetLineDetils) {
                rgVWClaimLineDetails.get_masterTableView().set_dataSource(new Array());
                rgVWClaimLineDetails.get_masterTableView().dataBind();
                alert(GetLineDetils);
                return false;
            }
        }



        function rgVWClaimLineDetails_OnCommand(sender, args) {
        }

        function rgVWClaimLineDetails_OnGridCreated(sender, args) {
            sender.MasterTableView.get_element().style.fontSize = "8pt";
            sender.MasterTableView.get_element().style.backgroundColor = "#FFE4E1";
            sender.MasterTableView.get_element().style.vAlign = "top";
        }

        function rgVWClaimLineDetails_OnRowDataBound(sender, args) {
            var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "VWAllocation").onclick = function () { ImgVWAllocation_onclick(sender, args.get_dataItem()['claimdetno'], args.get_dataItem()['amd_clm_hdr_id'], args.get_dataItem()['procCode'], args.get_item().get_itemIndexHierarchical()) };
        }

        function rbRleColse_OnClientClicking(sender, args) {

            var rgVWClaimDetail = $find("<%= rwVWARQueueTxns.ClientID%>" + "_C_rgVWClaimDetail");

            var dataItems = rgVWClaimDetail.get_masterTableView().get_dataItems();

            for (var item = 0; item < dataItems.length; item++) {
                dataItems[item].set_expanded(false);
                var imageButtonPath = rgVWClaimDetail.get_masterTableView().getCellByColumnUniqueName(dataItems[item], "ExpandColumn").innerHTML;
                imageButtonPath = imageButtonPath.replace("title=\"Collapse\" class=\"rgCollapse\"", "title=\"Expand\" class=\"rgExpand\"");
                rgVWClaimDetail.get_masterTableView().getCellByColumnUniqueName(dataItems[item], "ExpandColumn").innerHTML = imageButtonPath;
            }

            $find("<%= rwVWARQueueTxns.ClientID %>").close();
            args.set_cancel(true);
            return false;
        }

        function rbAssignMe_OnClientClicking(sender, args) {

            var SelectCount = $find("<%= rgVWClaimDetail.ClientID %>").get_masterTableView().get_selectedItems().length;
            if (SelectCount == 0) {
                alert("Please select atleast one Claim");
                args.set_cancel(true);
                return false;
            }

            if (MainStuIns_info_ID_val != stu_ins_info_id_Val) {
                if (!confirm("Selected claim(s) Insurance Carrier is different from working AR's Insurance Carrier. Are you sure you want to transfer selected claim(s) to working AR?")) {
                    args.set_cancel(true);
                    return false;
                }
            }

            var ClaimIds;

            if (!confirm("Are you sure you want to transfer selected claim(s) to working AR?")) {
                args.set_cancel(true);
                return false;
            }
            else {
                for (var Item = 0; Item < SelectCount; Item++) {
                    SelectID = $find("<%= rgVWClaimDetail.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("claimNo");
                    if (Item == 0) {
                        ClaimIds = SelectID;
                    }
                    else {
                        ClaimIds = ClaimIds + "," + SelectID;
                    }
                }

                PageMethods.saveAssignToMe(MainARTxnId, ClaimIds, GetLineDetailsVWSuccess, GetLineDetailsVWFailure);

                function GetLineDetailsVWSuccess(returnmsg) {

                    if (returnmsg != "SUCCESS") {
                        alert(returnmsg);
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        $find("<%= rwVWARQueueTxns.ClientID%>").close();
                        CloseWindowExistAR();
                    }
                }

            }
        }

        function GetLineDetailsVWFailure() {
            alert(returnmsg);
            args.set_cancel(true);
            return false;
        }

        function rgVWClaimDetail_OnRowDataBound(sender, args) {
            args.get_item().findElement("imgVwARHistory").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
            args.get_item().findElement("imgVWbtnAttach").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
            args.get_item().findElement("imgVwEDIHistory").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
            args.get_item().findElement("imgVwReceiptHist").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());

            var Row;

            Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];

            sender.get_masterTableView().getCellByColumnUniqueName(Row, "ExpandColumn").getElementsByTagName("input")[0].style.backgroundColor = "Transparent";
            sender.get_masterTableView().getCellByColumnUniqueName(Row, "ExpandColumn").getElementsByTagName("input")[0].style.borderWidth = "0px";

        }

        function lnkViewAttachDoc_OnClientClick(sender) {
            $find("<%= ralpucARQueue.ClientID%>").show("<%= tblARQueue.ClientID %>");
            wsBackStage.ExportAttachment(document.getElementById("<%= hfAttIdFront.ClientID %>").value, ViewExportAttachmentSuccess, ViewExportAttachmentFailure);
            return false;
        }

        function lnkViewAttachDoc_2_OnClientClick(sender) {
            $find("<%= ralpucARQueue.ClientID%>").show("<%= tblARQueue.ClientID %>");
            wsBackStage.ExportAttachment(document.getElementById("<%= hfAttIdBack.ClientID %>").value, ViewExportAttachmentSuccess, ViewExportAttachmentFailure);
            return false;
        }

        function lnkViewPosted_OnClientClick(sender) {
            $find("<%= ralpucARQueue.ClientID%>").show("<%= tblARQueue.ClientID %>");
            wsBackStage.ExportAttachment(document.getElementById("<%= hfWrkAttIdBack.ClientID %>").value, ViewExportAttachmentSuccess, ViewExportAttachmentFailure);
            return false;
        }


        function lnkViewPreviewDoc_OnClientClick(sender) {
            $find("<%= ralpucARQueue.ClientID%>").show("<%= tblARQueue.ClientID %>");
            wsBackStage.ExportAttachment(document.getElementById("<%= hfWrkAttIdFront.ClientID %>").value, ViewExportAttachmentSuccess, ViewExportAttachmentFailure);
            return false;
        }

        function ViewExportAttachmentSuccess(result) {
            document.getElementById("<%= hfViewReportName.ClientID %>").value = result;
            $find("<%= rbViewFile.ClientID %>").click();
            $find("<%= ralpucARQueue.ClientID%>").hide("<%= tblARQueue.ClientID %>");
        }

        function ViewExportAttachmentFailure(result) {
            $find("<%= ralpucARQueue.ClientID%>").hide("<%= tblARQueue.ClientID %>");
            alert(result.get_message());
        }
               
    </script>
</telerik:RadScriptBlock>
<asp:HiddenField ID="hfWrkAttIdFront" runat="server" />
<asp:HiddenField ID="hfWrkAttIdBack" runat="server" />
<asp:HiddenField ID="hfAttIdFront" runat="server" />
<asp:HiddenField ID="hfAttIdBack" runat="server" />
<telerik:RadWindow ID="rwVWARQueueTxns" runat="server" OnClientBeforeShow="rwVWARQueueTxns_OnClientBeforeShow"
    EnableShadow="true" Behaviors="Move, Resize" Modal="true" Opacity="100" VisibleStatusbar="false"
    OnClientShow="rwVWARQueueTxns_OnClientBeforeShow" KeepInScreenBounds="true">
    <ContentTemplate>
        <table class="clsBorderTd" id="tblARQueue" runat="server">
            <tr>
                <td>
                    <div id="divVwARResponse" runat="server">
                        <fieldset>
                            <legend>
                                <asp:Label ID="lblWorkingAR" runat="server" SkinID="clsPreauthlblFont" ForeColor="BlueViolet"
                                    Text="Working AR"></asp:Label>
                            </legend>
                            <table cellpadding="0" cellspacing="0" style="background-color: Yellow;">
                                <tr>
                                    <td valign="top">
                                        <table>
                                            <tr>
                                                <td id="tdWrkAttCorres" runat="server">
                                                    <asp:ImageButton ID="imgWrkAtt" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                        OnClientClick="return imgWrkCorrsAttach_OnClientClick(this);" ToolTip="Corresspondance"
                                                        Width="18px" Height="18px" />
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                    <td valign="top" style="border-right: 1px solid">
                                        <table>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblWrkCarrier" runat="server" Text="Carrier:" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td valign="top" colspan="3" style="width: 260px;">
                                                    <asp:Label ID="lblWrkCarrierDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblWrkSub" runat="server" Text="Subscriber:" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 180px">
                                                    <asp:Label ID="lblWrkSubDsip" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 40px; white-space: nowrap">
                                                    <asp:Label ID="lblWrkPolicy" runat="server" Text="Policy #" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 80px">
                                                    <asp:Label ID="lblWrkPolicyDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                    <td valign="top" style="border-right: 1px solid">
                                        <table>
                                            <tr>
                                                <td style="white-space: nowrap">
                                                    <asp:Label ID="lblWrkApp" runat="server" Text="Application:" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 60px">
                                                    <asp:Label ID="lblWrkAppDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblWrkCategory" runat="server" Text="Category:" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td colspan="3" valign="top" style="width: 200px">
                                                    <asp:Label ID="lblWrkCategoryDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="white-space: nowrap">
                                                    <asp:Label ID="lblWrkARAge" runat="server" Text="AR Age:" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 50px">
                                                    <asp:Label ID="lblWrkARAgeDsip" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                                <td style="white-space: nowrap">
                                                    <asp:Label ID="lblWrkFDate" runat="server" Text="Followup Date:" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 80px">
                                                    <asp:Label ID="lblWrkFDateDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                                <td style="white-space: nowrap; width: 30px;">
                                                    <asp:Label ID="lblWrkOwner" runat="server" Text="Owner:" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td valign="top" style="white-space: nowrap; width: 100px;">
                                                    <asp:Label ID="lblWrkOwnerDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                    <td valign="top">
                                        <table>
                                            <tr>
                                                <td colspan="4" valign="top">
                                                    <table>
                                                        <tr>
                                                            <td valign="top" style="width: 45px">
                                                                <asp:Label ID="lblGrpNum" runat="server" Text="Group #" SkinID="clsPreauthlblFont"></asp:Label>
                                                            </td>
                                                            <td valign="top" style="width: 70px">
                                                                <asp:Label ID="lblGrpNumDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                            </td>
                                                            <td style="white-space: nowrap; width: 70px" align="left">
                                                                <asp:LinkButton ID="lnkViewPreviewDoc" runat="server" Text="Insurance ID Front" SkinID="NoBold"
                                                                    ForeColor="Blue" OnClientClick="return lnkViewPreviewDoc_OnClientClick(this);"
                                                                    Style="display: none"></asp:LinkButton>
                                                            </td>
                                                            <td style="padding-left: 10px; white-space: nowrap; width: 70px" align="left">
                                                                <asp:LinkButton ID="lnkViewPosted" runat="server" Text="Insurance ID Back" SkinID="NoBold"
                                                                    ForeColor="Blue" OnClientClick="return lnkViewPosted_OnClientClick(this);" Style="display: none"></asp:LinkButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </fieldset>
                        <fieldset>
                            <legend>
                                <asp:Label ID="lblRelAR" runat="server" SkinID="clsPreauthlblFont" ForeColor="BlueViolet"
                                    Text="Related AR"></asp:Label>
                            </legend>
                            <table cellpadding="0" cellspacing="0">
                                <tr>
                                    <td valign="top">
                                        <table>
                                            <tr>
                                                <td id="tdAttCorres" runat="server">
                                                    <asp:ImageButton ID="imgCorrsAttach" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                        OnClientClick="return imgCorrsAttach_OnClientClick(this);" ToolTip="Corresspondance"
                                                        Width="18px" Height="18px" />
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                    <td valign="top" style="border-right: 1px solid">
                                        <table>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblHdrCarrier" runat="server" Text="Carrier:" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td valign="top" colspan="3" style="width: 260px;">
                                                    <asp:Label ID="lblVWStuCarrierDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblHdrSubName" runat="server" Text="Subscriber:" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 180px">
                                                    <asp:Label ID="lblVWSubNameDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 40px; white-space: nowrap">
                                                    <asp:Label ID="lblHdrPolicy" runat="server" Text="Policy #" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 80px">
                                                    <asp:Label ID="lblVWPolicyDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                    <td valign="top" style="border-right: 1px solid">
                                        <table>
                                            <tr>
                                                <td style="white-space: nowrap">
                                                    <asp:Label ID="lblApplication" runat="server" Text="Application:" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 60px">
                                                    <asp:Label ID="lblApplicationDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblCategory" runat="server" Text="Category:" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td colspan="3" valign="top" style="width: 200px">
                                                    <asp:Label ID="lblCategoryDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="white-space: nowrap">
                                                    <asp:Label ID="lblARAge" runat="server" Text="AR Age:" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 50px">
                                                    <asp:Label ID="lblARAgeDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                                <td style="white-space: nowrap">
                                                    <asp:Label ID="lblFollowupDate" runat="server" Text="Followup Date:" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 80px">
                                                    <asp:Label ID="lblFollowupDateDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                                <td style="white-space: nowrap; width: 30px;">
                                                    <asp:Label ID="lblOwner" runat="server" Text="Owner:" SkinID="clsPreauthlblFont"></asp:Label>
                                                </td>
                                                <td valign="top" style="white-space: nowrap; width: 100px;">
                                                    <asp:Label ID="lblOwnerDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                    <td valign="top">
                                        <table>
                                            <tr>
                                                <td colspan="4" valign="top">
                                                    <table>
                                                        <tr>
                                                            <td valign="top" style="width: 45px">
                                                                <asp:Label ID="lblHdrGrpNum" runat="server" Text="Group #" SkinID="clsPreauthlblFont"></asp:Label>
                                                            </td>
                                                            <td valign="top" style="width: 70px">
                                                                <asp:Label ID="lblVwgrpNumDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                            </td>
                                                            <td style="white-space: nowrap; width: 70px" align="left">
                                                                <asp:LinkButton ID="lnkViewAttachDoc" runat="server" Text="Insurance ID Front" SkinID="NoBold"
                                                                    ForeColor="Blue" OnClientClick="return lnkViewAttachDoc_OnClientClick(this);"
                                                                    Style="display: none"></asp:LinkButton>
                                                                <telerik:RadButton ID="rbViewFile" runat="server" Style="display: none;">
                                                                </telerik:RadButton>
                                                                <asp:HiddenField ID="hfViewReportName" runat="server" />
                                                            </td>
                                                            <td style="padding-left: 10px; white-space: nowrap; width: 70px" align="left">
                                                                <asp:LinkButton ID="lnkViewAttachDoc_2" runat="server" Text="Insurance ID Back" SkinID="NoBold"
                                                                    ForeColor="Blue" OnClientClick="return lnkViewAttachDoc_2_OnClientClick(this);"
                                                                    Style="display: none"></asp:LinkButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </fieldset>
                    </div>
                </td>
            </tr>
            <tr>
                <td>
                    <table class="clsBorderTd">
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblClaimHistoryHead" runat="server" SkinID="clsPreauthlblFont" ForeColor="BlueViolet"
                                                Text="Related AR Claim List"></asp:Label>
                                            &nbsp; &nbsp;&nbsp; &nbsp;&nbsp; &nbsp;&nbsp; &nbsp;&nbsp; &nbsp;&nbsp; &nbsp;
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="padding-top: 0px">
                                            <table style="table-layout: fixed">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgVWClaimDetail" AllowSorting="false" runat="server" AutoGenerateColumns="false"
                                                            AllowMultiRowSelection="true" Width="1150px" TabIndex="43">
                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                <Selecting AllowRowSelect="true" />
                                                                <ClientEvents OnCommand="rgVWClaimDetail_OnCommand" OnRowClick="rgVWClaimDetail_OnRowClick"
                                                                    OnRowDataBound="rgVWClaimDetail_OnRowDataBound" OnGridCreated="rgVWClaimDetail_GridCreated"
                                                                    OnHierarchyExpanded="rgVWClaimDetail_OnHierarchyExpanded" OnHierarchyCollapsed="rgVWClaimDetail_OnHierarchyCollapsed" />
                                                            </ClientSettings>
                                                            <MasterTableView HeaderStyle-HorizontalAlign="Center" HierarchyLoadMode="Client"
                                                                AllowMultiColumnSorting="true" ItemStyle-VerticalAlign="Top" DataKeyNames="claimNo"
                                                                ClientDataKeyNames="claimNo,pm_ar_queue_txn_id,dos, MinDOS, MaxDOS, EdiClmCnt,ClaimSource,amd_trmt_hdr_id,ext_clm_hdr_id,appt_id,coun_visit_id,pm_visit_id,Last_billed_date">
                                                                <NoRecordsTemplate>
                                                                    <div style="text-align: center">
                                                                        There are no records to display
                                                                    </div>
                                                                </NoRecordsTemplate>
                                                                <Columns>
                                                                    <%--  <telerik:GridExpandColumn UniqueName="ExpandColumn" HeaderStyle-Width="2%" ItemStyle-Width="2%"
                                                                        ItemStyle-VerticalAlign="Top">
                                                                    </telerik:GridExpandColumn>--%>
                                                                    <telerik:GridClientSelectColumn UniqueName="SelectColumn">
                                                                        <ItemStyle Width="35px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                        <HeaderStyle Width="35px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                    </telerik:GridClientSelectColumn>
                                                                    <telerik:GridTemplateColumn HeaderText="">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgVWbtnAttach" runat="server" ImageUrl="~/Picture/ViewIcon.png"
                                                                                OnClientClick="return imgVWbtnAttach_OnClientClick(this);" ToolTip="Preview" />
                                                                        </ItemTemplate>
                                                                        <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                                        <HeaderStyle Width="30px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn HeaderText="">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgVwARHistory" runat="server" ImageUrl="~/Picture/History.jpg"
                                                                                OnClientClick="return imgVwARHistory_OnClientClick(this);" Width="20px" Height="20px"
                                                                                ToolTip="AR History" />
                                                                        </ItemTemplate>
                                                                        <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                                        <HeaderStyle Width="30px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn HeaderText="">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgVwEDIHistory" Width="20px" Height="20px" runat="server" OnClientClick="return imgVwEDIHistory_OnClientClick(this);"
                                                                                ImageUrl="~/Picture/History_Icon.png" ToolTip="EDI History" />
                                                                        </ItemTemplate>
                                                                        <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                                        <HeaderStyle Width="30px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn HeaderText="">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgVwReceiptHist" Width="20px" Height="20px" runat="server"
                                                                                OnClientClick="return imgVwReceiptHist_OnClientClick(this);" ImageUrl="~/Picture/receipt.png"
                                                                                ToolTip="Receipt History" />
                                                                        </ItemTemplate>
                                                                        <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                                        <HeaderStyle Width="30px" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Claim #" UniqueName="claimNo" DataField="claimNo"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="65px"
                                                                        HeaderStyle-Font-Size="8pt" HeaderStyle-VerticalAlign="Middle" SortExpression="claimNo">
                                                                        <ItemStyle HorizontalAlign="left" Font-Size="8pt" Width="65px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Payer Control #" UniqueName="PayerCtrlNumber"
                                                                        DataField="PayerCtrlNumber" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                                        HeaderStyle-Width="130px" HeaderStyle-Font-Size="8pt" HeaderStyle-VerticalAlign="Middle"
                                                                        SortExpression="PayerCtrlNumber">
                                                                        <ItemStyle HorizontalAlign="left" Font-Size="8pt" Width="130px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="DOS" UniqueName="dos" DataField="dos" HeaderStyle-HorizontalAlign="Center"
                                                                        HeaderStyle-Font-Bold="true" HeaderStyle-Width="65px" HeaderStyle-Font-Size="8pt"
                                                                        HeaderStyle-VerticalAlign="Middle" SortExpression="dos">
                                                                        <ItemStyle HorizontalAlign="Center" Font-Size="8pt" Width="65px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Billed Amount" UniqueName="amtCharge" DataField="amtCharge"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px"
                                                                        HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" SortExpression="amtCharge">
                                                                        <ItemStyle HorizontalAlign="right" Width="90px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Open Amount" UniqueName="clm_open_amt" DataField="clm_open_amt"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px"
                                                                        HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" SortExpression="clm_open_amt">
                                                                        <ItemStyle HorizontalAlign="right" Width="90px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="AR Amount" UniqueName="AR_amt" DataField="AR_amt"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                                        HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" SortExpression="AR_amt">
                                                                        <ItemStyle HorizontalAlign="right" Width="80px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Last Billed" UniqueName="Last_billed_date" DataField="Last_billed_date"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="75px"
                                                                        HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" ItemStyle-Width="75px"
                                                                        SortExpression="Last_billed_date" ItemStyle-Wrap="false">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Provider Name" UniqueName="provName" DataField="provName"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="170px"
                                                                        HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" ItemStyle-Width="170px"
                                                                        SortExpression="provName" ItemStyle-Wrap="false">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="NPI" UniqueName="hc_npi" DataField="hc_npi"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                                        HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" SortExpression="hc_npi">
                                                                        <ItemStyle HorizontalAlign="left" Width="85px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="TIN" UniqueName="hc_tin" DataField="hc_tin"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                                        HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt" SortExpression="hc_tin">
                                                                        <ItemStyle HorizontalAlign="left" Width="85px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridTemplateColumn Display="false">
                                                                        <ItemTemplate>
                                                                            <asp:HiddenField ID="hfMinDos" runat="server" />
                                                                            <asp:HiddenField ID="hfMaxDos" runat="server" />
                                                                        </ItemTemplate>
                                                                    </telerik:GridTemplateColumn>
                                                                </Columns>
                                                                <NestedViewSettings>
                                                                    <ParentTableRelation>
                                                                        <telerik:GridRelationFields DetailKeyField="claimNo" MasterKeyField="claimNo" />
                                                                    </ParentTableRelation>
                                                                </NestedViewSettings>
                                                                <NestedViewTemplate>
                                                                    <table id="tblLineDetail" runat="server" cellpadding="0" cellspacing="0">
                                                                        <tr>
                                                                            <td style="padding-left: 30px; padding-top: 0px; padding-bottom: 0px">
                                                                                <telerik:RadGrid ID="rgVWClaimLineDetails" runat="server" AllowFilteringByColumn="false"
                                                                                    AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center" SkinID="Custom"
                                                                                    Width="1050px">
                                                                                    <ItemStyle BackColor="#FFE4E1" />
                                                                                    <AlternatingItemStyle BackColor="#FFE4E1" />
                                                                                    <ClientSettings EnablePostBackOnRowClick="false">
                                                                                        <ClientEvents OnCommand="rgVWClaimLineDetails_OnCommand" OnGridCreated="rgVWClaimLineDetails_OnGridCreated"
                                                                                            OnRowDataBound="rgVWClaimLineDetails_OnRowDataBound" />
                                                                                        <DataBinding ShowEmptyRowsOnLoad="false">
                                                                                        </DataBinding>
                                                                                        <Selecting AllowRowSelect="true" />
                                                                                    </ClientSettings>
                                                                                    <MasterTableView AutoGenerateColumns="False" ItemStyle-VerticalAlign="Top" ClientDataKeyNames="claimdetno,procCode, amd_clm_hdr_id"
                                                                                        DataKeyNames="claimdetno,procCode, amd_clm_hdr_id">
                                                                                        <CommandItemSettings />
                                                                                        <Columns>
                                                                                            <telerik:GridBoundColumn HeaderText="claimdetno" DataField="claimdetno" SortExpression="claimdetno"
                                                                                                UniqueName="claimdetno" Display="false">
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn HeaderText="CPT" DataField="procCode" SortExpression="procCode"
                                                                                                UniqueName="procCode" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                                                ItemStyle-Wrap="false" HeaderStyle-Width="55px" ItemStyle-Width="55px" ItemStyle-HorizontalAlign="Left"
                                                                                                HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn HeaderText="Dx Codes" DataField="DX_Code" SortExpression="DX_Code"
                                                                                                UniqueName="DX_Code" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                                                ItemStyle-Wrap="true" ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false"
                                                                                                HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn HeaderText="Modifier" DataField="Modifier" SortExpression="Modifier"
                                                                                                UniqueName="Modifier" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                                                ItemStyle-Wrap="true" ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false"
                                                                                                HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn HeaderText="Billed Amount" DataField="amtCharge" SortExpression="amtCharge"
                                                                                                DataFormatString="{0:n}" UniqueName="amtCharge" HeaderStyle-Font-Bold="true"
                                                                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                                                                ItemStyle-Width="80px" ItemStyle-HorizontalAlign="Right" HeaderStyle-Wrap="false"
                                                                                                HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn HeaderText="Open Amount" DataField="clmDetOpenAmt" SortExpression="clmDetOpenAmt"
                                                                                                DataFormatString="{0:n}" UniqueName="clmDetOpenAmt" HeaderStyle-Font-Bold="true"
                                                                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                                                                ItemStyle-Width="80px" ItemStyle-HorizontalAlign="Right" HeaderStyle-Wrap="false"
                                                                                                HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn HeaderText="AR Amount" UniqueName="AR_amt" DataField="AR_amt"
                                                                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px"
                                                                                                HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                                <ItemStyle HorizontalAlign="right" Width="90px" Wrap="false" VerticalAlign="Top" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn HeaderText="Description" DataField="cpt_desc" SortExpression="cpt_desc"
                                                                                                UniqueName="cpt_desc" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                                                ItemStyle-Wrap="true" ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false"
                                                                                                HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridTemplateColumn HeaderText="" UniqueName="VWAllocation">
                                                                                                <ClientItemTemplate>
                                                                       <img id="ImgVWAllocation" src="../Picture/Allocation.png" width="17px" style="cursor: pointer"
                                                                        height="17px" title="View Allocation"  />
                                                                                                </ClientItemTemplate>
                                                                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="30px"
                                                                                                    Font-Size="8pt" />
                                                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="30px"
                                                                                                    Font-Size="8pt" Wrap="false" />
                                                                                            </telerik:GridTemplateColumn>
                                                                                        </Columns>
                                                                                    </MasterTableView>
                                                                                </telerik:RadGrid>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </NestedViewTemplate>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr id="trAssignMe" runat="server">
                                        <td align="center">
                                            <telerik:RadButton ID="rbAssignMe" runat="server" Text="Transfer to working AR" AutoPostBack="false"
                                                OnClientClicking="rbAssignMe_OnClientClicking" Width="150px">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbRleColse" runat="server" Text="Close" AutoPostBack="false"
                                                OnClientClicking="rbRleColse_OnClientClicking" Width="150px">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
