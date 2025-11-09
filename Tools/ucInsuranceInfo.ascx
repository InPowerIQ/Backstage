<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucInsuranceInfo.ascx.vb"
    Inherits="Tools_ucInsuranceInfo" %>
<%@ Register Src="~/Tools/ucSearchInsuranceCarrier.ascx" TagName="InsuranceCarrier"
    TagPrefix="UC" %>
<asp:HiddenField ID="hfSelectedGrpID" runat="server" />
<asp:HiddenField ID="hfInsCarID" runat="server" />
<asp:HiddenField ID="hfPMInsCarID" runat="server" />
<asp:HiddenField ID="hfAmdExtLookupID" runat="server" />
<asp:HiddenField ID="hfAddInsurance" runat="server" />
<asp:HiddenField ID="hfStudentid" runat="server" Value="" />
<asp:HiddenField ID="hfShowExternal" runat="server" Value="No" />
<asp:HiddenField ID="hfStuInsInfoID" runat="server" Value="" />
<asp:HiddenField ID="hfUploadCount" runat="server" Value="N" />
<asp:HiddenField ID="hfFrontImage" runat="server" Value="N" />
<asp:HiddenField ID="hfBackImage" runat="server" Value="N" />
<asp:HiddenField ID="hfStudentName" runat="server" />
<asp:HiddenField ID="hfFrontAttachID" runat="server" />
<asp:HiddenField ID="hfBackAttachID" runat="server" />
<asp:HiddenField ID="hfFrontFile" runat="server" />
<asp:HiddenField ID="hfFrontDesc" runat="server" />
<asp:HiddenField ID="hfBackFile" runat="server" />
<asp:HiddenField ID="hfBackDesc" runat="server" />
<asp:HiddenField ID="hfFrontDelete" runat="server" Value="N" />
<asp:HiddenField ID="hfBackDelete" runat="server" Value="N" />
<asp:HiddenField ID="hfClaimSource" runat="server" />
<telerik:RadAjaxLoadingPanel ID="ralpInsUpdatePayerID" runat="server">
</telerik:RadAjaxLoadingPanel>
<style id="styleStu" type="text/css" runat="server">
    .ruFakeInput {
        display: none;
    }

    .ruBrowse {
        width: 90px !important;
        text-decoration: underline !important;
        background: none !important;
        color: #0000ff !important;
    }

    .styleTD {
        border-right: #cbdff2 1px solid;
        border-top: #cbdff2 1px solid;
        width: 29%;
    }

    .chkbox label {
        position: relative;
        top: -2.4px;
    }
</style>
<div id="divInsInfo" runat="server">
    <telerik:RadScriptBlock ID="rsbSupBillFiles" runat="server">
        <script type="text/javascript" language="javascript">
            function rgInsuranceInfo_OnGridCreated(sender, args) {
                var browserWinHeight;
                var InsUploadValid = true;
                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var decideHt = (browserWinHeight * 0.40) - 130;

                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + "px";
                    sender.GridHeaderDiv.style.marginRight = "0px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }



                if (sender.get_masterTableView().get_selectedItems().length > 0) {

                    scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
                //                scrollArea.scrollTop = rgInsurancescrollPos;
            }




            //When Search Insurance Info

            function imgSearchInsurance_OnClientClick(sender) {
                document.getElementById("<%= ucInsuranceCarrier.ClientID %>" + "_hfStuGrpID").value = document.getElementById("<%= hfSelectedGrpID.ClientID %>").value;
                ucSelectCarrier();
                return false;
            }

            function ucSelectedCarrInfoDetails(carrierName, carrierAddress1, carrierAddress2, carrierCity, careerState, carrierZip, ins_car_id, pm_ins_car_id, amd_ext_car_look_id, AMDFlag) {

                $telerik.findElement(document, "hfInsCarID").value = ins_car_id;
                $telerik.findElement(document, "hfPMInsCarID").value = pm_ins_car_id;
                $telerik.findElement(document, "hfAmdExtLookupID").value = amd_ext_car_look_id;
                $telerik.findControl(document, "rtbInsInsurance").set_value(carrierName);
                $telerik.findControl(document, "rtbInsExtCarID").set_value(amd_ext_car_look_id);

                if (carrierAddress1 == "&nbsp;") {
                    $telerik.findControl(document, "rtbInsAddress1").set_value("");
                }
                else {
                    $telerik.findControl(document, "rtbInsAddress1").set_value(carrierAddress1);
                }


                if (carrierCity == "&nbsp;") {
                    $telerik.findControl(document, "rtbInsCity").set_value("");
                }
                else {
                    $telerik.findControl(document, "rtbInsCity").set_value(carrierCity);
                }


                if (carrierZip == "&nbsp;") {
                    $telerik.findControl(document, "rtbInsZip").set_value("");
                }
                else {
                    $telerik.findControl(document, "rtbInsZip").set_value(carrierZip);
                }



                if (carrierAddress2 == "&nbsp;") {
                    $telerik.findControl(document, "rtbInsAddress2").set_value("");
                }
                else {
                    $telerik.findControl(document, "rtbInsAddress2").set_value(carrierAddress2);
                }


                if (careerState.trim() == "" || careerState == "&nbsp;") {
                    $telerik.findControl(document, "rcbInsState").set_text("");
                }
                else {
                    $telerik.findControl(document, "rcbInsState").set_text(careerState);
                }

                $telerik.findControl(document, "rtbInsInsurance").disable();

                if (pm_ins_car_id != null) {

                    var rfvInsCity = $telerik.findElement(document, "rfvInsCity");
                    ValidatorEnable(rfvInsCity, false);
                    var rfvInsZip = $telerik.findElement(document, "rfvInsZip");
                    ValidatorEnable(rfvInsZip, false);
                    var rfvAddress1 = $telerik.findElement(document, "rfvEditCarAddress1");
                    ValidatorEnable(rfvAddress1, false);
                    var rfvInsState = $telerik.findElement(document, "rfvInsState");
                    ValidatorEnable(rfvInsState, false);
                    $telerik.findElement(document, "lblReqInsCity").innerHTML = "";
                    $telerik.findElement(document, "lblInsCarState").innerHTML = "";
                    $telerik.findElement(document, "lblReqInsZip").innerHTML = "";
                    $telerik.findElement(document, "lblEditCarAddress1").innerHTML = "";
                    $telerik.findControl(document, "rtbInsAddress1").disable();
                    $telerik.findControl(document, "rtbInsAddress2").disable();
                    $telerik.findControl(document, "rtbInsCity").disable();
                    $telerik.findControl(document, "rtbInsZip").disable();
                    $telerik.findControl(document, "rcbInsState").disable();
                    $telerik.findControl(document, "rtbInsExtCarID").disable();

                }

                else if (ins_car_id != null || amd_ext_car_look_id != null) {
                    var rfvInsCity = $telerik.findElement(document, "rfvInsCity");
                    ValidatorEnable(rfvInsCity, true);
                    var rfvInsState = $telerik.findElement(document, "rfvInsState");
                    ValidatorEnable(rfvInsState, true);
                    var rfvInsZip = $telerik.findElement(document, "rfvInsZip");
                    ValidatorEnable(rfvInsZip, true);

                    var rfvInsurancecarrier = $telerik.findElement(document, "rfvInsurancecarrier");
                    ValidatorEnable(rfvInsurancecarrier, true);
                    var rfvAddress1 = $telerik.findElement(document, "rfvEditCarAddress1");
                    ValidatorEnable(rfvAddress1, true);
                    $telerik.findElement(document, "lblEditCarAddress1").innerHTML = "*";
                    $telerik.findElement(document, "lblReqInsCity").innerHTML = "*";
                    $telerik.findElement(document, "lblInsCarState").innerHTML = "*";
                    $telerik.findElement(document, "lblReqInsZip").innerHTML = "*";
                    $telerik.findControl(document, "rtbInsAddress1").disable();
                    $telerik.findControl(document, "rtbInsAddress2").disable();
                    $telerik.findControl(document, "rtbInsCity").disable();
                    $telerik.findControl(document, "rcbInsState").disable();
                    $telerik.findControl(document, "rtbInsZip").disable();
                    $telerik.findControl(document, "rtbInsExtCarID").disable();
                }

            }


            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function StateRestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || ((args.get_keyCode() < 65) || (args.get_keyCode() > 90 && args.get_keyCode() < 97) || (args.get_keyCode() > 122))) {
                    args.set_cancel(true);
                }
            }

            function ZipRestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || !((args.get_keyCode() >= 48 && args.get_keyCode() <= 57))) {
                    args.set_cancel(true);
                }
            }

            function PreventBackSpaceTemp(sender, e) {

                if (sender.readOnly) {
                    var evt = e || window.event;
                    if (evt) {
                        var keyCode = evt.charCode || evt.keyCode;
                        if (keyCode === 8) {
                            if (evt.preventDefault) {
                                evt.preventDefault();
                            } else {
                                evt.returnValue = false;
                            }
                        }
                    }
                }
            }



            function rtbDelet_Click() {
                var CarrierName = $telerik.findControl(document, "rtbInsurance")._text;
                var deleteConfirm = confirm("Are you sure you want to delete this Insurance Details - " + CarrierName + "?");

                if (deleteConfirm) {
                }
                else
                    return false;
            }


            function Update_Click(sender) {

                if (!Page_ClientValidate("vgUpdatePayerid")) {

                    return false;
                }
                var rtbInsFrontDesc = sender.id.replace("rtbUpdate", "rtbInsFrontDesc");
                var rtbInsBackDesc = sender.id.replace("rtbUpdate", "rtbInsBackDesc");
                var hfFrontImgType = document.getElementById(sender.id.replace("rtbUpdate", "hfFrontImgType")).value;
                var hfBackImgType = document.getElementById(sender.id.replace("rtbUpdate", "hfBackImgType")).value;
                if (hfFrontImgType != "") {
                    if ($find(rtbInsFrontDesc).get_value() == "") {
                        alert("Please enter description for Insurance ID Front");
                        return false;
                    }
                }

                if (hfBackImgType != "") {
                    if ($find(rtbInsBackDesc).get_value() == "") {
                        alert("Please enter description for Insurance ID Back");
                        return false;
                    }

                }

            }



            function Insert_Click(sender) {
                var rtbInsFrontDesc = sender.id.replace("rtbInsert", "rtbInsFrontDesc");
                var rtbInsBackDesc = sender.id.replace("rtbInsert", "rtbInsBackDesc");
                var hfFrontImgType = document.getElementById(sender.id.replace("rtbInsert", "hfFrontImgType")).value;
                var hfBackImgType = document.getElementById(sender.id.replace("rtbInsert", "hfBackImgType")).value;

                if (!Page_ClientValidate("vgUpdatePayerid")) {

                    return false;
                }
                if (hfFrontImgType != "") {
                    if ($find(rtbInsFrontDesc).get_value() == "") {
                        alert("Please enter description for Insurance ID Front");
                        return false;
                    }
                }

                if (hfBackImgType != "") {
                    if ($find(rtbInsBackDesc).get_value() == "") {
                        alert("Please enter description for Insurance ID Back");
                        return false;
                    }

                }

            }



            function rbImages_OnClientClicked(sender, args) {
                if ($find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems().length == 0)
                    return false;
                if (document.getElementById("<%= hfStudentid.ClientID %>").value == "") {
                    alert("Please select Student");
                    return false;
                }
                $find("<%= rwImageDetails.ClientID %>").show();
                $find("<%= rwImageDetails.ClientID %>").set_height(document.getElementById("<%= tblImageDetails.ClientID %>").clientHeight + 50);
                rgRwImgDetails_OnGridCreated($find("<%= rgRwImgDetails.ClientID %>"), '');


            }



            function rwImageDetails_OnClientShow(sender, args) {
                rgRwImgDetails_OnGridCreated($find("<%= rgRwImgDetails.ClientID %>"), '');
                $find("<%= rwImageDetails.ClientID %>").set_height(document.getElementById("<%= tblImageDetails.ClientID %>").clientHeight + 50);
            }

            function rgRwImgDetails_OnCommand(sender, args) {

            }

            function rgRwImgDetails_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (400 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = "400px";
                }

            }

            function lnkViewImage_OnClientClick(sender) {

                var attid = document.getElementById(sender.id.replace("lnkViewImage", "hfAttID")).value
            }



            var rgInsurancescrollPos;

            //When AddInsurance Info

            function ucNotFindCarrier() {


                $telerik.findElement(document, "hfInsCarID").value = "";
                $telerik.findElement(document, "hfAmdExtLookupID").value = "";
                $telerik.findElement(document, "hfPMInsCarID").value = "";

                $telerik.findControl(document, "rtbInsExtCarID").set_value("");
                $telerik.findControl(document, "rtbInsInsurance").set_value("");
                $telerik.findControl(document, "rtbInsAddress1").set_value("");
                $telerik.findControl(document, "rtbInsAddress2").set_value("");
                $telerik.findControl(document, "rtbInsCity").set_value("");
                $telerik.findControl(document, "rcbInsState").set_value("");
                $telerik.findControl(document, "rcbInsState").set_text("");
                $telerik.findControl(document, "rcbInsState").clearSelection();
                $telerik.findControl(document, "rtbInsZip").set_value("");
                var rfvInsCity = $telerik.findElement(document, "rfvInsCity");
                ValidatorEnable(rfvInsCity, true);
                var rfvInsState = $telerik.findElement(document, "rfvInsState");
                ValidatorEnable(rfvInsState, true);
                var rfvInsZip = $telerik.findElement(document, "rfvInsZip");
                ValidatorEnable(rfvInsZip, true);
                var rfvInsState = $telerik.findElement(document, "rfvInsState");
                ValidatorEnable(rfvInsState, true);
                var rfvInsurancecarrier = $telerik.findElement(document, "rfvInsurancecarrier");
                ValidatorEnable(rfvInsurancecarrier, true);
                var rfvAddress1 = $telerik.findElement(document, "rfvEditCarAddress1");
                ValidatorEnable(rfvAddress1, true);
                $telerik.findElement(document, "lblEditCarAddress1").innerHTML = "*";
                $telerik.findElement(document, "lblReqInsCity").innerHTML = "*";
                $telerik.findElement(document, "lblInsCarState").innerHTML = "*";
                $telerik.findElement(document, "lblReqInsZip").innerHTML = "*";
                $telerik.findControl(document, "rtbInsInsurance").enable();
                $telerik.findControl(document, "rtbInsAddress1").enable();
                $telerik.findControl(document, "rtbInsAddress2").enable();
                $telerik.findControl(document, "rtbInsCity").enable();
                $telerik.findControl(document, "rcbInsState").enable();
                $telerik.findControl(document, "rtbInsZip").enable();
                return false;
            }


            function InsFrontValidationFailed(sender, args) {
                var ctlId = sender.get_id();
                InsUploadValid = false;
                document.getElementById(ctlId.replace("rauInsFrontImage", "lblInsFrontUploadErr")).style.display = "inline";
                document.getElementById(ctlId.replace("rauInsFrontImage", "lblInsFrontUploadErr")).innerHTML = "Unknown File format or File size > 300KB";
            }


            function InsFrontFileUploaded(sender, args) {
                var ctlId = sender.get_id();


                document.getElementById(ctlId.replace("rauInsFrontImage", "lblInsFrontUploadErr")).innerHTML = "";
                document.getElementById(ctlId.replace("rauInsFrontImage", "tdFrontAsync")).style.width = 400;
                InsUploadValid = true;
            }

            function insFrontFileRemoved(sender, args) {
                var ctlId = sender.get_id();
                document.getElementById(ctlId.replace("rauInsFrontImage", "lblInsFrontUploadErr")).innerHTML = "";
                InsUploadValid = true;
            }



            function ChkKeyStroke(e) {

                e = e || window.event; // to work in all browsers
                //  Assigning the keycode.
                var keycode = e.keyCode;

                //  When press the enter key or Backspace key 
                if (keycode == 13 || keycode == 8) {

                    // Check for the chrome browser
                    if (navigator.userAgent.indexOf("Chrome") != -1) {
                        window.event.preventDefault();
                    } else {
                        // other browsers                                     
                        return false;
                    }
                }
            }

            function InsBackValidationFailed(sender, args) {
                var ctlId = sender.get_id();
                InsUploadValid = false;
                document.getElementById(ctlId.replace("rauInsBackImage", "lblInsBackUploadErr")).style.display = "inline";
                document.getElementById(ctlId.replace("rauInsBackImage", "lblInsBackUploadErr")).innerHTML = "Unknown File format or File size > 300KB";
            }

            function InsBackFileUploaded(sender, args) {
                var ctlId = sender.get_id();
                document.getElementById(ctlId.replace("rauInsBackImage", "lblInsBackUploadErr")).innerHTML = "";
                InsUploadValid = true;

            }

            function insBackFileRemoved(sender, args) {
                var ctlId = sender.get_id();
                document.getElementById(ctlId.replace("rauInsBackImage", "lblInsBackUploadErr")).innerHTML = "";
                InsUploadValid = true;
            }


            function rgDownload_OnRowSelected(sender, args) {
                var grid = sender;
                var MasterTable = grid.get_masterTableView();

                var hfImgFrontControlID = document.getElementById("<%= hfImgFrontControlID.ClientID %>").value;
                var hfImgBackControlID = document.getElementById("<%= hfImgBackControlID.ClientID %>").value;

                if (hfImgFrontControlID != "") {
                    var tdFrontAsync = hfImgFrontControlID.replace("btnLookUpFront", "tdFrontAsync");
                    var tdImgFront = hfImgFrontControlID.replace("btnLookUpFront", "tdImgFront");
                    var rtbInsFrontDesc = hfImgFrontControlID.replace("btnLookUpFront", "rtbInsFrontDesc");

                    var hfFrontImgType = hfImgFrontControlID.replace("btnLookUpFront", "hfFrontImgType");
                    var hfFrontFileName = hfImgFrontControlID.replace("btnLookUpFront", "hfFrontFileName");
                    var hfFrontAttID = hfImgFrontControlID.replace("btnLookUpFront", "hfFrontAttID");

                    document.getElementById(tdFrontAsync).style.display = "none";
                    document.getElementById(tdImgFront).style.display = "";
                    $find(rtbInsFrontDesc).set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("description"));

                    document.getElementById(hfFrontFileName).value = MasterTable.get_selectedItems()[0].getDataKeyValue("file_name");
                    document.getElementById(hfFrontAttID).value = MasterTable.get_selectedItems()[0].getDataKeyValue("att_id");
                    document.getElementById(hfFrontImgType).value = "INS_FRONT";

                }

                if (hfImgBackControlID != "") {

                    var tdBackAsync = hfImgBackControlID.replace("btnLookUpBack", "tdBackAsync");
                    var tdImgBack = hfImgBackControlID.replace("btnLookUpBack", "tdImgBack");
                    var rtbInsBackDesc = hfImgBackControlID.replace("btnLookUpBack", "rtbInsBackDesc");

                    var hfBackImgType = hfImgBackControlID.replace("btnLookUpBack", "hfBackImgType");

                    var hfBackFileName = hfImgBackControlID.replace("btnLookUpBack", "hfBackFileName");
                    var hfBackAttID = hfImgBackControlID.replace("btnLookUpBack", "hfBackAttID");

                    document.getElementById(tdBackAsync).style.display = "none";
                    document.getElementById(tdImgBack).style.display = "";

                    $find(rtbInsBackDesc).set_value(MasterTable.get_selectedItems()[0].getDataKeyValue("description"));

                    document.getElementById(hfBackFileName).value = MasterTable.get_selectedItems()[0].getDataKeyValue("file_name");
                    document.getElementById(hfBackAttID).value = MasterTable.get_selectedItems()[0].getDataKeyValue("att_id");
                    document.getElementById(hfBackImgType).value = "INS_BACK";
                }

                $find("<%= rgDownload.ClientID %>").clearSelectedItems();
                $find("<%= rwDownload.ClientID %>").close();
                InsUploadValid = true;

            }

            function btnLookUpFront_OnClientClick(sender) {
                document.getElementById("<%= hfImgFrontControlID.ClientID %>").value = sender.id;
                $find("<%= rwDownload.ClientID %>").show();
                return false;
            }

            function btnLookUpBack_OnClientClick(sender) {
                document.getElementById("<%= hfImgBackControlID.ClientID %>").value = sender.id;
                $find("<%= rwDownload.ClientID %>").show();
                return false;
            }

            function rwDownload_OnClientClose(sender, args) {
                document.getElementById("<%= hfImgFrontControlID.ClientID %>").value = "";
                document.getElementById("<%= hfImgBackControlID.ClientID %>").value = "";
            }

            function imgbtnFrontCancel_OnClientClick(sender) {
                document.getElementById(sender.id.replace("imgbtnFrontCancel", "tdFrontAsync")).style.display = "";
                document.getElementById(sender.id.replace("imgbtnFrontCancel", "tdImgFront")).style.display = "none";
                $find(sender.id.replace("imgbtnFrontCancel", "rtbInsFrontDesc")).set_value("");
                document.getElementById(sender.id.replace("imgbtnFrontCancel", "hfFrontImgType")).value = "";
                document.getElementById(sender.id.replace("imgbtnFrontCancel", "hfFrontFileName")).value = "";
                document.getElementById(sender.id.replace("imgbtnFrontCancel", "hfFrontAttID")).value = "";
                return false;
            }

            function imgbtnBackCancel_OnClientClick(sender) {
                document.getElementById(sender.id.replace("imgbtnBackCancel", "tdBackAsync")).style.display = "";
                document.getElementById(sender.id.replace("imgbtnBackCancel", "tdImgBack")).style.display = "none";
                $find(sender.id.replace("imgbtnBackCancel", "rtbInsBackDesc")).set_value("");
                document.getElementById(sender.id.replace("imgbtnBackCancel", "hfBackFileName")).value = "";
                document.getElementById(sender.id.replace("imgbtnBackCancel", "hfBackAttID")).value = "";
                document.getElementById(sender.id.replace("imgbtnBackCancel", "hfBackImgType")).value = "";
                return false;
            }
            function rwDownload_OnClientShow(sender, args) {


                $find("<%= rwDownload.ClientID %>").set_height(document.getElementById("<%= tbDownload.ClientID %>").clientHeight + 50);
            }


            function rgRwImgDetails_onRowDataBound(sender, args) {


            }


            function imgViewRMI_OnClientClick(sender) {
                document.getElementById("<%= hfSelAttID.ClientID %>").value = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender, "tr").cells[4].innerHTML;
                document.getElementById("<%= btnAttch.ClientID %>").click();

                return false;
            }
            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());


                    }
                }
            }

            function rcbInsRel_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() == "SELF") {
                    wsPMSystem.GetSubscriberDetails(document.getElementById("<%= hfStudentid.ClientID %>").value, getInsertStuRelSuccess, getInsertStuRelFailure);
                }
                else {
                    $telerik.findControl(document, "rtbInsInsFirstName").set_value("");
                    $telerik.findControl(document, "rtbInsLastName").set_value("");
                    $telerik.findControl(document, "rtbInsssn").set_value("");
                    $telerik.findControl(document, "rcbInsGender").set_text("");
                    $telerik.findControl(document, "rcbInsGender").set_value("");
                    $telerik.findControl(document, "rcbInsGender").clearSelection();
                    $telerik.findControl(document, "rtbInsAdd1").set_value("");
                    $telerik.findControl(document, "rtbInsAdd2").set_value("");
                    $telerik.findControl(document, "rtbInsPrimCity").set_value("");
                    $telerik.findControl(document, "rcbInsPrimState").set_value("");
                    $telerik.findControl(document, "rcbInsPrimState").set_text("");
                    $telerik.findControl(document, "rcbInsPrimState").clearSelection();
                    $telerik.findControl(document, "rtbZIP").set_value("");
                    $telerik.findControl(document, "rdpInsertPrimaryDOB").get_dateInput().set_value("");
                    $telerik.findControl(document, "rtbInsInsFirstName").enable();
                    $telerik.findControl(document, "rtbInsLastName").enable();
                    $telerik.findControl(document, "rtbInsAdd1").enable();
                    $telerik.findControl(document, "rtbInsssn").enable();
                    $telerik.findControl(document, "rcbInsGender").enable();
                    $telerik.findControl(document, "rtbInsAdd1").enable();
                    $telerik.findControl(document, "rtbInsAdd2").enable();
                    $telerik.findControl(document, "rtbInsPrimCity").enable();
                    $telerik.findControl(document, "rcbInsPrimState").enable();
                    $telerik.findControl(document, "rtbZIP").enable();
                    $telerik.findControl(document, "rdpInsertPrimaryDOB").set_enabled(true);
                }
            }

            function getInsertStuRelSuccess(dataValues) {
                SubscriberDetails = dataValues;

                if (SubscriberDetails[0].ErrMsg == "SUCCESS") {
                    $telerik.findControl(document, "rtbInsInsFirstName").set_value(SubscriberDetails[0].first_name);
                    $telerik.findControl(document, "rtbInsLastName").set_value(SubscriberDetails[0].last_name);
                    $telerik.findControl(document, "rdpInsertPrimaryDOB").get_dateInput().set_value(SubscriberDetails[0].birth_date);
                    $telerik.findControl(document, "rtbInsssn").set_value(SubscriberDetails[0].fid_ssn);
                    $telerik.findControl(document, "rtbInsAdd1").set_value(SubscriberDetails[0].address_1);
                    $telerik.findControl(document, "rtbInsAdd2").set_value(SubscriberDetails[0].address_2);
                    $telerik.findControl(document, "rtbInsPrimCity").set_value(SubscriberDetails[0].city);

                    if (SubscriberDetails[0].state != "") {
                        if ($telerik.findControl(document, "rcbInsPrimState").findItemByText(SubscriberDetails[0].state) != null) {
                            $telerik.findControl(document, "rcbInsPrimState").findItemByText(SubscriberDetails[0].state).select();
                            $telerik.findControl(document, "rcbInsPrimState").set_text(SubscriberDetails[0].state);
                        }
                    }
                    $telerik.findControl(document, "rtbZIP").set_value(SubscriberDetails[0].zip);
                    if (SubscriberDetails[0].gender != "") {
                        if (SubscriberDetails[0].gender == "M") {
                            $telerik.findControl(document, "rcbInsGender").findItemByText("Male").select();
                            $telerik.findControl(document, "rcbInsGender").set_value(SubscriberDetails[0].gender);

                        }
                        else {
                            $telerik.findControl(document, "rcbInsGender").findItemByText("Female").select();
                            $telerik.findControl(document, "rcbInsGender").set_value(SubscriberDetails[0].gender);
                        }
                    }

                    $telerik.findControl(document, "rtbInsLastName").disable();
                    $telerik.findControl(document, "rtbInsInsFirstName").disable();
                    $telerik.findControl(document, "rtbInsAdd1").disable();
                    $telerik.findControl(document, "rtbInsssn").disable();
                    $telerik.findControl(document, "rtbInsAdd1").disable();
                    $telerik.findControl(document, "rtbInsAdd2").disable();
                    $telerik.findControl(document, "rcbInsGender").disable();
                    $telerik.findControl(document, "rtbInsPrimCity").disable();
                    $telerik.findControl(document, "rcbInsPrimState").disable();
                    $telerik.findControl(document, "rtbZIP").disable();
                    $telerik.findControl(document, "rdpInsertPrimaryDOB").set_enabled(false);
                }
            }


            function getInsertStuRelFailure(dataValues) {
                alert(dataValues);
            }


            function rcbEditRel_OnClientSelectedIndexChanged(sender, args) {

                if (sender.get_value() == "SELF") {
                    wsPMSystem.GetSubscriberDetails(document.getElementById("<%= hfStudentid.ClientID %>").value, getEditSuccess, getEditFailure);
                }
                else {

                    $telerik.findControl(document, "rtbEditInsFirstName").set_value("");
                    $telerik.findControl(document, "rtbEditLastName").set_value("");
                    $telerik.findControl(document, "rdpEditPrimaryDOB").get_dateInput().set_value("");
                    $telerik.findControl(document, "rtbEditssn").set_value("");
                    $telerik.findControl(document, "rcbEditGender").set_text("");
                    $telerik.findControl(document, "rcbEditGender").set_value("");
                    $telerik.findControl(document, "rcbEditGender").clearSelection();
                    $telerik.findControl(document, "rtbEditAdd1").set_value("");
                    $telerik.findControl(document, "rtbEditAdd2").set_value("");
                    $telerik.findControl(document, "rtbEditPrimCity").set_value("");
                    $telerik.findControl(document, "rcbEditPrimState").set_text("");
                    $telerik.findControl(document, "rcbEditPrimState").set_value("");
                    $telerik.findControl(document, "rcbEditPrimState").clearSelection();
                    $telerik.findControl(document, "rtbEditZip").set_value("");
                    $telerik.findControl(document, "rtbEditInsFirstName").enable();
                    $telerik.findControl(document, "rtbEditLastName").enable();
                    $telerik.findControl(document, "rtbEditssn").enable();
                    $telerik.findControl(document, "rcbEditGender").enable();
                    $telerik.findControl(document, "rtbEditAdd1").enable();
                    $telerik.findControl(document, "rtbEditAdd2").enable();
                    $telerik.findControl(document, "rtbEditPrimCity").enable();
                    $telerik.findControl(document, "rcbEditPrimState").enable();
                    $telerik.findControl(document, "rtbEditZip").enable();
                    $telerik.findControl(document, "rdpEditPrimaryDOB").set_enabled(true);
                }
            }

            function getEditSuccess(dataValues) {
                EditSubscriber = dataValues;
                if (EditSubscriber[0].ErrMsg == "SUCCESS") {
                    $telerik.findControl(document, "rtbEditInsFirstName").set_value(EditSubscriber[0].first_name);
                    $telerik.findControl(document, "rtbEditLastName").set_value(EditSubscriber[0].last_name);
                    $telerik.findControl(document, "rdpEditPrimaryDOB").get_dateInput().set_value(EditSubscriber[0].birth_date);
                    $telerik.findControl(document, "rtbEditssn").set_value(EditSubscriber[0].fid_ssn);

                    if (EditSubscriber[0].gender != "") {
                        if (EditSubscriber[0].gender == "M") {
                            $telerik.findControl(document, "rcbEditGender").findItemByText("Male").select();
                            $telerik.findControl(document, "rcbEditGender").set_value(EditSubscriber[0].gender);
                        }
                        else {
                            $telerik.findControl(document, "rcbEditGender").findItemByText("Female").select();
                            $telerik.findControl(document, "rcbEditGender").set_value(EditSubscriber[0].gender);
                        }
                    }

                    $telerik.findControl(document, "rtbEditAdd1").set_value(EditSubscriber[0].address_1);
                    $telerik.findControl(document, "rtbEditAdd2").set_value(EditSubscriber[0].address_2);
                    $telerik.findControl(document, "rtbEditPrimCity").set_value(EditSubscriber[0].city);

                    if (EditSubscriber[0].state != "") {
                        if ($telerik.findControl(document, "rcbEditPrimState").findItemByText(EditSubscriber[0].state) != null) {
                            $telerik.findControl(document, "rcbEditPrimState").findItemByText(EditSubscriber[0].state).select();
                            $telerik.findControl(document, "rcbEditPrimState").set_text(EditSubscriber[0].state);
                        }
                    }
                    $telerik.findControl(document, "rtbEditZip").set_value(EditSubscriber[0].zip);
                    $telerik.findControl(document, "rtbEditInsFirstName").disable();
                    $telerik.findControl(document, "rtbEditLastName").disable();
                    $telerik.findControl(document, "rtbEditssn").disable();
                    $telerik.findControl(document, "rcbEditGender").disable();
                    $telerik.findControl(document, "rtbEditAdd1").disable();
                    $telerik.findControl(document, "rtbEditAdd2").disable();
                    $telerik.findControl(document, "rtbEditPrimCity").disable();
                    $telerik.findControl(document, "rcbEditPrimState").disable();
                    $telerik.findControl(document, "rtbEditZip").disable();
                    $telerik.findControl(document, "rdpEditPrimaryDOB").set_enabled(false);

                }
            }


            function getEditFailure(dataValues) {
                alert(dataValues);
            }

            function rcbBillPM_OnClientSelectedIndexChanging(sender, args) {
                var msg = "";
                if (args.get_item().get_value() != null || args.get_item().get_value() != "") {
                    if (args.get_item().get_value() == "SELFPAY") {
                        var msg = "Do you want to change Billing Option for Health to 'Always Self Pay'?";
                    }
                    else {
                        var msg = "Do you want to change Billing Option for Health to 'Bill Insurance'?";
                    }
                }
                if (confirm(msg)) {
                    args.set_cancel(false);
                }
                else {
                    args.set_cancel(true);
                }

            }

            function rcbBillPM_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    if (sender.get_value() == "INSURANCE") {
                        document.getElementById("<%= tdPMReason.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdPMSelfpayReason.ClientID %>").style.display = "none";

                        $find("<%= rbBillPM.ClientID %>").click();
                    } else {
                        $find("<%= rcbPMSelfPayReason.ClientID %>").set_text("");
                        $find("<%= rcbPMSelfPayReason.ClientID %>").set_value("");
                        $find("<%= rcbPMSelfPayReason.ClientID %>").clearSelection();

                        document.getElementById("<%= tdPMReason.ClientID %>").style.display = "";
                        document.getElementById("<%= tdPMSelfpayReason.ClientID %>").style.display = "";
                    }
                }
            }

            function rcbBillCOUNSEL_OnClientSelectedIndexChanging(sender, args) {
                var msg = "";
                if (args.get_item().get_value() != null || args.get_item().get_value() != "") {
                    if (args.get_item().get_value() == "SELFPAY") {
                        var msg = "Do you want to change Billing Option for Counseling to 'Always Self Pay'?";
                    }
                    else {
                        var msg = "Do you want to change Billing Option for Counseling to 'Bill Insurance'?";
                    }
                }
                if (confirm(msg)) {
                    args.set_cancel(false);
                }
                else {
                    args.set_cancel(true);
                }
            }

            function rcbBillCOUNSEL_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    if (sender.get_value() == "INSURANCE") {
                        document.getElementById("<%= tdCounselSelfPay.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdCounselSelfPayRea.ClientID %>").style.display = "none";

                        $find("<%= rbBillCOUNSEL.ClientID %>").click();
                    } else {
                        $find("<%= rcbCounselSelfPayReason.ClientID %>").set_text("");
                        $find("<%= rcbCounselSelfPayReason.ClientID %>").set_value("");
                        $find("<%= rcbCounselSelfPayReason.ClientID %>").clearSelection();

                        document.getElementById("<%= tdCounselSelfPay.ClientID %>").style.display = "";
                        document.getElementById("<%= tdCounselSelfPayRea.ClientID %>").style.display = "";
                    }
                }
            }

            function rcbBillADS_OnClientSelectedIndexChanging(sender, args) {
                var msg = "";
                if (args.get_item().get_value() != null || args.get_item().get_value() != "") {
                    if (args.get_item().get_value() == "SELFPAY") {
                        var msg = "Do you want to change Billing Option for Athletic to 'Always Self Pay'?";
                    }
                    else {
                        var msg = "Do you want to change Billing Option for Athletic to 'Bill Insurance'?";
                    }
                }

                if (confirm(msg)) {
                    args.set_cancel(false);
                }
                else {
                    args.set_cancel(true);
                }
            }

            function rcbBillADS_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    if (sender.get_value() == "INSURANCE") {
                        document.getElementById("<%= tdAthleteReason.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdAthSelfpayReason.ClientID %>").style.display = "none";

                        $find("<%= rbBillADS.ClientID %>").click();
                    } else {
                        $find("<%= rcbAthSelfPayReason.ClientID %>").set_text("");
                        $find("<%= rcbAthSelfPayReason.ClientID %>").set_value("");
                        $find("<%= rcbAthSelfPayReason.ClientID %>").clearSelection();

                        document.getElementById("<%= tdAthleteReason.ClientID %>").style.display = "";
                        document.getElementById("<%= tdAthSelfpayReason.ClientID %>").style.display = "";
                    }
                }
            }

            function lnkCarrierInfo(sender) {
                if ($find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems().length == 0)
                    return false;
                ClearInsuranceCarrier()
                wsPMSystem.GetCarrierInsuranceInfo($find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("STU_INS_INFO_ID"), GetVOICarrierInfoSuccess, GetVOICarrierInfoFailure);
                return false;

            }
            function ClearInsuranceCarrier() {
                $find("<%= rtbBOInsInsurance.ClientID %>").set_value("");
                $find("<%= rtbBOInsAddress1.ClientID %>").set_value("");
                $find("<%= rtbBOInsAddress2.ClientID %>").set_value("");
                $find("<%= rtbBOInsCity.ClientID %>").set_value("");
                $find("<%= rtbBOInsState.ClientID %>").set_value("");
                $find("<%= rtbBOInsZip.ClientID %>").set_value("");

                $find("<%= rtbSMCIns.ClientID %>").set_value("");
                $find("<%= rtbSMCInsAddress.ClientID %>").set_value("");
                $find("<%= rtbSMCInsAddress2.ClientID %>").set_value("");
                $find("<%= rtbSMCInsCity.ClientID %>").set_value("");
                $find("<%= rtbSMCInsState.ClientID %>").set_value("");
                $find("<%= rtbSMCInsZip.ClientID %>").set_value("");

                $find("<%= rtbLocalInsCar.ClientID %>").set_value("");
                $find("<%= rtbLocInsCarAdd1.ClientID %>").set_value("");
                $find("<%= rtbLocCarInsAdd2.ClientID %>").set_value("");
                $find("<%= rtbLocCarInsCity.ClientID %>").set_value("");
                $find("<%= rtbLocCarInsState.ClientID %>").set_value("");
                $find("<%= rtbLocCarInsZip.ClientID %>").set_value("");
            }


            function GetVOICarrierInfoSuccess(result) {

                if (result["OutPut"] == "SUCCESS") {
                    $find("<%= rtbBOInsInsurance.ClientID %>").set_value(result["InsCarrier"]);
                    $find("<%= rtbBOInsAddress1.ClientID %>").set_value(result["Address1"]);
                    $find("<%= rtbBOInsAddress2.ClientID %>").set_value(result["Address2"]);
                    $find("<%= rtbBOInsCity.ClientID %>").set_value(result["City"]);
                    $find("<%= rtbBOInsState.ClientID %>").set_value(result["State"]);
                    $find("<%= rtbBOInsZip.ClientID %>").set_value(result["Zip"]);

                    $find("<%= rtbSMCIns.ClientID %>").set_value(result["SoftcareCarrier"]);
                    $find("<%= rtbSMCInsAddress.ClientID %>").set_value(result["SoftcareAddress1"]);
                    $find("<%= rtbSMCInsAddress2.ClientID %>").set_value(result["SoftcareAddress2"]);
                    $find("<%= rtbSMCInsCity.ClientID %>").set_value(result["SoftcareCity"]);
                    $find("<%= rtbSMCInsState.ClientID %>").set_value(result["SoftcareState"]);
                    $find("<%= rtbSMCInsZip.ClientID %>").set_value(result["SoftcareZip"]);
                    if (result["SoftcareCarrier"] == "")
                        document.getElementById("<%= lblNoSMCInsMap.ClientID %>").innerHTML = "NO INSURANCE MAPPING";
                    else
                        document.getElementById("<%= lblNoSMCInsMap.ClientID %>").innerHTML = "";

                    $find("<%= rtbLocalInsCar.ClientID %>").set_value(result["LocalCarrier"]);
                    $find("<%= rtbLocInsCarAdd1.ClientID %>").set_value(result["LocalAddress1"]);
                    $find("<%= rtbLocCarInsAdd2.ClientID %>").set_value(result["LocalAddress2"]);
                    $find("<%= rtbLocCarInsCity.ClientID %>").set_value(result["LocalCity"]);
                    $find("<%= rtbLocCarInsState.ClientID %>").set_value(result["LocalState"]);
                    $find("<%= rtbLocCarInsZip.ClientID %>").set_value(result["LocalZip"]);

                    $find("<%= rwCarrierInfo.ClientID %>").set_title("Carrier Info - " + result["PrimaryInsLastName"] + " , " + result["PrimartyInsFirstName"]);
                    $find("<%= rwCarrierInfo.ClientID %>").show();
                } else {
                    alert(result["OutPut"]);
                }
            }

            function GetVOICarrierInfoFailure(result) {
                alert(result.get_message());
            }

            //Added by Balkis on 12-Oct-2016 - Begin - To show eligibility history and rejected reasons
            function imgInsInfoRespHist_OnClientClick(sender) {
                if ($find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems().length == 0)
                    return false;
                BindInsInfoVOIHistory();
                return false;
            }

            function BindInsInfoVOIHistory() {
                var rgInsInfoVOIHistory = $find("<%= rgInsInfoVOIHistory.ClientID %>").get_masterTableView();
                $find("<%= ralpInsUpdatePayerID.ClientID %>").show("<%= tblInsInfoVOIHistory.ClientID %>");
                wsPMSystem.GetVOIHistory($find("<%= rgInsurance.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("STU_INS_INFO_ID"), rgInsInfoVOIHistory.get_currentPageIndex(), GetInsInfoVOIHistorySuccess, GetInsInfoVOIHistoryFailure);
            }

            function GetInsInfoVOIHistorySuccess(InsInfoVOIHistoryList) {
                var rgInsInfoVOIHistory = $find("<%= rgInsInfoVOIHistory.ClientID %>").get_masterTableView();
                if (InsInfoVOIHistoryList.length > 0) {
                    if (InsInfoVOIHistoryList[0].ErrMsg == "SUCCESS") {
                        rgInsInfoVOIHistory.set_virtualItemCount(InsInfoVOIHistoryList[0].RowCount);
                        rgInsInfoVOIHistory.set_dataSource(InsInfoVOIHistoryList);
                        rgInsInfoVOIHistory.dataBind();
                        rgInsInfoVOIHistory.selectItem(rgInsInfoVOIHistory.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(InsInfoVOIHistoryList[0].ErrMsg.split("|")[1]);
                    }
                }
                else {
                    EmptyInsInfoVOIHistoryGrid();
                    EmptyInsInfoEDIRejReaHistoryGrid();
                }
                $find("<%= ralpInsUpdatePayerID.ClientID %>").hide("<%= tblInsInfoVOIHistory.ClientID %>");
            }

            function GetInsInfoVOIHistoryFailure(result) {
                $find("<%= ralpInsUpdatePayerID.ClientID %>").hide("<%= tblInsInfoVOIHistory.ClientID %>");
                alert(result.get_message());
            }

            function EmptyInsInfoVOIHistoryGrid() {
                $find("<%=rgInsInfoVOIHistory.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%=rgInsInfoVOIHistory.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%=rgInsInfoVOIHistory.ClientID %>").get_masterTableView().dataBind();
                return false;
            }

            function rgInsInfoVOIHistory_OnCommand(sender, args) {
                BindInsInfoVOIHistory();
                args.set_cancel(true);
            }

            function rgInsInfoVOIHistory_OnRowDataBound(sender, args) {
                var imgInsInfoEDIReport = args.get_item().findElement("imgInsInfoEDIReport");
                imgInsInfoEDIReport.setAttribute("rgInsInfoVOIHistoryRowIndex", args.get_item().get_itemIndexHierarchical());

                if (args.get_item().get_dataItem().requestType == "EDI" || args.get_item().get_dataItem().requestType == "EDI_REALTIME")
                    imgInsInfoEDIReport.style.display = "";
                else
                    imgInsInfoEDIReport.style.display = "none";
            }

            function rgInsInfoVOIHistory_OnRowSelected(sender, args) {
                $find("<%= ralpInsUpdatePayerID.ClientID %>").show("<%= tblInsInfoVOIHistory.ClientID %>");
                wsPMSystem.BindEDIRejReasons(args.getDataKeyValue("EDIVOIWorkQueID"), args.getDataKeyValue("EDI270OutDetID"), BindInsInfoEDIRejReaHistorySuccess, BindInsInfoEDIRejReasonsFailure);
                return false;
            }

            function BindInsInfoEDIRejReaHistorySuccess(InsInfoEDIRejReaHistoryList) {
                var rgInsInfoEDIRejReaHistory = $find("<%= rgInsInfoEDIRejReaHistory.ClientID %>").get_masterTableView();
                if (InsInfoEDIRejReaHistoryList.length > 0) {
                    if (InsInfoEDIRejReaHistoryList[0].ErrMsg == "SUCCESS") {
                        rgInsInfoEDIRejReaHistory.set_dataSource(InsInfoEDIRejReaHistoryList);
                        rgInsInfoEDIRejReaHistory.dataBind();
                        $find("<%= rwInsInfoVOIHistory.ClientID  %>").show();
                    }
                    else {
                        alert(InsInfoEDIRejReaHistoryList[0].ErrMsg);
                    }
                }
                else {
                    EmptyInsInfoEDIRejReaHistoryGrid();
                }
                $find("<%= ralpInsUpdatePayerID.ClientID %>").hide("<%= tblInsInfoVOIHistory.ClientID %>");
            }

            function BindInsInfoEDIRejReasonsFailure(result) {
                alert(result.get_message());
            }

            function EmptyInsInfoEDIRejReaHistoryGrid() {
                $find("<%=rgInsInfoEDIRejReaHistory.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%=rgInsInfoEDIRejReaHistory.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwInsInfoVOIHistory.ClientID  %>").show();
                return false;
            }

            function rgInsInfoVOIHistory_GridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (scrollArea != null) {
                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = 150 + "px";
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgInsInfoEDIRejReasons_GridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (scrollArea != null) {
                    if (250 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = 250 + "px";
                    }
                }
            }

            function imgInsInfoEDIReport_OnClientClick(sender) {
                var rgInsInfoVOIHistory = $find("<%= rgInsInfoVOIHistory.ClientID %>");
                rgInsInfoVOIHistory.get_masterTableView().clearSelectedItems();
                var rgInsInfoVOIHistoryRowIndex = sender.getAttribute("rgInsInfoVOIHistoryRowIndex");
                rgInsInfoVOIHistory.get_masterTableView().get_dataItems()[rgInsInfoVOIHistoryRowIndex].set_selected(true);
                document.getElementById("<%= hfInsInfoHisEDIWorkQueID.ClientID %>").value = rgInsInfoVOIHistory.get_masterTableView().get_dataItems()[rgInsInfoVOIHistoryRowIndex].getDataKeyValue("EDIVOIWorkQueID");
            }

            function rwInsInfoVOIHistory_OnClientShow(sender, args) {
                rgInsInfoVOIHistory_GridCreated($find("<%= rgInsInfoVOIHistory.ClientID %>"), '');
                rgInsInfoEDIRejReasons_GridCreated($find("<%= rgInsInfoEDIRejReaHistory.ClientID %>"), '');
            }
            //Added by Balkis on 12-Oct-2016 - End - To show eligibility history and rejected reasons   

            //Added by Balkis on 23-Apr-2018 - Begin - Self pay reason changes

            function cvPMSelfPayReason_ClientValidationFunction(sender, args) {
                if ($find("<%= rcbPMSelfPayReason.ClientID %>").get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            function rcbPMSelfPayReason_OnClientSelectedIndexChanging(sender, args) {
                if (args.get_item() != null) {
                    if (confirm("Do you want to change the self pay reason for Health to '" + args.get_item().get_text() + "'?")) {
                        args.set_cancel(false);
                    }
                    else {
                        args.set_cancel(true);
                    }
                }
            }

            function rcbPMSelfPayReason_OnClientSelectedIndexChanged(sender, args) {
                Page_ClientValidate('vgPMSelfPayReason')
            }

            function cvCounselSelfPayReason_ClientValidationFunction(sender, args) {
                if ($find("<%= rcbCounselSelfPayReason.ClientID %>").get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            function rcbCounselSelfPayReason_OnClientSelectedIndexChanging(sender, args) {
                if (args.get_item() != null) {
                    if (confirm("Do you want to change the self pay reason for Counseling to '" + args.get_item().get_text() + "'?")) {
                        args.set_cancel(false);
                    }
                    else {
                        args.set_cancel(true);
                    }
                }
            }

            function rcbCounselSelfPayReason_OnClientSelectedIndexChanged(sender, args) {
                Page_ClientValidate('vgCounselSelfPayReason')
            }

            function cvAthSelfPayReason_ClientValidationFunction(sender, args) {
                if ($find("<%= rcbAthSelfPayReason.ClientID %>").get_value() == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

            function rcbAthSelfPayReason_OnClientSelectedIndexChanging(sender, args) {
                if (args.get_item() != null) {
                    if (confirm("Do you want to change the self pay reason for Athletic to '" + args.get_item().get_text() + "'?")) {
                        args.set_cancel(false);
                    }
                    else {
                        args.set_cancel(true);
                    }
                }
            }

            function rcbAthSelfPayReason_OnClientSelectedIndexChanged(sender, args) {
                Page_ClientValidate('vgAthSelfPayReason')
            }
            //Added by Balkis on 23-Apr-2018 - End - Self pay reason changes

            // Added by Meenakshi on 06-July-2018 - Begin

            // while inserting


            function rcbInsPrimState_OnClientSelectedIndexChanged(sender, args) {
                document.getElementById("<%= hfInsSubState.ClientID %>").value = sender.get_text();
            }
            function rcbInsPrimState_OnClientDropDownOpening(sender, args) {
                document.getElementById("<%= hfInsSubState.ClientID %>").value = "";
            }

            function rcbInsPrimState_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearSelection();
                }
            }
            // while updating
            function rcbEditPrimState_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearSelection();
                }
            }

            function rcbEmptyPrimState_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearSelection();
                }
            }
            // Added by Meenakshi on 06-July-2018 - End  

        </script>
    </telerik:RadScriptBlock>
    <table width="100%">
        <tr>
            <td>
                <table id="tblBillOption" runat="server">
                    <tr>
                        <td>
                            <fieldset id="fsADS" runat="server" style="white-space: nowrap;">
                                <legend>
                                    <asp:Label ID="lblADSLegend" runat="server" Text="Athletic - Billing Options"></asp:Label>
                                </legend>
                                <table>
                                    <tr>
                                        <td id="tdAthletic" runat="server" style="vertical-align: top;">
                                            <asp:Label ID="lblBillAthletic" runat="server" Text="Billing: "></asp:Label>
                                        </td>
                                        <td id="tdAthleticOption" runat="server" style="vertical-align: top;">
                                            <telerik:RadComboBox ID="rcbBillADS" runat="server" Width="110px" MarkFirstMatch="true"
                                                OnClientSelectedIndexChanging="rcbBillADS_OnClientSelectedIndexChanging" OnClientSelectedIndexChanged="rcbBillADS_OnClientSelectedIndexChanged"
                                                AutoPostBack="false">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="Bill Insurance" Value="INSURANCE" />
                                                    <telerik:RadComboBoxItem Text="Always Self Pay" Value="SELFPAY" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadButton ID="rbBillADS" runat="server" Style="display: none;">
                                            </telerik:RadButton>
                                        </td>
                                        <td id="tdAthleteReason" runat="server" style="vertical-align: top;">
                                            <asp:Label ID="lblAthReason" runat="server" Text="Reason:"></asp:Label>
                                        </td>
                                        <td id="tdAthSelfpayReason" runat="server" style="vertical-align: top;">
                                            <telerik:RadComboBox ID="rcbAthSelfPayReason" runat="server" Width="120px" MarkFirstMatch="true"
                                                DataTextField="reason_code" DataValueField="selfpay_rea_id" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" DropDownWidth="350px" HighlightTemplatedItems="true" EnableLoadOnDemand="true"
                                                ChangeTextOnKeyBoardNavigation="true" DataSourceID="sdsReasonCodes" AutoPostBack="true"
                                                OnClientSelectedIndexChanging="rcbAthSelfPayReason_OnClientSelectedIndexChanging"
                                                OnClientSelectedIndexChanged="rcbAthSelfPayReason_OnClientSelectedIndexChanged"
                                                OnSelectedIndexChanged="rcbAthSelfPayReason_OnSelectedIndexChanged">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 150px;" valign="top">
                                                                <asp:Label ID="lblAthHeaderReasonCode" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 150px;" valign="top">
                                                                <asp:Label ID="lblAthHeaderReason" runat="server" Width="150px" Text="Reason"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 150px;" valign="top">
                                                                <asp:Label ID="lblAthItemResonCode" runat="server" SkinID="NoBold" Width="150px"
                                                                    Text='<%#Eval("Reason_code")%>'></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 150px;" valign="top">
                                                                <asp:Label ID="lblAthItemReason" runat="server" SkinID="NoBold" Width="150px" Text='<%#Eval("Reason")%>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblMandAthSelfPayReason" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:CustomValidator ID="cvAthSelfPayReason" runat="server" ControlToValidate="rcbAthSelfPayReason"
                                                ClientValidationFunction="cvAthSelfPayReason_ClientValidationFunction" ValidateEmptyText="true"
                                                ValidationGroup="vgAthSelfPayReason" Display="Dynamic" ErrorMessage="<br> Please select reason"
                                                ForeColor="Red" />
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                        <td>
                            <fieldset id="fsPM" runat="server" style="white-space: nowrap;">
                                <legend>
                                    <asp:Label ID="lblPMLegend" runat="server" Text="Health - Billing Options"></asp:Label></legend>
                                <table>
                                    <tr>
                                        <td id="tdPM" runat="server" style="vertical-align: top;">
                                            <asp:Label ID="lblBillPM" runat="server" Text="Billing: "></asp:Label>
                                        </td>
                                        <td id="tdPMOption" runat="server" style="vertical-align: top;">
                                            <telerik:RadComboBox ID="rcbBillPM" runat="server" Width="110px" MarkFirstMatch="true"
                                                OnClientSelectedIndexChanging="rcbBillPM_OnClientSelectedIndexChanging" OnClientSelectedIndexChanged="rcbBillPM_OnClientSelectedIndexChanged"
                                                AutoPostBack="false">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="Bill Insurance" Value="INSURANCE" />
                                                    <telerik:RadComboBoxItem Text="Always Self Pay" Value="SELFPAY" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadButton ID="rbBillPM" runat="server" Style="display: none;">
                                            </telerik:RadButton>
                                        </td>
                                        <td id="tdPMReason" runat="server" style="vertical-align: top;">
                                            <asp:Label ID="lblPMReason" runat="server" Text="Reason:"></asp:Label>
                                        </td>
                                        <td id="tdPMSelfpayReason" runat="server" style="vertical-align: top;">
                                            <telerik:RadComboBox ID="rcbPMSelfPayReason" runat="server" Width="120px" MarkFirstMatch="true"
                                                DataTextField="reason_code" DataValueField="selfpay_rea_id" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" DropDownWidth="350px" HighlightTemplatedItems="true" EnableLoadOnDemand="true"
                                                ChangeTextOnKeyBoardNavigation="true" DataSourceID="sdsReasonCodes" AutoPostBack="true"
                                                OnClientSelectedIndexChanging="rcbPMSelfPayReason_OnClientSelectedIndexChanging"
                                                OnClientSelectedIndexChanged="rcbPMSelfPayReason_OnClientSelectedIndexChanged"
                                                OnSelectedIndexChanged="rcbPMSelfPayReason_OnSelectedIndexChanged">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 150px;" valign="top">
                                                                <asp:Label ID="lblPMHeaderReasonCode" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 150px;" valign="top">
                                                                <asp:Label ID="lblPMHeaderReason" runat="server" Text="Reason"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 150px;" valign="top">
                                                                <asp:Label ID="lblPMItemResonCode" runat="server" SkinID="NoBold" Text='<%#Eval("Reason_code")%>'></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 150px;" valign="top">
                                                                <asp:Label ID="lblPMItemReason" runat="server" SkinID="NoBold" Text='<%#Eval("Reason")%>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblMandPMSelfPayReason" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:CustomValidator ID="cvPMSelfPayReason" runat="server" ControlToValidate="rcbPMSelfPayReason"
                                                ClientValidationFunction="cvPMSelfPayReason_ClientValidationFunction" ValidateEmptyText="true"
                                                ValidationGroup="vgPMSelfPayReason" Display="Dynamic" ErrorMessage="<br> Please select reason"
                                                ForeColor="Red" />
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                        <td>
                            <fieldset id="fsCounsel" runat="server" style="white-space: nowrap;">
                                <legend>
                                    <asp:Label ID="lblCounselLegend" runat="server" Text="Counseling - Billing Options"></asp:Label></legend>
                                <table>
                                    <tr>
                                        <td id="tdCoun" runat="server" style="vertical-align: top;">
                                            <asp:Label ID="lblBillCOUN" runat="server" Text="Billing: "></asp:Label>
                                        </td>
                                        <td id="tdCounOption" runat="server" style="vertical-align: top;">
                                            <telerik:RadComboBox ID="rcbBillCOUNSEL" runat="server" Width="110px" MarkFirstMatch="true"
                                                AutoPostBack="false" OnClientSelectedIndexChanging="rcbBillCOUNSEL_OnClientSelectedIndexChanging"
                                                OnClientSelectedIndexChanged="rcbBillCOUNSEL_OnClientSelectedIndexChanged">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="Bill Insurance" Value="INSURANCE" />
                                                    <telerik:RadComboBoxItem Text="Always Self Pay" Value="SELFPAY" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadButton ID="rbBillCOUNSEL" runat="server" Style="display: none;">
                                            </telerik:RadButton>
                                        </td>
                                        <td id="tdCounselSelfPay" runat="server" style="vertical-align: top;">
                                            <asp:Label ID="lblSelfPay" runat="server" Text="Reason:"></asp:Label>
                                        </td>
                                        <td id="tdCounselSelfPayRea" runat="server" style="vertical-align: top;">
                                            <telerik:RadComboBox ID="rcbCounselSelfPayReason" runat="server" Width="120px" MarkFirstMatch="true"
                                                DataTextField="reason_code" DataValueField="selfpay_rea_id" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" DropDownWidth="350px" HighlightTemplatedItems="true" EnableLoadOnDemand="true"
                                                ChangeTextOnKeyBoardNavigation="true" DataSourceID="sdsReasonCodes" OnClientSelectedIndexChanging="rcbCounselSelfPayReason_OnClientSelectedIndexChanging"
                                                OnClientSelectedIndexChanged="rcbCounselSelfPayReason_OnClientSelectedIndexChanged"
                                                OnSelectedIndexChanged="rcbCounselSelfPayReason_OnSelectedIndexChanged" AutoPostBack="true">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 150px;" valign="top">
                                                                <asp:Label ID="lblHeaderReasonCode" runat="server" Width="150px" Text="Code"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 150px;" valign="top">
                                                                <asp:Label ID="lblHeaderReason" runat="server" Width="150px" Text="Reason"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 150px;" valign="top">
                                                                <asp:Label ID="lblItemResonCode" runat="server" SkinID="NoBold" Text='<%#Eval("Reason_code")%>'></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 150px;" valign="top">
                                                                <asp:Label ID="lblItemReason" runat="server" SkinID="NoBold" Text='<%#Eval("Reason")%>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblMandCounselSelfPayReason" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:CustomValidator ID="cvCounselSelfPayReason" runat="server" ControlToValidate="rcbCounselSelfPayReason"
                                                ClientValidationFunction="cvCounselSelfPayReason_ClientValidationFunction" ValidateEmptyText="true"
                                                ValidationGroup="vgCounselSelfPayReason" Display="Dynamic" ErrorMessage="<br> Please select reason"
                                                ForeColor="Red" />
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                    </tr>
                </table>
                <table id="tbUpdatePayerid" runat="server" width="100%" style="table-layout: fixed;">
                    <tr>
                        <td>
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgInsurance" runat="server" CellSpacing="0" DataSourceID="EDSInsurancedetails"
                                        AutoGenerateColumns="False" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                        Width="100%" AllowAutomaticUpdates="True" AllowSorting="True">
                                        <ValidationSettings ValidationGroup="vgUpdatePayerid" />
                                        <ClientSettings EnablePostBackOnRowClick="true">
                                            <Selecting AllowRowSelect="true" />
                                            <ClientEvents OnGridCreated="rgInsuranceInfo_OnGridCreated" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="STU_INS_INFO_ID,PRIMARY_INSURED_NAME,PRIMARY_INSURED_FIRST_NAME"
                                            DataSourceID="EDSInsurancedetails" AllowMultiColumnSorting="true" EditMode="InPlace"
                                            CommandItemDisplay="Top" Width="100%" ClientDataKeyNames="PRIMARY_INSURED_NAME, PRIMARY_INSURED_FIRST_NAME,STU_INS_INFO_ID">
                                            <CommandItemSettings AddNewRecordText="Add Insurance Details" RefreshText="" />
                                            <RowIndicatorColumn Visible="False">
                                            </RowIndicatorColumn>
                                            <ExpandCollapseColumn Created="True">
                                            </ExpandCollapseColumn>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                    Visible="false">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn DataField="STU_INS_INFO_ID" FilterControlAltText="Filter STU_INS_INFO_ID column"
                                                    HeaderText="Stu Ins ID" SortExpression="STU_INS_INFO_ID" UniqueName="STU_INS_INFO_ID">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEStuInsID" runat="server" Text='<%# Bind("STU_INS_INFO_ID") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblStuInsID" runat="server" SkinID="NoBold" Text='<%# Bind("STU_INS_INFO_ID") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PRIMARY_INSURED_NAME" FilterControlAltText="Filter PRIMARY_INSURED_NAME column"
                                                    HeaderText="Primary Ins Name" SortExpression="PRIMARY_INSURED_NAME" UniqueName="PRIMARY_INSURED_NAME">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="rtbPrimInsName" runat="server" Text='<%# Bind("PRIMARY_INSURED_NAME") %>'>
                                                        </asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPrimInsName" runat="server" SkinID="NoBold" Text='<%# Bind("PRIMARY_INSURED_NAME") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PRIMARY_INSURED_FIRST_NAME" FilterControlAltText="Filter PRIMARY_INSURED_FIRST_NAME column"
                                                    HeaderText="Primary Ins First Name" SortExpression="PRIMARY_INSURED_FIRST_NAME"
                                                    UniqueName="PRIMARY_INSURED_FIRST_NAME">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="rtbPrimInsFrstName" runat="server" Text='<%# Bind("PRIMARY_INSURED_FIRST_NAME") %>'>
                                                        </asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblbPrimInsFrstName" runat="server" SkinID="NoBold" Text='<%# Bind("PRIMARY_INSURED_FIRST_NAME") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="STU_RELATIONSHIP_TO_INSURED" FilterControlAltText="Filter STU_RELATIONSHIP_TO_INSURED column"
                                                    HeaderText="Student Rel To Ins" SortExpression="STU_RELATIONSHIP_TO_INSURED"
                                                    UniqueName="STU_RELATIONSHIP_TO_INSURED">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditStuRelIns" runat="server" Text='<%# Bind("STU_RELATIONSHIP_TO_INSURED") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblStuRelIns" runat="server" SkinID="NoBold" Text='<%# Bind("STU_RELATIONSHIP_TO_INSURED") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="INSURANCE_CARRIER" FilterControlAltText="Filter INSURANCE_CARRIER column"
                                                    HeaderText="Insurance Carrier" SortExpression="INSURANCE_CARRIER" UniqueName="INSURANCE_CARRIER">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditInsCarr" runat="server" Text='<%# Bind("INSURANCE_CARRIER") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblInsuranceCarr" runat="server" SkinID="NoBold" Text='<%#IIF(Eval("INS_CAR_ID")  Is Nothing AND Eval("PM_INS_CAR_ID") Is Nothing ,Eval("INSURANCE_CARRIER"),IIF(Eval("PM_INS_CAR_ID") Is Nothing , Eval("INSURANCE_CARRIERS.CARRIER_NAME"), Eval("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC")))%>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="180px" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="180px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="ID Front" UniqueName="IDFront">
                                                    <ItemTemplate>
                                                        <asp:LinkButton ID="lnkFrontImg" runat="server" Text="View" ForeColor="Blue" CommandArgument="Front"
                                                            OnClick="lnkImg_OnClick"></asp:LinkButton>
                                                    </ItemTemplate>
                                                    <HeaderStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="True" />
                                                    <ItemStyle Width="80px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="ID Back" UniqueName="IDBack">
                                                    <ItemTemplate>
                                                        <asp:LinkButton ID="lnkBackImg" runat="server" Text="View" ForeColor="Blue" CommandArgument="Back"
                                                            OnClick="lnkImg_OnClick"></asp:LinkButton>
                                                    </ItemTemplate>
                                                    <HeaderStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                                        Wrap="True" />
                                                    <ItemStyle Width="80px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PAYER_ID" FilterControlAltText="Filter PAYER_ID column"
                                                    HeaderText="Payer ID" SortExpression="PAYER_ID" UniqueName="PAYER_ID">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditPayer" runat="server" Text='<%# Bind("PAYER_ID") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPayerId" runat="server" SkinID="NoBold" Text='<%# Bind("PAYER_ID") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ADDRESS_1" FilterControlAltText="Filter ADDRESS_1 column"
                                                    HeaderText="Address 1" SortExpression="ADDRESS_1" UniqueName="ADDRESS_1">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditAddr1" runat="server" Text='<%# Bind("ADDRESS_1") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblAddr1" SkinID="NoBold" runat="server" Text='<%#IIF(Eval("INS_CAR_ID")  Is Nothing AND Eval("PM_INS_CAR_ID") Is Nothing ,Eval("ADDRESS_1"),IIF(Eval("PM_INS_CAR_ID") Is Nothing , Eval("INSURANCE_CARRIERS.ADDRESS_1"), Eval("PM_INSURANCE_CARRIERS.ADDRESS_1")))%>'>
></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="200px" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="200px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ADDRESS_2" FilterControlAltText="Filter ADDRESS_2 column"
                                                    HeaderText="Address 2" SortExpression="ADDRESS_2" UniqueName="ADDRESS_2">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditAddress2" runat="server" Text='<%# Bind("ADDRESS_2") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblAddress2" SkinID="NoBold" runat="server" Text='<%#IIF(Eval("INS_CAR_ID")  Is Nothing AND Eval("PM_INS_CAR_ID") Is Nothing ,Eval("ADDRESS_2"),IIF(Eval("PM_INS_CAR_ID") Is Nothing , Eval("INSURANCE_CARRIERS.ADDRESS_2"), Eval("PM_INSURANCE_CARRIERS.ADDRESS_2")))%>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="200px" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="200px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                                                    HeaderText="City" SortExpression="CITY" UniqueName="CITY">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditCITY" runat="server" Text='<%# Bind("CITY") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblCITY" SkinID="NoBold" runat="server" Text='<%#IIF(Eval("INS_CAR_ID")  Is Nothing AND Eval("PM_INS_CAR_ID") Is Nothing ,Eval("CITY"),IIF(Eval("PM_INS_CAR_ID") Is Nothing , Eval("INSURANCE_CARRIERS.CITY"), Eval("PM_INSURANCE_CARRIERS.CITY")))%>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="STATE" FilterControlAltText="Filter STATE column"
                                                    HeaderText="State" SortExpression="STATE" UniqueName="STATE">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditState" runat="server" Text='<%# Bind("STATE") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblSTATE" SkinID="NoBold" runat="server" Text='<%#IIF(Eval("INS_CAR_ID")  Is Nothing AND Eval("PM_INS_CAR_ID") Is Nothing ,Eval("STATE"),IIF(Eval("PM_INS_CAR_ID") Is Nothing , Eval("INSURANCE_CARRIERS.STATE"), Eval("PM_INSURANCE_CARRIERS.ADDR_STATE")))%>'>
                                                        </asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                                                    HeaderText="Zip" SortExpression="ZIP" UniqueName="ZIP">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditZip" runat="server" Text='<%# Bind("ZIP") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblZIP" SkinID="NoBold" runat="server" Text='<%#IIF(Eval("INS_CAR_ID")  Is Nothing AND Eval("PM_INS_CAR_ID") Is Nothing ,Eval("ZIP"),IIF(Eval("PM_INS_CAR_ID") Is Nothing , Eval("INSURANCE_CARRIERS.ZIP"), Eval("PM_INSURANCE_CARRIERS.ZIP")))%>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="AMD_EXT_CAR_LOOK_ID" FilterControlAltText="Filter AMD_EXT_CAR_LOOK_ID  column"
                                                    HeaderText="External Car ID" SortExpression="AMD_EXT_CAR_LOOK_ID" UniqueName="AMD_EXT_CAR_LOOK_ID">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditExtCar" runat="server" Text='<%# Bind("AMD_EXT_CAR_LOOK_ID") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblExtCar" SkinID="NoBold" runat="server" Text='<%# Bind("AMD_EXT_CAR_LOOK_ID") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="120px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="INSURANCE_CATEGORY" FilterControlAltText="Filter INSURANCE_CATEGORY column"
                                                    HeaderText="Priority" SortExpression="INSURANCE_CATEGORY" UniqueName="INSURANCE_CATEGORY">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblInsuranceCategory" runat="server" Text='<%# Bind("INSURANCE_CATEGORY") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblInsCategory" runat="server" SkinID="NoBold" Text='<%# Bind("INSURANCE_CATEGORY") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="POLICY_NUMBER" FilterControlAltText="Filter POLICY_NUMBER column"
                                                    HeaderText="Policy Number" SortExpression="POLICY_NUMBER" UniqueName="POLICY_NUMBER">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditPolicyNumber" runat="server" Text='<%# Bind("POLICY_NUMBER") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPolicyNumber" runat="server" SkinID="NoBold" Text='<%# Bind("POLICY_NUMBER") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PRIMARY_EMPLOYER" FilterControlAltText="Filter PRIMARY_EMPLOYER column"
                                                    HeaderText="Employer" SortExpression="PRIMARY_EMPLOYER" UniqueName="PRIMARY_EMPLOYER">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditPrimaryEmployer" runat="server" Text='<%# Bind("PRIMARY_EMPLOYER") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPrimaryEmployer" runat="server" SkinID="NoBold" Text='<%# Bind("PRIMARY_EMPLOYER") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="GROUP_NUMBER" FilterControlAltText="Filter GROUP_NUMBER column"
                                                    HeaderText="Group Num" SortExpression="GROUP_NUMBER" UniqueName="GROUP_NUMBER">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditGroupNumber" runat="server" Text='<%# Bind("GROUP_NUMBER") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblGroupNumber" runat="server" SkinID="NoBold" Text='<%# Bind("GROUP_NUMBER") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                                    FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Effective Date"
                                                    SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditEffectivedate" runat="server" Text='<%# Bind("EFFECTIVE_DATE") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblEffectivedate" runat="server" SkinID="NoBold" Text='<%# Bind("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                    <ItemStyle Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="EXPIRATION_DATE" DataType="System.DateTime"
                                                    FilterControlAltText="Filter EXPIRATION_DATE column" HeaderText="Expiration Date"
                                                    SortExpression="EXPIRATION_DATE" UniqueName="EXPIRATION_DATE">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditExpirationdate" runat="server" Text='<%# Bind("EXPIRATION_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblExpirationDate" runat="server" SkinID="NoBold" Text='<%# Bind("EXPIRATION_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                    <ItemStyle Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="COUNSELING_CARRIER_FLAG" FilterControlAltText="Filter COUNSELING_CARRIER_FLAG column"
                                                    HeaderText="Counseling Carrier?" SortExpression="COUNSELING_CARRIER_FLAG" UniqueName="COUNSELING_CARRIER_FLAG">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditCounselingcarrier" runat="server" Text='<%# Bind("COUNSELING_CARRIER_FLAG") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="chkCounselingCarrier" runat="server" Checked='<%# IF(Eval("COUNSELING_CARRIER_FLAG") Is DBNull.Value, "False", IIF(Eval("COUNSELING_CARRIER_FLAG") = "Y", "True", "False")) %>'
                                                            Enabled="false" />
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PRE_AUTH_REQ_FLAG" FilterControlAltText="Filter PRE_AUTH_REQ_FLAG column"
                                                    HeaderText="Pre Auth Required?" SortExpression="PRE_AUTH_REQ_FLAG" UniqueName="PRE_AUTH_REQ_FLAG">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditPreAuthReq" runat="server" Text='<%# Bind("PRE_AUTH_REQ_FLAG") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="chkPreAuth" runat="server" Checked='<%# IF(Eval("PRE_AUTH_REQ_FLAG") Is DBNull.Value, "False", IIF(Eval("PRE_AUTH_REQ_FLAG") = "Y", "True", "False")) %>'
                                                            Enabled="false" />
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="REFERRAL_REQ_FLAG" FilterControlAltText="Filter REFERRAL_REQ_FLAG column"
                                                    HeaderText="Referral Required?" SortExpression="REFERRAL_REQ_FLAG" UniqueName="REFERRAL_REQ_FLAG">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblReferalRequired" runat="server" Text='<%# Bind("REFERRAL_REQ_FLAG") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="chkReferalReq" runat="server" Checked='<%# IF(Eval("REFERRAL_REQ_FLAG") Is DBNull.Value, "False", IIF(Eval("REFERRAL_REQ_FLAG") = "Y", "True", "False")) %>'
                                                            Enabled="false" />
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ONSET_DATE_FLAG" FilterControlAltText="Filter ONSET_DATE_FLAG column"
                                                    HeaderText="Send Onset Date?" SortExpression="ONSET_DATE_FLAG" UniqueName="ONSET_DATE_FLAG">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblSendOnsetDate" runat="server" Text='<%# Bind("ONSET_DATE_FLAG") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="chkSendOnset" runat="server" Checked='<%# If(Eval("ONSET_DATE_FLAG") Is DBNull.Value, "False", IIf(Eval("ONSET_DATE_FLAG") = "Y", "True", "False")) %>'
                                                            Enabled="false" />
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="CARRIER_PHONE" FilterControlAltText="Filter CARRIER_PHONE column"
                                                    HeaderText="Benefit Phone Number" SortExpression="CARRIER_PHONE" UniqueName="CARRIER_PHONE">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditBenefitPhoneno" runat="server" Text='<%# Bind("CARRIER_PHONE") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblBenefitPhone" runat="server" SkinID="NoBold" Text='<%# Bind("CARRIER_PHONE") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="STATUS_PHONE" FilterControlAltText="Filter STATUS_PHONE column"
                                                    HeaderText="Status Phone Number" SortExpression="STATUS_PHONE" UniqueName="GROUP_NUMBER">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditStatusPhone" runat="server" Text='<%# Bind("STATUS_PHONE") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblStatusPhoneno" runat="server" SkinID="NoBold" Text='<%# Bind("STATUS_PHONE") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PRE_AUTH_PHONE" FilterControlAltText="Filter PRE_AUTH_PHONE column"
                                                    HeaderText="Pre Auth Phone Number" SortExpression="PRE_AUTH_PHONE" UniqueName="PRE_AUTH_PHONE">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditPreAuthPhone" runat="server" Text='<%# Bind("PRE_AUTH_PHONE") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPreAuthNo" runat="server" SkinID="NoBold" Text='<%# Bind("PRE_AUTH_PHONE") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PRIMARY_GENDER" FilterControlAltText="Filter PRIMARY_GENDER column"
                                                    HeaderText="Primary Gender" SortExpression="PRIMARY_GENDER" UniqueName="PRIMARY_GENDER">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditPrimaryGender" runat="server" Text='<%#  IF(Eval("PRIMARY_GENDER")  Is DBNull.Value, "", IIF(Eval("PRIMARY_GENDER") = "M", "Male", "Female")) %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPrimaryGender" runat="server" SkinID="NoBold" Text='<%#  IF(Eval("PRIMARY_GENDER") ="", "", IIF(Eval("PRIMARY_GENDER") = "M", "Male", "Female")) %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="100px" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PRIMARY_BIRTH_DATE" DataType="System.DateTime"
                                                    FilterControlAltText="Filter PRIMARY_BIRTH_DATE column" HeaderText="Primary DOB"
                                                    SortExpression="PRIMARY_BIRTH_DATE" UniqueName="PRIMARY_BIRTH_DATE">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditPrimBirthdate" runat="server" Text='<%# Bind("PRIMARY_BIRTH_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPrimaryBirthdate" runat="server" SkinID="NoBold" Text='<%# Bind("PRIMARY_BIRTH_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                    <ItemStyle Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PRIMARY_ADDRESS_1" FilterControlAltText="Filter PRIMARY_ADDRESS_1 column"
                                                    HeaderText="Primary Address 1" SortExpression="PRIMARY_ADDRESS_1" UniqueName="PRIMARY_ADDRESS_1">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditPrimaryAddress1" runat="server" Text='<%# Bind("PRIMARY_ADDRESS_1") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPrimaryAddress1" runat="server" SkinID="NoBold" Text='<%# Bind("PRIMARY_ADDRESS_1") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="200px" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="200px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PRIMARY_ADDRESS_2" FilterControlAltText="Filter PRIMARY_ADDRESS_2 column"
                                                    HeaderText="Primary Address 2" SortExpression="PRIMARY_ADDRESS_2" UniqueName="PRIMARY_ADDRESS_2">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditPrimaryAdd2" runat="server" Text='<%# Bind("PRIMARY_ADDRESS_2") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPrimaryAddress2" runat="server" SkinID="NoBold" Text='<%# Bind("PRIMARY_ADDRESS_2") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="200px" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="200px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PRIMARY_CITY" FilterControlAltText="Filter PRIMARY_CITY column"
                                                    HeaderText="Primary City" SortExpression="PRIMARY_CITY" UniqueName="PRIMARY_CITY">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditPrimaryCity" runat="server" Text='<%# Bind("PRIMARY_CITY") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPrimaryCity" runat="server" SkinID="NoBold" Text='<%# Bind("PRIMARY_CITY") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PRIMARY_STATE" FilterControlAltText="Filter PRIMARY_STATE column"
                                                    HeaderText="Primary State" SortExpression="PRIMARY_STATE" UniqueName="PRIMARY_STATE">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditPrimaryState" runat="server" Text='<%# Bind("PRIMARY_STATE") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPrimaryState" runat="server" SkinID="NoBold" Text='<%# Bind("PRIMARY_STATE") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PRIMARY_ZIP" FilterControlAltText="Filter PRIMARY_ZIP column"
                                                    HeaderText="Primary Zip" SortExpression="PRIMARY_ZIP" UniqueName="PRIMARY_ZIP">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditPrimaryZip" runat="server" Text='<%# Bind("PRIMARY_ZIP") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPrimaryZip" runat="server" SkinID="NoBold" Text='<%# Bind("PRIMARY_ZIP") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PRIMARY_SSN_ID" FilterControlAltText="Filter PRIMARY_SSN_ID column"
                                                    HeaderText="Primary SSN Id" SortExpression="PRIMARY_SSN_ID" UniqueName="PRIMARY_SSN_ID">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditPrimarySSNID" runat="server" Text='<%# Bind("PRIMARY_SSN_ID") %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPrimarySSNID" runat="server" SkinID="NoBold" Text='<%# Bind("PRIMARY_SSN_ID") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="DELETE_FLAG" FilterControlAltText="Filter DELETE_FLAG column"
                                                    HeaderText="Deleted?" SortExpression="DELETE_FLAG" UniqueName="DELETE_FLAG">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditDelFlag" runat="server" Text='<%#  IF(Eval("DELETE_FLAG") Is DBNull.Value, "No", IIF(Eval("DELETE_FLAG") = "Y", "Yes", "No")) %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblDelete" runat="server" SkinID="NoBold" Text='<%#  IF(Eval("DELETE_FLAG") Is DBNull.Value, "No", IIF(Eval("DELETE_FLAG") = "Y", "Yes", "No")) %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="80px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="Recognized_By_Carrier" FilterControlAltText="Filter Recognized_By_Carrier column"
                                                    HeaderText="Recognized By Carrier" SortExpression="Recognized_By_Carrier" UniqueName="Recognized_By_Carrier">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblRecognizedByCarrier" runat="server" Text='<%#  IF(Eval("Recognized_By_Carrier") = "I", "Invalid",  IIF(Eval("Recognized_By_Carrier") = "Y", "Yes", "No")) %>'></asp:Label>
                                                    </EditItemTemplate>
                                                    <InsertItemTemplate>
                                                        <asp:Label ID="lblRecognizedByCarrier" runat="server"></asp:Label>
                                                    </InsertItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblRecognizedByCarrier" runat="server" SkinID="NoBold" Text='<%#   IF(Eval("Recognized_By_Carrier") = "I", "Invalid",  IIF(Eval("Recognized_By_Carrier") = "Y", "Yes", "No")) %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                        Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                    ConfirmTextFields="INSURANCE_CARRIER" ConfirmTextFormatString="Are you sure you want to delete this Insurance Details  - {0}? "
                                                    UniqueName="DeleteColumn">
                                                    <ItemStyle Width="50px" HorizontalAlign="Center" CssClass="MyImageButton" VerticalAlign="Top"
                                                        Wrap="false" />
                                                    <HeaderStyle Width="50px" Wrap="false" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                            <EditFormSettings>
                                                <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                                </EditColumn>
                                            </EditFormSettings>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </td>
                    </tr>
                    <tr>
                        <td align="right">
                            <asp:LinkButton ID="lnkCarrierInfo" runat="server" OnClientClick="return lnkCarrierInfo(this)"
                                Font-Bold="true" Text="Carrier Info Displayed to Client" Style="vertical-align: top;"></asp:LinkButton>
                            <asp:ImageButton ID="imgRespHist" Width="30px" Height="25px" runat="server" TabIndex="16"
                                ImageUrl="~/Picture/History.jpg" OnClientClick="return imgInsInfoRespHist_OnClientClick(this);"
                                ToolTip="VOI History" />
                            <telerik:RadButton ID="rbImages" Width="120px" runat="server" ToolTip="Images" Text="Images"
                                OnClientClicked="rbImages_OnClientClicked" AutoPostBack="false" Style="text-align: center;">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
                <asp:EntityDataSource ID="EDSInsurancedetails" runat="server" DefaultContainerName="InsuranceInfoEntities"
                    Include="INSURANCE_CARRIERS,PM_INSURANCE_CARRIERS" EnableFlattening="False" EntitySetName="STUDENT_INSURANCE_INFO"
                    OrderBy="it.DELETE_FLAG ASC">
                    <WhereParameters>
                    </WhereParameters>
                </asp:EntityDataSource>
                <asp:SqlDataSource ID="sdsReasonCodes" runat="server" ProviderName="System.Data.OracleClient"
                    SelectCommand="SELECT 
                                                                      sr.selfpay_rea_id
                                                                    , sr.Reason_code
                                                                    , sr.Reason
                                                               FROM 
                                                                    selfpay_reasons sr
                                                               ORDER BY 
                                                                    sr.Reason_code"></asp:SqlDataSource>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadDataForm ID="rdfUpdatePayer" runat="server" datasourcecount="0" DataSourceID="EDSUpdatePayerID"
                    resolvedrendermode="Classic" DataKeyNames="STU_INS_INFO_ID,AMD_EXT_CAR_LOOK_ID,INS_CAR_ID,PM_INS_CAR_ID">
                    <ValidationSettings ValidationGroup="vgUpdatePayerid" />
                    <ItemTemplate>
                    </ItemTemplate>
                    <EditItemTemplate>
                        <table>
                            <tr>
                                <td>
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <fieldset>
                                                    <legend>
                                                        <asp:Label ID="lblCarrierInfo" Text="[ Carrier Info ]" runat="server"></asp:Label>
                                                    </legend>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblEditCarrier" runat="server" Text="Carrier"></asp:Label>
                                                            </td>
                                                            <td style="width: 250px">
                                                                <telerik:RadTextBox ID="rtbInsurance" AutoPostBack="false" ReadOnly="true" MaxLength="60"
                                                                    Text='<%#IIF(Eval("INS_CAR_ID")  Is Nothing AND Eval("PM_INS_CAR_ID") Is Nothing, Eval("INSURANCE_CARRIER"),IIF(Eval("PM_INS_CAR_ID") Is Nothing , Eval("INSURANCE_CARRIERS.CARRIER_NAME"), Eval("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC")))%>'
                                                                    TabIndex="100" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    SkinID="NoBold" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    Width="225px">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblEditAddress1" runat="server" Text="Address1"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px">
                                                                <telerik:RadTextBox ID="rtbAddress1" AutoPostBack="false" ReadOnly="true" onKeyDown="PreventBackSpaceTemp(this, event);"
                                                                    SkinID="NoBold" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server"
                                                                    TabIndex="101" Style="text-transform: uppercase;" Text='<%#IIF(Eval("INS_CAR_ID")  Is Nothing AND Eval("PM_INS_CAR_ID") Is Nothing ,Eval("ADDRESS_1"),IIF(Eval("PM_INS_CAR_ID") Is Nothing , Eval("INSURANCE_CARRIERS.ADDRESS_1"), Eval("PM_INSURANCE_CARRIERS.ADDRESS_1")))%>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblEditAddress2" runat="server" Text="Address2"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbAddress2" ReadOnly="true" SkinID="NoBold" onKeyDown="PreventBackSpaceTemp(this, event);"
                                                                    Style="text-transform: uppercase;" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    TabIndex="102" runat="server" Text='<%#IIF(Eval("INS_CAR_ID")  Is Nothing AND Eval("PM_INS_CAR_ID") Is Nothing ,Eval("ADDRESS_2"),IIF(Eval("PM_INS_CAR_ID") Is Nothing , Eval("INSURANCE_CARRIERS.ADDRESS_2"), Eval("PM_INSURANCE_CARRIERS.ADDRESS_2")))%>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblEditCity" runat="server" Text="City"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEmptyCity" ReadOnly="true" SkinID="NoBold" onKeyDown="PreventBackSpaceTemp(this, event);"
                                                                    Style="text-transform: uppercase;" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    TabIndex="103" runat="server" Text='<%#IIF(Eval("INS_CAR_ID")  Is Nothing AND Eval("PM_INS_CAR_ID") Is Nothing ,Eval("CITY"),IIF(Eval("PM_INS_CAR_ID") Is Nothing , Eval("INSURANCE_CARRIERS.CITY"), Eval("PM_INSURANCE_CARRIERS.CITY")))%>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblEditState" runat="server" Text="State"> </asp:Label>
                                                            </td>
                                                            <td style="width: 205px">
                                                                <telerik:RadComboBox ID="rcbState" runat="server" DataSourceID="sdsInsCarrierState"
                                                                    DataValueField="state" OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true"
                                                                    DataTextField="state" Enabled="false" MarkFirstMatch="true" EmptyMessage="select"
                                                                    DropDownWidth="300px" Width="100px" TabIndex="104">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 100px">
                                                                                    <asp:Label ID="lbleditInsuranceStateCode" runat="server" Text="Code"></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top" style="width: 300px">
                                                                                    <asp:Label ID="lblEditInsuranceStateName" runat="server" Text="Name"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 100px">
                                                                                    <asp:Label ID="lblEditInsuranceStateCode" runat="server" SkinID="NoBold" Text='<%#Eval("state")%>'></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top" style="width: 300px">
                                                                                    <asp:Label ID="lblEditInsuranceStateName" runat="server" SkinID="NoBold" Text='<%#Eval("state_name")%>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblEditZip" runat="server" Text="Zip"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbZip" ReadOnly="true" onKeyDown="PreventBackSpaceTemp(this, event);"
                                                                    TabIndex="105" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    MaxLength="10" runat="server" SkinID="NoBold" Text='<%#IIf(Eval("INS_CAR_ID") Is Nothing And Eval("PM_INS_CAR_ID") Is Nothing, Eval("ZIP"), IIf(Eval("PM_INS_CAR_ID") Is Nothing, Eval("INSURANCE_CARRIERS.ZIP"), Eval("PM_INSURANCE_CARRIERS.ZIP")))%>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr id="trEditPayerid" runat="server">
                                                            <td width="110px">
                                                                <asp:Label ID="lblExtCarID" runat="server" Text="External Car ID"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbExtCarID" runat="server" Style="text-transform: uppercase;"
                                                                    ReadOnly="true" onKeyDown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    TabIndex="106" MaxLength="20" Text='<%# Bind("AMD_EXT_CAR_LOOK_ID") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td id="tdEditPayer" runat="server">
                                                                <asp:Label ID="lblEditPayerID" runat="server" Text="Payer Id"> </asp:Label>
                                                            </td>
                                                            <td id="tdEditpayerid" runat="server">
                                                                <telerik:RadTextBox ID="rtbPayerID" runat="server" Style="text-transform: uppercase;"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="107" MaxLength="20" Text='<%# Bind("PAYER_ID") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <fieldset>
                                                    <legend>
                                                        <asp:Label ID="lblPolicyInfo" Text="[ Policy Info ]" runat="server"></asp:Label>
                                                    </legend>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblEmployer" runat="server" Text="Employer"> </asp:Label>
                                                            </td>
                                                            <td style="width: 250px">
                                                                <telerik:RadTextBox ID="rtbEmployer" runat="server" Style="text-transform: uppercase;"
                                                                    TabIndex="108" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" Text='<%# Bind("PRIMARY_EMPLOYER") %>'
                                                                    Width="200px">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td style="width: 110px">
                                                                <asp:Label ID="lblPriority" runat="server" Text="Priority"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px">
                                                                <telerik:RadComboBox ID="rcbInsCategory" MaxLength="10" SelectedValue='<%# Bind("INSURANCE_CATEGORY") %>'
                                                                    TabIndex="109" runat="server" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="" Value="" />
                                                                        <telerik:RadComboBoxItem Text="PRIMARY" Value="PRIMARY" />
                                                                        <telerik:RadComboBoxItem Text="SECONDARY" Value="SECONDARY" />
                                                                        <telerik:RadComboBoxItem Text="TERTIARY" Value="TERTIARY" />
                                                                        <telerik:RadComboBoxItem Text="QUARTENARY" Value="QUARTENARY" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblReqIns" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvInsCategory" runat="server" ControlToValidate="rcbInsCategory"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Priority" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblPolicy" runat="server" Text="Policy"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px">
                                                                <telerik:RadTextBox ID="rtbPolicy" Style="text-transform: uppercase;" runat="server"
                                                                    TabIndex="110" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="30" Text='<%# Bind("POLICY_NUMBER") %>'>
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqPolicy" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvEditPolicy" runat="server" ControlToValidate="rtbPolicy"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Policy Number" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbGroup" Style="text-transform: uppercase;" runat="server"
                                                                    TabIndex="111" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="30" Text='<%# Bind("GROUP_NUMBER") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td></td>
                                                            <td>
                                                                <div class="chkbox">
                                                                    <asp:CheckBox ID="chkEditCounsCarrier" Text="Counseling Carrier?" Checked='<%# IF(Eval("COUNSELING_CARRIER_FLAG") Is DBNull.Value, "False", IIF(Eval("COUNSELING_CARRIER_FLAG") = "Y", "True", "False")) %>'
                                                                        runat="server" TabIndex="112" />
                                                                </div>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadDatePicker ID="rdpEffDate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                                    Width="110px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'>
                                                                    <DateInput ID="dieffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        TabIndex="113" ClientEvents-OnKeyPress="RestrictEnterKey" LabelWidth="40%">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblReqEditEffdate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvEditEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Effective Date"
                                                                    ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblExpiration" runat="server" Text="Exp Date"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadDatePicker ID="rdpExpiration" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                                    Width="110px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("EXPIRATION_DATE","{0:MM-dd-yyyy}") %>'>
                                                                    <DateInput ID="DIExpiration" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        TabIndex="114" ClientEvents-OnKeyPress="RestrictEnterKey" LabelWidth="40%">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                </br>
                                                                <asp:CompareValidator ID="cmpEditExp" runat="server" ControlToValidate="rdpExpiration"
                                                                    ForeColor="Red" ControlToCompare="rdpEffDate" ValidationGroup="vgUpdatePayerid"
                                                                    Display="Dynamic" ErrorMessage="Exp date should be greater than Eff date" Operator="GreaterThanEqual"></asp:CompareValidator>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td></td>
                                                            <td>
                                                                <div class="chkbox">
                                                                    <asp:CheckBox ID="chkAuth" Text="Pre Auth Required?" runat="server" Checked='<%# IF(Eval("PRE_AUTH_REQ_FLAG") Is DBNull.Value, "False", IIF(Eval("PRE_AUTH_REQ_FLAG") = "Y", "True", "False")) %>'
                                                                        TabIndex="115" />
                                                                </div>
                                                            </td>
                                                            <td colspan="2" style="padding: left=2px">
                                                                <div class="chkbox">
                                                                    <asp:CheckBox ID="chkReff" Text="Referral Required?" runat="server" TabIndex="116"
                                                                        Checked='<%# IF(Eval("REFERRAL_REQ_FLAG") Is DBNull.Value, "False", IIF(Eval("REFERRAL_REQ_FLAG") = "Y", "True", "False")) %>' />
                                                                </div>
                                                            </td>
                                                            <td colspan="2">
                                                                <div class="chkbox">
                                                                    <asp:CheckBox ID="chkSendOnsetDate" Text="Send Onset Date?" runat="server" Checked='<%# If(Eval("ONSET_DATE_FLAG") Is DBNull.Value, "False", IIf(Eval("ONSET_DATE_FLAG") = "Y", "True", "False")) %>'
                                                                        TabIndex="117" />
                                                                </div>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <fieldset>
                                                    <legend>
                                                        <asp:Label ID="lblPhone" Text="[ Phone Number ]" runat="server"></asp:Label>
                                                    </legend>
                                                    <table>
                                                        <tr>
                                                            <td width="110px">
                                                                <asp:Label ID="lblCarrPhone" runat="server" Text="Benefit">
                                                                </asp:Label>
                                                            </td>
                                                            <td width="250px">
                                                                <telerik:RadTextBox ID="rtbCarrPhone" Width="160px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    TabIndex="117" runat="server" Text='<%# Bind("CARRIER_PHONE") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="100px">
                                                                <asp:Label ID="lblStatusPhone" runat="server" Text="Status">
                                                                </asp:Label>
                                                            </td>
                                                            <td width="200px">
                                                                <telerik:RadTextBox ID="rtbStatusPhone" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    TabIndex="118" Width="160px" Text='<%# Bind("STATUS_PHONE")%>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="100px">
                                                                <asp:Label ID="lblAuthNo" runat="server" Text="Pre Auth">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbAuthorization" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    TabIndex="119" Width="160px" Text='<%# Bind("PRE_AUTH_PHONE") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <fieldset>
                                                    <legend>
                                                        <asp:Label ID="lblSubscriber" Text="[ Subscriber Info ]" runat="server"></asp:Label>
                                                    </legend>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 130px">
                                                                <asp:Label ID="lblStuRel" runat="server" Text="Stu Relation to Insured"> </asp:Label>
                                                            </td>
                                                            <td style="width: 280px">
                                                                <telerik:RadComboBox ID="rcbEditRel" runat="server" SkinID="NoBold" TabIndex="120"
                                                                    SelectedValue='<%# Bind("STU_RELATIONSHIP_TO_INSURED") %>' OnClientKeyPressing="OnClientKeyPressing"
                                                                    Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                                    OnClientSelectedIndexChanged="rcbEditRel_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="" Value="" />
                                                                        <telerik:RadComboBoxItem Text="SELF" Value="SELF" />
                                                                        <telerik:RadComboBoxItem Text="SPOUSE" Value="SPOUSE" />
                                                                        <telerik:RadComboBoxItem Text="CHILD" Value="CHILD" />
                                                                        <telerik:RadComboBoxItem Text="OTHER" Value="OTHER" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblReqStuRel" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvEditStuRelIns" runat="server" ControlToValidate="rcbEditRel"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Stu rel to Ins"
                                                                    ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td style="width: 120px">
                                                                <asp:Label ID="lblFirstName" runat="server" Text="FirstName"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px">
                                                                <telerik:RadTextBox ID="rtbEditInsFirstName" Style="text-transform: uppercase;" MaxLength="60"
                                                                    TabIndex="121" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("PRIMARY_INSURED_FIRST_NAME") %>'
                                                                    runat="server" SkinID="NoBold">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqFrst" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvSubsFirstName" runat="server" ControlToValidate="rtbEditInsFirstName"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter First Name" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblLastName" runat="server" Text="LastName"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px">
                                                                <telerik:RadTextBox ID="rtbEditLastName" Style="text-transform: uppercase;" MaxLength="60"
                                                                    TabIndex="122" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("PRIMARY_INSURED_NAME") %>'
                                                                    SkinID="NoBold">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblRequlast" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvSubsLastName" runat="server" ControlToValidate="rtbEditLastName"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Last Name" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td style="width: 110px">
                                                                <asp:Label ID="lblID" runat="server" Text="SSN"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEditssn" runat="server" Style="text-transform: uppercase;"
                                                                    TabIndex="123" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" Width="170px"
                                                                    SkinID="NoBold" Text='<%# Bind("PRIMARY_SSN_ID") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblEditGender" runat="server" Text="Gender"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadComboBox ID="rcbEditGender" runat="server" Width="90px" TabIndex="124"
                                                                    HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select"
                                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# Bind("PRIMARY_GENDER") %>'>
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="Male" Value="M" />
                                                                        <telerik:RadComboBoxItem Text="Female" Value="F" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblEditGenderStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvEditGender" runat="server" ControlToValidate="rcbEditGender"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Gender" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblDOB" runat="server" Text="DOB"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadDatePicker ID="rdpEditPrimaryDOB" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                                    Width="110px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("PRIMARY_BIRTH_DATE", "{0:MM-dd-yyyy}") %>'>
                                                                    <DateInput ID="DateInput1" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        TabIndex="125" ClientEvents-OnKeyPress="RestrictEnterKey" LabelWidth="40%">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblSubAdd1" runat="server" Text="Address 1"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEditAdd1" Style="text-transform: uppercase;" SkinID="NoBold"
                                                                    TabIndex="126" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" runat="server"
                                                                    Text='<%# Bind("PRIMARY_ADDRESS_1") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblSubAdd2" runat="server" Text="Address 2"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEditAdd2" Style="text-transform: uppercase;" Width="170px"
                                                                    TabIndex="127" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" MaxLength="60"
                                                                    SkinID="NoBold" Text='<%# Bind("PRIMARY_ADDRESS_2") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblSubCity" runat="server" Text="City"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEditPrimCity" Style="text-transform: uppercase;" runat="server"
                                                                    TabIndex="128" ClientEvents-OnKeyPress="StateRestrictEnterKey" MaxLength="40"
                                                                    SkinID="NoBold" Text='<%# Bind("PRIMARY_CITY") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td style="width: 110px">
                                                                <asp:Label ID="lblSubState" runat="server" Text="State"> </asp:Label>
                                                            </td>
                                                            <td style="width: 175px">
                                                                <telerik:RadComboBox ID="rcbEditPrimState" runat="server" DataSourceID="sdsInsState"
                                                                    DataValueField="payroll_state_id" OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true"
                                                                    DataTextField="primary_state" MarkFirstMatch="true" TabIndex="129" EmptyMessage="select"
                                                                    DropDownWidth="300px" Width="100px" OnClientDropDownClosed="rcbEditPrimState_OnClientDropDownClosed">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 100px">
                                                                                    <asp:Label ID="lblEditSubStateCode" runat="server" Text="State Code"></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top" style="width: 300px">
                                                                                    <asp:Label ID="lblEditSubStateName" runat="server" Text="State Name"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 100px">
                                                                                    <asp:Label ID="lblEditSubStateCode" runat="server" SkinID="NoBold" Text='<%#Eval("primary_state")%>'></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top" style="width: 300px">
                                                                                    <asp:Label ID="lblEditSubStateName" runat="server" SkinID="NoBold" Text='<%#Eval("state_name")%>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblEditZIPcode" runat="server" Text="Zip"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEditZip" Style="text-transform: uppercase;" runat="server"
                                                                    TabIndex="130" ClientEvents-OnKeyPress="ZipRestrictEnterKey" MaxLength="10" Width="90px"
                                                                    SkinID="NoBold" Text='<%# Bind("PRIMARY_ZIP") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td valign="middle" width="110px">
                                                                <asp:Label ID="lblAttachEditInsFrontImage" runat="server" Text="Insurance ID Front"></asp:Label>
                                                            </td>
                                                            <td id="tdImgFront" valign="middle" runat="server" style="display: none;">
                                                                <telerik:RadTextBox ID="rtbInsFrontDesc" runat="server" MaxLength="60">
                                                                </telerik:RadTextBox>
                                                                <asp:HiddenField ID="hfFrontImgType" runat="server" />
                                                                <asp:HiddenField ID="hfFrontFileName" runat="server" />
                                                                <asp:HiddenField ID="hfFrontAttID" runat="server" />
                                                                <asp:ImageButton ID="imgbtnFrontCancel" ImageUrl="~/Picture/cancel.GIF" ToolTip="Cancel"
                                                                    Style="vertical-align: middle" runat="server" OnClientClick="return imgbtnFrontCancel_OnClientClick(this);" />
                                                            </td>
                                                            <td id="tdFrontAsync" runat="server" valign="bottom">
                                                                <div align="left" id="divUpload">
                                                                    <span id="spanUpload" style="white-space: nowrap;">
                                                                        <telerik:RadAsyncUpload ID="rauInsFrontImage" runat="server" MaxFileSize="307200"
                                                                            TabIndex="131" MaxFileInputsCount="1" OnClientValidationFailed="InsFrontValidationFailed"
                                                                            Localization-Remove="" OnClientFileUploaded="InsFrontFileUploaded" Width="150px"
                                                                            OnClientFileUploadRemoved="insFrontFileRemoved" Localization-Select="Add Image"
                                                                            Style="background: none;" EnableFileInputSkinning="false" onkeydown="return ChkKeyStroke(event)">
                                                                        </telerik:RadAsyncUpload>
                                                                        <asp:ImageButton ID="imgBtn" runat="server" ImageUrl="~/Picture/Update.gif" OnClientClick="return imgBtn_OnClientClick()"
                                                                            Style="display: none;" ImageAlign="Middle" ToolTip="Save" />
                                                                    </span>
                                                                </div>
                                                            </td>
                                                            <td id="tdDelFront" runat="server" valign="middle" width="100px" style="display: none;">
                                                                <asp:LinkButton ID="lnkDeleteFront" runat="server" Text="Delete Image" TabIndex="132"
                                                                    OnClick="lnkDeleteFront"></asp:LinkButton>
                                                            </td>
                                                            <td valign="middle">
                                                                <asp:LinkButton ID="btnLookUpFront" runat="server" Text="Lookup Image" SkinID="lnktxt"
                                                                    TabIndex="133" OnClientClick="return btnLookUpFront_OnClientClick(this);"></asp:LinkButton>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td valign="middle">
                                                                <asp:Label ID="lblInsEditBackImage" runat="server" Text="Insurance ID Back"></asp:Label>
                                                            </td>
                                                            <td id="tdImgBack" valign="top" runat="server" style="display: none">
                                                                <telerik:RadTextBox ID="rtbInsBackDesc" runat="server" MaxLength="60">
                                                                </telerik:RadTextBox>
                                                                <asp:ImageButton ID="imgbtnBackCancel" ImageUrl="~/Picture/cancel.GIF" ToolTip="Cancel"
                                                                    Style="vertical-align: middle" runat="server" OnClientClick="return imgbtnBackCancel_OnClientClick(this);" />
                                                                <asp:HiddenField ID="hfBackImgType" runat="server" />
                                                                <asp:HiddenField ID="hfBackFileName" runat="server" />
                                                                <asp:HiddenField ID="hfBackAttID" runat="server" />
                                                            </td>
                                                            <td id="tdBackAsync" runat="server" valign="bottom">
                                                                <div align="left" id="div1">
                                                                    <span id="span1" style="white-space: nowrap;">
                                                                        <telerik:RadAsyncUpload ID="rauInsBackImage" runat="server" MaxFileSize="307200"
                                                                            TabIndex="134" MaxFileInputsCount="1" OnClientValidationFailed="InsBackValidationFailed"
                                                                            Localization-Remove="" OnClientFileUploaded="InsBackFileUploaded" Width="90px"
                                                                            OnClientFileUploadRemoved="insBackFileRemoved" Localization-Select="Add Image"
                                                                            Style="background: none;" EnableFileInputSkinning="false" onkeydown="return ChkKeyStroke(event)">
                                                                        </telerik:RadAsyncUpload>
                                                                        <asp:ImageButton ID="ImageButton1" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                            OnClientClick="return imgBtn_OnClientClick()" Style="display: none;" ImageAlign="Middle"
                                                                            ToolTip="Save" />
                                                                    </span>
                                                                </div>
                                                            </td>
                                                            <td id="tdDelBack" runat="server" width="100px" style="display: none;">
                                                                <asp:LinkButton ID="lnkDeleteBack" runat="server" Text="Delete Image" OnClick="lnkDeleteBack"
                                                                    TabIndex="135" SkinID="lnktxt" Visible="false"></asp:LinkButton>
                                                            </td>
                                                            <td valign="middle">
                                                                <asp:LinkButton ID="btnLookUpBack" runat="server" Text="Lookup Image" SkinID="lnktxt"
                                                                    TabIndex="136" OnClientClick="return btnLookUpBack_OnClientClick(this);"></asp:LinkButton>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="230px">
                                                                <asp:Label ID="lblInsFrontUploadErr" runat="server" ForeColor="Red" Font-Bold="true"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsBackUploadErr" runat="server" ForeColor="Red" Font-Bold="true"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="80px">
                                                                <asp:Label ID="lblDeleted" runat="server" Text="Deleted?"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadComboBox ID="rcbDelete" runat="server" Width="50px" TabIndex="137" SelectedValue='<%# Bind("DELETE_FLAG") %>'>
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                            <td width="150px">
                                                                <asp:Label ID="lblRecogFlag" runat="server" Text="Recognized By Carrier?"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblRecogEditFlag" runat="server" SkinID="NoBold" Text='<%#   If(Eval("Recognized_By_Carrier") = "I", "Invalid", IIf(Eval("Recognized_By_Carrier") = "Y", "Yes", "No")) %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td style="width: 40px">
                                                <asp:Label ID="lbleditNotes" runat="server" Text="Notes"> </asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbNotes" runat="server"
                                                    TextMode="MultiLine" Height="50px" Width="1135px" TabIndex="138" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxLength="2000" Text='<%# Bind("NOTES") %>' onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td align="center">
                                    <asp:ImageButton ID="rtbUpdate" CommandName="Update" runat="server" Text="Update"
                                        OnClick="Cancel_Click" TabIndex="138" ToolTip="Update" ImageUrl="~/Picture/Update.gif"
                                        OnClientClick="return Update_Click(this)" ValidationGroup="vgUpdatePayerid"></asp:ImageButton>
                                    <asp:ImageButton ID="rtbDelete" CommandName="Cancel" runat="server" Text="Cancel"
                                        OnClick="Cancel_Click" TabIndex="139" ToolTip="Cancel" ImageUrl="~/Picture/Cancel.gif"></asp:ImageButton>
                                </td>
                            </tr>
                        </table>
                    </EditItemTemplate>
                    <InsertItemTemplate>
                        <table>
                            <tr>
                                <td>
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <fieldset>
                                                    <legend>
                                                        <asp:Label ID="lblCarrierInfo" Text="[ Carrier Info ]" runat="server"></asp:Label>
                                                    </legend>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInsCarrier" runat="server" Text="Carrier"></asp:Label>
                                                            </td>
                                                            <td style="width: 250px">
                                                                <telerik:RadTextBox ID="rtbInsInsurance" Style="text-transform: uppercase;" TabIndex="200"
                                                                    MaxLength="60" Text='<%# Bind("INSURANCE_CARRIER") %>' Width="195px" runat="server"
                                                                    Enabled="false" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblInsImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                &nbsp;
                                                                <asp:ImageButton ID="imgSearchRecord" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                                    ToolTip="Search Carrier Info" OnClientClick="return imgSearchInsurance_OnClientClick(this)"
                                                                    Width="18px" Height="18px" />
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvInsurancecarrier" runat="server" ControlToValidate="rtbInsInsurance"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Carrier" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInstAddress1" runat="server" Text="Address1"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px">
                                                                <telerik:RadTextBox ID="rtbInsAddress1" Style="text-transform: uppercase;" MaxLength="60"
                                                                    TabIndex="201" ClientEvents-OnKeyPress="RestrictEnterKey" Enabled="false" runat="server"
                                                                    Text='<%# Bind("ADDRESS_1") %>'>
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblEditCarAddress1" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvEditCarAddress1" runat="server" ControlToValidate="rtbInsAddress1"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Address1" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInsAddress2" onKeyDown="preventBackspace();" runat="server" Text="Address2"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbInsAddress2" Style="text-transform: uppercase;" MaxLength="40"
                                                                    Enabled="false" TabIndex="202" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server"
                                                                    Text='<%# Bind("ADDRESS_2") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblInsCity" onKeyDown="preventBackspace();" runat="server" Text="City"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbInsCity" Style="text-transform: uppercase;" runat="server"
                                                                    TabIndex="203" MaxLength="40" ClientEvents-OnKeyPress="StateRestrictEnterKey"
                                                                    Enabled="false" Width="150px" Text='<%# Bind("CITY") %>'>
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqInsCity" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvInsCity" runat="server" ControlToValidate="rtbInsCity"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter City" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsState" runat="server" Text="State"> </asp:Label>
                                                            </td>
                                                            <td style="width: 121px">
                                                                <telerik:RadComboBox ID="rcbInsState" runat="server" DataSourceID="sdsInsCarrierState"
                                                                    DataValueField="state" OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true"
                                                                    DataTextField="state" MarkFirstMatch="true" TabIndex="204" DropDownWidth="300px"
                                                                    EmptyMessage="select" SelectedValue='<%# Bind("STATE") %>' Width="100px" Enabled="false">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 100px">
                                                                                    <asp:Label ID="lblInsStateCode" runat="server" Text="Code"></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top" style="width: 300px">
                                                                                    <asp:Label ID="lblInsStateName" runat="server" Text="Name"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 100px">
                                                                                    <asp:Label ID="lblInsStateCode" runat="server" SkinID="NoBold" Text='<%#Eval("state")%>'></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top" style="width: 300px">
                                                                                    <asp:Label ID="lblInsStateName" runat="server" SkinID="NoBold" Text='<%#Eval("state_name")%>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblInsCarState" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                            <asp:RequiredFieldValidator ID="rfvInsState" runat="server" ControlToValidate="rcbInsState"
                                                                                Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter State" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsZip" runat="server" Text="Zip"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbInsZip" Style="text-transform: uppercase;" MaxLength="10"
                                                                    ClientEvents-OnKeyPress="ZipRestrictEnterKey" Width="150px" TabIndex="205" runat="server"
                                                                    Enabled="false" Text='<%# Bind("ZIP") %>'>
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqInsZip" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvInsZip" runat="server" ControlToValidate="rtbInsZip"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Zip" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                        </tr>
                                                        <tr id="trInsPayerID" runat="server">
                                                            <td width="110px">
                                                                <asp:Label ID="lblInsExtCarID" runat="server" Text="External Car ID"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbInsExtCarID" runat="server" Style="text-transform: uppercase;"
                                                                    Width="150px" ReadOnly="true" onKeyDown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="206" MaxLength="20" Text='<%# Bind("AMD_EXT_CAR_LOOK_ID") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td id="tdInsPayerID" runat="server">
                                                                <asp:Label ID="lblInsPayerID" runat="server" Text="Payer Id"> </asp:Label>
                                                            </td>
                                                            <td id="tdInsPayer" runat="server">
                                                                <telerik:RadTextBox ID="rtbInsPayerID" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    TabIndex="207" Style="text-transform: uppercase;" MaxLength="20" Width="200px"
                                                                    runat="server" Text='<%# Bind("PAYER_ID") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <fieldset>
                                                    <legend>
                                                        <asp:Label ID="lblInsPolicyInfo" Text="[ Policy Info ]" runat="server"></asp:Label>
                                                    </legend>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblInsEmployer" runat="server" Text="Employer"> </asp:Label>
                                                            </td>
                                                            <td style="width: 250px">
                                                                <telerik:RadTextBox ID="rtbInsEmployer" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    ReadOnly="false" TabIndex="208" Style="text-transform: uppercase;" MaxLength="60"
                                                                    runat="server" Text='<%# Bind("PRIMARY_EMPLOYER") %>' Width="200px">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td style="width: 110px">
                                                                <asp:Label ID="lblInsPriority" runat="server" Text="Priority"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px">
                                                                <telerik:RadComboBox ID="rcbInsInsCategory" SelectedValue='<%# Bind("INSURANCE_CATEGORY") %>'
                                                                    TabIndex="209" runat="server" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="" Value="" />
                                                                        <telerik:RadComboBoxItem Text="PRIMARY" Value="PRIMARY" />
                                                                        <telerik:RadComboBoxItem Text="SECONDARY" Value="SECONDARY" />
                                                                        <telerik:RadComboBoxItem Text="TERTIARY" Value="TERTIARY" />
                                                                        <telerik:RadComboBoxItem Text="QUARTENARY" Value="QUARTENARY" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblInsReqIns" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvInsPriority" runat="server" Display="Dynamic"
                                                                    ControlToValidate="rcbInsInsCategory" ForeColor="Red" ErrorMessage="Please select Priority"
                                                                    ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInsPolicy" runat="server" Text="Policy"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px">
                                                                <telerik:RadTextBox ID="rtbInsPolicy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    TabIndex="210" Style="text-transform: uppercase;" MaxLength="30" runat="server"
                                                                    Text='<%# Bind("POLICY_NUMBER") %>'>
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqInsPolicy" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvInsPolicy" runat="server" ControlToValidate="rtbInsPolicy"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Policy" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInsGroup" runat="server" Text="Group"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbInsGroup" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="30"
                                                                    TabIndex="211" Style="text-transform: uppercase;" runat="server" Text='<%# Bind("GROUP_NUMBER") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td></td>
                                                            <td>
                                                                <div class="chkbox">
                                                                    <asp:CheckBox ID="chkInsCounsCarrier" Text="Counseling Carrier?" Checked='<%# IF(Eval("COUNSELING_CARRIER_FLAG") Is DBNull.Value, "False", IIF(Eval("COUNSELING_CARRIER_FLAG") = "Y", "True", "False")) %>'
                                                                        runat="server" TabIndex="212" />
                                                                </div>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsEffDate" runat="server" Text="Eff Date"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadDatePicker ID="rdpInsertEffDate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                                    Width="110px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'>
                                                                    <DateInput ID="effDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="213" LabelWidth="40%">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblReqInsEffdate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvInsEffdate" runat="server" ControlToValidate="rdpInsertEffDate"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Eff Date " ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsExpiration" runat="server" Text="Exp Date"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadDatePicker ID="rdpInsExpDate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                                    Width="110px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("EXPIRATION_DATE","{0:MM-dd-yyyy}") %>'>
                                                                    <DateInput ID="dieffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="214" LabelWidth="40%">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                </br>
                                                                <asp:CompareValidator ID="cmpExp" runat="server" ControlToValidate="rdpInsExpDate"
                                                                    Display="Dynamic" ForeColor="Red" ControlToCompare="rdpInsertEffDate" ValidationGroup="vgUpdatePayerid"
                                                                    ErrorMessage="Exp date should be greater than Eff date" Operator="GreaterThanEqual"></asp:CompareValidator>
                                                            </td>
                                                            <tr>
                                                                <td></td>
                                                                <td>
                                                                    <asp:CheckBox ID="chkInsAuth" Text="Pre Auth Required?" runat="server" TabIndex="215"
                                                                        Checked="true" />
                                                                </td>
                                                                <td colspan="2">
                                                                    <asp:CheckBox ID="chkInsReff" Text="Referral Required?" runat="server" TabIndex="216"
                                                                        Checked='<%# IF(Eval("REFERRAL_REQ_FLAG") Is DBNull.Value, "False", IIF(Eval("REFERRAL_REQ_FLAG") = "Y", "True", "False")) %>' />
                                                                </td>
                                                                <td colspan="2">
                                                                    <div class="chkbox">
                                                                        <asp:CheckBox ID="chkInsSendOnsetDate" Text="Send Onset Date?" runat="server" Checked="true"
                                                                            TabIndex="217" />
                                                                    </div>
                                                                </td>
                                                            </tr>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <fieldset>
                                                    <legend>
                                                        <asp:Label ID="lblInsertPhone" Text="[ Phone Number ]" runat="server"></asp:Label>
                                                    </legend>
                                                    <table>
                                                        <tr>
                                                            <td width="110px">
                                                                <asp:Label ID="lblInsertCarrPhone" runat="server" Text="Benefit">
                                                                </asp:Label>
                                                            </td>
                                                            <td width="250px">
                                                                <telerik:RadTextBox ID="rtbInsCarrPhone" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    Width="160px" TabIndex="218" Text='<%# Bind("CARRIER_PHONE") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="100px">
                                                                <asp:Label ID="lblInsertStatusPhone" runat="server" Text="Status">
                                                                </asp:Label>
                                                            </td>
                                                            <td width="200px">
                                                                <telerik:RadTextBox ID="rtbInsStatusPhone" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    Width="160px" TabIndex="219" Text='<%# Bind("STATUS_PHONE") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="100px">
                                                                <asp:Label ID="lblInsAuthNo" runat="server" Text="Pre Auth">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbInsAuthorization" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    Width="160px" TabIndex="220" Text='<%# Bind("PRE_AUTH_PHONE") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <fieldset>
                                                    <legend>
                                                        <asp:Label ID="lblInsSubscriber" Text="[ Subscriber Info ]" runat="server"></asp:Label>
                                                    </legend>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 130px">
                                                                <asp:Label ID="lblstu" runat="server" Text="Stu rel to Ins"> </asp:Label>
                                                            </td>
                                                            <td style="width: 280px">
                                                                <telerik:RadComboBox ID="rcbInsRel" runat="server" SkinID="NoBold" SelectedValue='<%# Bind("STU_RELATIONSHIP_TO_INSURED") %>'
                                                                    TabIndex="220" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                                    OnClientSelectedIndexChanged="rcbInsRel_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                                                    ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="" Value="" />
                                                                        <telerik:RadComboBoxItem Text="SELF" Value="SELF" />
                                                                        <telerik:RadComboBoxItem Text="SPOUSE" Value="SPOUSE" />
                                                                        <telerik:RadComboBoxItem Text="CHILD" Value="CHILD" />
                                                                        <telerik:RadComboBoxItem Text="OTHER" Value="OTHER" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblReqInsReltoIns" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvInsReltoIns" runat="server" ControlToValidate="rcbInsRel"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Stu rel to Ins"
                                                                    ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInsFirstName" runat="server" Text="FirstName"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px">
                                                                <telerik:RadTextBox ID="rtbInsInsFirstName" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    TabIndex="221" Style="text-transform: uppercase;" MaxLength="60" Text='<%# Bind("PRIMARY_INSURED_FIRST_NAME") %>'
                                                                    runat="server" SkinID="NoBold">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqSubFrst" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvInsSubFrst" runat="server" ControlToValidate="rtbInsInsFirstName"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter First Name" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInsLastName" runat="server" Text="LastName"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px">
                                                                <telerik:RadTextBox ID="rtbInsLastName" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    TabIndex="222" Style="text-transform: uppercase;" MaxLength="60" runat="server"
                                                                    Text='<%# Bind("PRIMARY_INSURED_NAME") %>' SkinID="NoBold">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqSubLast" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvSubLast" runat="server" ControlToValidate="rtbInsLastName"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Last Name" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td style="width: 130px">
                                                                <asp:Label ID="lblInsID" runat="server" Text="SSN"></asp:Label>
                                                            </td>
                                                            <td style="width: 250px">
                                                                <telerik:RadTextBox ID="rtbInsssn" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20"
                                                                    TabIndex="223" Style="text-transform: uppercase;" runat="server" SkinID="NoBold"
                                                                    Text='<%# Bind("PRIMARY_SSN_ID") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsGender" runat="server" Text="Gender"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadComboBox ID="rcbInsGender" runat="server" Width="80px" TabIndex="224"
                                                                    HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select"
                                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# Bind("PRIMARY_GENDER") %>'>
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="Male" Value="M" />
                                                                        <telerik:RadComboBoxItem Text="Female" Value="F" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblInsGenderStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvInsGender" runat="server" ControlToValidate="rcbInsGender"
                                                                    Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Gender" ValidationGroup="vgUpdatePayerid"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsDOB" runat="server" Text="DOB"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadDatePicker ID="rdpInsertPrimaryDOB" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                                    Width="110px" MaxDate="3000-01-01" DbSelectedDate='<%# Bind("PRIMARY_BIRTH_DATE","{0:MM-dd-yyyy}") %>'>
                                                                    <DateInput ID="diDOB" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" LabelWidth="40%" TabIndex="225">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblInsSubAdd1" runat="server" Text="Address 1"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbInsAdd1" ClientEvents-OnKeyPress="RestrictEnterKey" SkinID="NoBold"
                                                                    TabIndex="226" Style="text-transform: uppercase;" runat="server" MaxLength="60"
                                                                    Text='<%# Bind("PRIMARY_ADDRESS_1") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsSubAdd2" runat="server" Text="Address 2"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbInsAdd2" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server"
                                                                    TabIndex="227" Style="text-transform: uppercase;" MaxLength="60" SkinID="NoBold"
                                                                    Text='<%# Bind("PRIMARY_ADDRESS_2") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsSubCity" runat="server" Text="City"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbInsPrimCity" runat="server" ClientEvents-OnKeyPress="StateRestrictEnterKey"
                                                                    TabIndex="228" Style="text-transform: uppercase;" MaxLength="40" SkinID="NoBold"
                                                                    Text='<%# Bind("PRIMARY_CITY") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblInsSubState" runat="server" Text="State"> </asp:Label>
                                                            </td>
                                                            <td style="width: 120px">
                                                                <telerik:RadComboBox ID="rcbInsPrimState" runat="server" DataSourceID="sdsInsState"
                                                                    DataValueField="payroll_state_id" OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true"
                                                                    DataTextField="primary_state" OnClientSelectedIndexChanged="rcbInsPrimState_OnClientSelectedIndexChanged"
                                                                    MarkFirstMatch="true" OnClientDropDownOpening="rcbInsPrimState_OnClientDropDownOpening"
                                                                    TabIndex="229" DropDownWidth="300px" EmptyMessage="select" SelectedValue='<%# Bind("PRIMARY_STATE") %>'
                                                                    Width="100px" OnClientDropDownClosed="rcbInsPrimState_OnClientDropDownClosed">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 100px">
                                                                                    <asp:Label ID="lblInsSubStateCode" runat="server" Text="Code"></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top" style="width: 300px">
                                                                                    <asp:Label ID="lblInsSubStateName" runat="server" Text="Name"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 100px">
                                                                                    <asp:Label ID="lblInsSubStateCode" runat="server" SkinID="NoBold" Text='<%#Eval("primary_state")%>'></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top" style="width: 300px">
                                                                                    <asp:Label ID="lblInsSubStateName" runat="server" SkinID="NoBold" Text='<%#Eval("state_name")%>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblZip" runat="server" Text="Zip"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbZIP" runat="server" ClientEvents-OnKeyPress="ZipRestrictEnterKey"
                                                                    Width="80px" TabIndex="230" Style="text-transform: uppercase;" SkinID="NoBold"
                                                                    MaxLength="10" Text='<%# Bind("PRIMARY_ZIP") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblAttachInsFrontImage" runat="server" Text="Insurance ID Front"></asp:Label>
                                                            </td>
                                                            <td id="tdImgFront" valign="top" runat="server" style="display: none;">
                                                                <telerik:RadTextBox ID="rtbInsFrontDesc" runat="server" MaxLength="60" Width="170px">
                                                                </telerik:RadTextBox>
                                                                <asp:HiddenField ID="hfFrontImgType" runat="server" />
                                                                <asp:HiddenField ID="hfFrontFileName" runat="server" />
                                                                <asp:HiddenField ID="hfFrontAttID" runat="server" />
                                                                <asp:ImageButton ID="imgbtnFrontCancel" ImageUrl="~/Picture/cancel.GIF" ToolTip="Cancel"
                                                                    Style="vertical-align: middle" runat="server" OnClientClick="return imgbtnFrontCancel_OnClientClick(this);" />
                                                            </td>
                                                            <td id="tdFrontAsync" runat="server">
                                                                <div align="left" id="divUpload">
                                                                    <span id="spanUpload" style="white-space: nowrap;">
                                                                        <telerik:RadAsyncUpload ID="rauInsFrontImage" runat="server" MaxFileSize="307200"
                                                                            MaxFileInputsCount="1" OnClientValidationFailed="InsFrontValidationFailed" TabIndex="231"
                                                                            Width="150px" Localization-Remove="" OnClientFileUploaded="InsFrontFileUploaded"
                                                                            OnClientFileUploadRemoved="insFrontFileRemoved" Localization-Select="Add Image"
                                                                            Style="background: none;" EnableFileInputSkinning="false" onkeydown="return ChkKeyStroke(event)">
                                                                        </telerik:RadAsyncUpload>
                                                                        <asp:ImageButton ID="imgBtn" runat="server" ImageUrl="~/Picture/Update.gif" OnClientClick="return imgBtn_OnClientClick()"
                                                                            Style="display: none;" ImageAlign="Middle" ToolTip="Save" />
                                                                    </span>
                                                                </div>
                                                            </td>
                                                            <td width="130px">
                                                                <asp:LinkButton ID="btnLookUpFront" runat="server" Text="Lookup Image" SkinID="lnktxt"
                                                                    TabIndex="232" OnClientClick="return btnLookUpFront_OnClientClick(this);"></asp:LinkButton>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblInsBackImage" runat="server" Text="Insurance ID Back"></asp:Label>
                                                            </td>
                                                            <td id="tdImgBack" valign="top" runat="server" style="display: none">
                                                                <telerik:RadTextBox ID="rtbInsBackDesc" runat="server" MaxLength="60" Width="170px">
                                                                </telerik:RadTextBox>
                                                                <asp:ImageButton ID="imgbtnBackCancel" ImageUrl="~/Picture/cancel.GIF" ToolTip="Cancel"
                                                                    Style="vertical-align: middle" runat="server" OnClientClick="return imgbtnBackCancel_OnClientClick(this);" />
                                                                <asp:HiddenField ID="hfBackImgType" runat="server" />
                                                                <asp:HiddenField ID="hfBackFileName" runat="server" />
                                                                <asp:HiddenField ID="hfBackAttID" runat="server" />
                                                            </td>
                                                            <td id="tdBackAsync" runat="server">
                                                                <div align="left" id="div1">
                                                                    <span id="span1" style="white-space: nowrap;">
                                                                        <telerik:RadAsyncUpload ID="rauInsBackImage" runat="server" MaxFileSize="307200"
                                                                            TabIndex="233" MaxFileInputsCount="1" OnClientValidationFailed="InsBackValidationFailed"
                                                                            Width="150px" Localization-Remove="" OnClientFileUploaded="InsBackFileUploaded"
                                                                            OnClientFileUploadRemoved="insBackFileRemoved" Localization-Select="Add Image"
                                                                            Style="background: none;" EnableFileInputSkinning="false" onkeydown="return ChkKeyStroke(event)">
                                                                        </telerik:RadAsyncUpload>
                                                                        <asp:ImageButton ID="ImageButton1" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                            OnClientClick="return imgBtn_OnClientClick()" Style="display: none;" ImageAlign="Middle"
                                                                            ToolTip="Save" />
                                                                    </span>
                                                                </div>
                                                            </td>
                                                            <td>
                                                                <asp:LinkButton ID="btnLookUpBack" runat="server" Text="Lookup Image" SkinID="lnktxt"
                                                                    TabIndex="234" OnClientClick="return btnLookUpBack_OnClientClick(this);"></asp:LinkButton>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="230px">
                                                                <asp:Label ID="lblInsFrontUploadErr" runat="server" ForeColor="Red" Font-Bold="true"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsBackUploadErr" runat="server" ForeColor="Red" Font-Bold="true"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td style="width: 40px">
                                                <asp:Label ID="lblInsNotes" runat="server" Text="Notes"> </asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbInsNotes" runat="server"
                                                    TextMode="MultiLine" Height="50px" Width="1045px" TabIndex="235" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxLength="2000" Text='<%# Bind("NOTES") %>' onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td align="center">
                                    <asp:ImageButton ID="rtbInsert" CommandName="PerformInsert" ToolTip="Insert" ImageUrl="~/Picture/Update.gif"
                                        OnClientClick="return Insert_Click(this)" TabIndex="235" runat="server" ValidationGroup="vgUpdatePayerid"
                                        OnClick="Cancel_Click" />
                                    <asp:ImageButton ID="rtbCancel" CommandName="Cancel" ToolTip="Cancel" ImageUrl="~/Picture/Cancel.gif"
                                        OnClick="Cancel_Click" TabIndex="236" runat="server" />
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:Label ID="lblError" runat="server"></asp:Label>
                                </td>
                            </tr>
                        </table>
                    </InsertItemTemplate>
                    <EmptyDataTemplate>
                        <table>
                            <tr>
                                <td>
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <fieldset>
                                                    <legend>
                                                        <asp:Label ID="lblCarrierInfo" Text="[ Carrier Info ]" runat="server"></asp:Label>
                                                    </legend>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInsCarrier" runat="server" Text="Carrier"></asp:Label>
                                                            </td>
                                                            <td style="width: 250px">
                                                                <telerik:RadTextBox ID="rtbEmptyInsurance" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("INSURANCE_CARRIER") %>'
                                                                    ReadOnly="true" runat="server">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblInsImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInstAddress1" runat="server" Text="Address1"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px">
                                                                <telerik:RadTextBox ID="rtbEmptyAddress1" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" runat="server" Text='<%# Bind("ADDRESS_1") %>'>
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqEmpAdd1" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInsAddress2" runat="server" Text="Address2"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEmptyAddress2" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" runat="server" Text='<%# Bind("ADDRESS_2") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblInsCity" runat="server" Text="City"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEmpCity" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" runat="server" Text='<%# Bind("CITY") %>'>
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqEmpCity" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsState" runat="server" Text="State"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadComboBox ID="rcbEmptyState" runat="server" DataSourceID="sdsInsCarrierState"
                                                                    DataValueField="state" OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true"
                                                                    DataTextField="state" MarkFirstMatch="true" EmptyMessage="select" DropDownWidth="300px"
                                                                    Width="100px" Enabled="false">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 100px">
                                                                                    <asp:Label ID="lblEmpStateCode" runat="server" Text="Code"></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top" style="width: 300px">
                                                                                    <asp:Label ID="lblEmpStateName" runat="server" Text="Name"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 100px">
                                                                                    <asp:Label ID="lblEmpStateCode" runat="server" SkinID="NoBold" Text='<%#Eval("state")%>'></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top" style="width: 300px">
                                                                                    <asp:Label ID="lblEmpStateName" runat="server" SkinID="NoBold" Text='<%#Eval("state_name")%>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblReqEmpState" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsZip" runat="server" Text="Zip"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEmptyZip" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    Width="150px" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" runat="server"
                                                                    Text='<%# Bind("ZIP") %>'>
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqEmpZip" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr id="trEmptyPayerID" runat="server">
                                                            <td width="110px">
                                                                <asp:Label ID="lblEmptyExtCarID" runat="server" Text="External Car ID"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEmptyExtCarID" runat="server" Style="text-transform: uppercase;"
                                                                    ReadOnly="true" onKeyDown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    TabIndex="106" MaxLength="20" Text='<%# Bind("AMD_EXT_CAR_LOOK_ID") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td id="tdEmpytyPayer" runat="server">
                                                                <asp:Label ID="lblInsPayerID" runat="server" Text="Payer Id"> </asp:Label>
                                                            </td>
                                                            <td id="tdEmptyPayerID" runat="server">
                                                                <telerik:RadTextBox ID="rtbEmptyPayerID" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" runat="server" Text='<%# Bind("PAYER_ID") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <fieldset>
                                                    <legend>
                                                        <asp:Label ID="lblInsPolicyInfo" Text="[ Policy Info ]" runat="server"></asp:Label>
                                                    </legend>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblInsEmployer" runat="server" Text="Employer"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEmptyEmployer" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" runat="server" Text='<%# Bind("PRIMARY_EMPLOYER") %>'
                                                                    Width="250px">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInsPriority" runat="server" ReadOnly="true" Text="Priority"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px">
                                                                <telerik:RadComboBox ID="rcbInsInsCategory" SelectedValue='<%# Bind("INSURANCE_CATEGORY") %>'
                                                                    runat="server" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="" Value="" />
                                                                        <telerik:RadComboBoxItem Text="PRIMARY" Value="PRIMARY" />
                                                                        <telerik:RadComboBoxItem Text="SECONDARY" Value="SECONDARY" />
                                                                        <telerik:RadComboBoxItem Text="TERTIARY" Value="TERTIARY" />
                                                                        <telerik:RadComboBoxItem Text="QUARTENARY" Value="QUARTENARY" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblInsReqIns" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInsPolicy" runat="server" Text="Policy"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px">
                                                                <telerik:RadTextBox ID="rtbEmptyPolicy" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" Text='<%# Bind("POLICY_NUMBER") %>'>
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqEmpPolicy" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInsGroup" runat="server" Text="Group"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEmptyGroup" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" Text='<%# Bind("GROUP_NUMBER") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td></td>
                                                            <td>
                                                                <asp:CheckBox ID="chkInsCounsCarrier" Text="Counseling Carrier?" runat="server" />
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsEffDate" runat="server" Text="Eff Date"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                                    MaxDate="3000-01-01" DbSelectedDate='<%# Bind("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'>
                                                                    <DateInput ID="effectiveDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" LabelWidth="40%">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblReqEmpEffdate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsExpiration" runat="server" Text="Exp Date"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadDatePicker ID="rdpExpirationDate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                                    MaxDate="3000-01-01" DbSelectedDate='<%# Bind("EXPIRATION_DATE","{0:MM-dd-yyyy}") %>'>
                                                                    <DateInput ID="expirationDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" LabelWidth="40%">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td></td>
                                                            <td>
                                                                <asp:CheckBox ID="chkAuth" Text="Pre Auth Required?" runat="server" TabIndex="114" />
                                                            </td>
                                                            <td colspan="2">
                                                                <asp:CheckBox ID="chkReff" Text="Referral Required?" runat="server" TabIndex="115" />
                                                            </td>
                                                            <td colspan="2">
                                                                <div class="chkbox">
                                                                    <asp:CheckBox ID="chkSendOnsetDate" Text="Send Onset Date?" runat="server"
                                                                        TabIndex="117" />
                                                                </div>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <fieldset>
                                                    <legend>
                                                        <asp:Label ID="lblInsertPhone" Text="[ Phone Number ]" runat="server"></asp:Label>
                                                    </legend>
                                                    <table>
                                                        <tr>
                                                            <td width="100px">
                                                                <asp:Label ID="lblInsertCarrPhone" runat="server" Text="Benefit">
                                                                </asp:Label>
                                                            </td>
                                                            <td width="250px">
                                                                <telerik:RadTextBox ID="rtbInsCarrPhone" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    runat="server" Width="160px">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="100px">
                                                                <asp:Label ID="lblInsertStatusPhone" runat="server" Text="Status">
                                                                </asp:Label>
                                                            </td>
                                                            <td width="200px">
                                                                <telerik:RadTextBox ID="rtbInsStatusPhone" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    runat="server" Width="160px">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td width="100px">
                                                                <asp:Label ID="lblInsAuthNo" runat="server" Text="Pre Auth">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbInsAuthorization" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    runat="server" Width="160px">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%">
                                        <tr>
                                            <td>
                                                <fieldset>
                                                    <legend>
                                                        <asp:Label ID="lblInsSubscriber" Text="[ Subscriber Info ]" runat="server"></asp:Label>
                                                    </legend>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 130px">
                                                                <asp:Label ID="lblInsFirstName" runat="server" Text="FirstName"></asp:Label>
                                                            </td>
                                                            <td style="width: 250px">
                                                                <telerik:RadTextBox ID="rtbEmptyInsFirstName" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" runat="server" SkinID="NoBold">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqSubscFrst" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInsLastName" runat="server" Text="LastName"></asp:Label>
                                                            </td>
                                                            <td style="width: 250px">
                                                                <telerik:RadTextBox ID="rtbEmptyInsLastName" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" runat="server" SkinID="NoBold">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqSubsLast" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblInsID" runat="server" Text="ID"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEmptyInsssn" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" runat="server" SkinID="NoBold">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="100px">
                                                                <asp:Label ID="lblInsStuRel" runat="server" Text="Stu rel to Ins"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadComboBox ID="rcbEmpInsRel" runat="server" SkinID="NoBold" OnClientKeyPressing="OnClientKeyPressing"
                                                                    Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="" Value="" />
                                                                        <telerik:RadComboBoxItem Text="SELF" Value="SELF" />
                                                                        <telerik:RadComboBoxItem Text="SPOUSE" Value="SPOUSE" />
                                                                        <telerik:RadComboBoxItem Text="CHILD" Value="CHILD" />
                                                                        <telerik:RadComboBoxItem Text="OTHER" Value="OTHER" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblReqEmpRelIns" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </td>
                                                            <td width="100px">
                                                                <asp:Label ID="lblEmptyGender" runat="server" Text="Gender"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadComboBox ID="rcbEmptyGender" runat="server" Width="90px" TabIndex="124"
                                                                    HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select"
                                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="Male" Value="M" />
                                                                        <telerik:RadComboBoxItem Text="Female" Value="F" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblEmptyGenderStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </td>
                                                            <td width="100px">
                                                                <asp:Label ID="lblInsDOB" runat="server" Text="DOB"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEmptyPrimaryDOB" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" runat="server" SkinID="NoBold">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblInsSubAdd1" runat="server" Text="Address 1"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEmptyAdd1" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" SkinID="NoBold" runat="server">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsSubAdd2" runat="server" Text="Address 2"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEmptyAdd2" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" runat="server" SkinID="NoBold">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblInsSubCity" runat="server" Text="City"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbInsPrimCity" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" runat="server" SkinID="NoBold">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblInsSubState" runat="server" Text="State"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadComboBox ID="rcbEmptyPrimState" runat="server" DataSourceID="sdsInsState"
                                                                    DataValueField="payroll_state_id" OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true"
                                                                    DataTextField="primary_state" MarkFirstMatch="true" EmptyMessage="select" DropDownWidth="300px"
                                                                    Width="100px" OnClientDropDownClosed="rcbEmptyPrimState_OnClientDropDownClosed">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 100px">
                                                                                    <asp:Label ID="lblEmptySubStateCode" runat="server" Text="Code"></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top" style="width: 300px">
                                                                                    <asp:Label ID="lblEmptySubStateName" runat="server" Text="Name"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" valign="top" style="width: 100px">
                                                                                    <asp:Label ID="lblEmptySubStateCode" runat="server" SkinID="NoBold" Text='<%#Eval("primary_state")%>'></asp:Label>
                                                                                </td>
                                                                                <td align="left" valign="top" style="width: 300px">
                                                                                    <asp:Label ID="lblEmptySubStateName" runat="server" SkinID="NoBold" Text='<%#Eval("state_name")%>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblEmptyZIPcode" runat="server" Text="Zip"> </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbEmptyPrimeZip" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" runat="server" Width="80px"
                                                                    SkinID="NoBold">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                    <table>
                                        <tr>
                                            <td style="width: 40px">
                                                <asp:Label ID="lblEmptyNotes" runat="server" Text="Notes"> </asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbEmptyNotes" runat="server" Enabled="false"
                                                    TextMode="MultiLine" Height="50px" TabIndex="138" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxLength="2000" Width="1045px">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </EmptyDataTemplate>
                </telerik:RadDataForm>
                <asp:EntityDataSource ID="EDSUpdatePayerID" runat="server" DefaultContainerName="InsuranceInfoEntities"
                    Include="INSURANCE_CARRIERS,PM_INSURANCE_CARRIERS" EnableFlattening="False" EnableInsert="True"
                    EnableUpdate="True" EntitySetName="STUDENT_INSURANCE_INFO" Where="it.STU_INS_INFO_ID=@STU_INS_INFO_ID">
                    <WhereParameters>
                        <asp:ControlParameter ControlID="rgInsurance" Name="STU_INS_INFO_ID" DbType="Int32"
                            PropertyName="SelectedValue" />
                    </WhereParameters>
                    <InsertParameters>
                        <asp:Parameter Name="DELETE_FLAG" DbType="String" DefaultValue="N" />
                        <asp:Parameter Name="PRE_AUTH_REQ_FLAG" DbType="String" />
                        <asp:Parameter Name="REFERRAL_REQ_FLAG" DbType="String" />
                        <asp:Parameter Name="COUNSELING_CARRIER_FLAG" DbType="String" />
                        <asp:ControlParameter Name="STU_ID" ControlID="hfStudentid" PropertyName="Value"
                            DbType="Int32" />
                        <asp:Parameter Name="ONSET_DATE_FLAG" DbType="String" />
                    </InsertParameters>
                    <UpdateParameters>
                        <asp:Parameter Name="DELETE_FLAG" DbType="String" />
                        <asp:Parameter Name="PRE_AUTH_REQ_FLAG" DbType="String" />
                        <asp:Parameter Name="REFERRAL_REQ_FLAG" DbType="String" />
                        <asp:Parameter Name="COUNSELING_CARRIER_FLAG" DbType="String" />
                        <asp:ControlParameter Name="STU_ID" ControlID="hfStudentid" PropertyName="Value"
                            DbType="Int32" />
                        <asp:Parameter Name="ONSET_DATE_FLAG" DbType="String" />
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
    <asp:HiddenField ID="hfSelAttID" runat="server" />
    <telerik:RadWindow ID="rwCarrierInfo" runat="server" KeepInScreenBounds="true" Width="970px"
        Title="Carrier Info" Modal="true" Height="335px" Behaviors="Close, Move" VisibleStatusbar="false"
        DestroyOnClose="true">
        <ContentTemplate>
            <table width="100%">
                <tr>
                    <td>
                        <fieldset>
                            <legend>
                                <asp:Label ID="lblCarrierInfo" Text="[ Carrier Info - BlueOcean ]" runat="server"></asp:Label>
                            </legend>
                            <table>
                                <tr>
                                    <td style="width: 100px">
                                        <asp:Label ID="lblBOInsCarrier" runat="server" Text="Carrier"></asp:Label>
                                    </td>
                                    <td colspan="5" style="width: 250px">
                                        <telerik:RadTextBox ID="rtbBOInsInsurance" Style="text-transform: uppercase;" TabIndex="600"
                                            MaxLength="60" Width="530px" runat="server" ReadOnly="true" Enabled="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                        </telerik:RadTextBox>
                                    </td>
                                    <td style="width: 100px">
                                        <asp:Label ID="lblBOInstAddress1" runat="server" Text="Address1"></asp:Label>
                                    </td>
                                    <td style="width: 200px">
                                        <telerik:RadTextBox ID="rtbBOInsAddress1" Style="text-transform: uppercase;" MaxLength="60"
                                            Width="200px" ReadOnly="true" TabIndex="601" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Enabled="true" runat="server">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 100px">
                                        <asp:Label ID="lblBOInsAddress2" onKeyDown="preventBackspace();" runat="server" Text="Address2"></asp:Label>
                                    </td>
                                    <td style="width: 205px">
                                        <telerik:RadTextBox ID="rtbBOInsAddress2" Style="text-transform: uppercase;" MaxLength="40"
                                            Width="195px" Enabled="true" TabIndex="602" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            runat="server" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblBOInsCity" onKeyDown="preventBackspace();" runat="server" Text="City"> </asp:Label>
                                    </td>
                                    <td style="width: 200px">
                                        <telerik:RadTextBox ID="rtbBOInsCity" Style="text-transform: uppercase;" runat="server"
                                            TabIndex="603" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                            Width="190px">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblBOInsState" runat="server" Text="State"> </asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbBOInsState" Style="text-transform: uppercase;" MaxLength="2"
                                            TabIndex="604" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" ReadOnly="true"
                                            Width="60px" Text="">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblBOInsZip" runat="server" Text="Zip"> </asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbBOInsZip" Style="text-transform: uppercase;" MaxLength="10"
                                            ReadOnly="true" Width="200px" TabIndex="605" runat="server" Text="">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                        </fieldset>
                    </td>
                </tr>
                <tr>
                    <td>
                        <fieldset>
                            <legend>
                                <asp:Label ID="lblSMCInsHead" Text="[ Softcare Mapped Carrier ]" runat="server"></asp:Label>
                            </legend>
                            <table>
                                <tr>
                                    <td style="width: 100px">
                                        <asp:Label ID="lblSMCIns" runat="server" Text="Carrier"></asp:Label>
                                    </td>
                                    <td colspan="5" style="width: 250px">
                                        <telerik:RadTextBox ID="rtbSMCIns" Style="text-transform: uppercase;" TabIndex="600"
                                            MaxLength="60" Width="530px" runat="server" ReadOnly="true" Enabled="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                        </telerik:RadTextBox>
                                    </td>
                                    <td style="width: 100px">
                                        <asp:Label ID="lblSMCInsAddress" runat="server" Text="Address1"></asp:Label>
                                    </td>
                                    <td style="width: 200px">
                                        <telerik:RadTextBox ID="rtbSMCInsAddress" Style="text-transform: uppercase;" MaxLength="60"
                                            Width="200px" ReadOnly="true" TabIndex="601" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Enabled="true" runat="server">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 100px">
                                        <asp:Label ID="lblSMCInsAddress2" onKeyDown="preventBackspace();" runat="server"
                                            Text="Address2"></asp:Label>
                                    </td>
                                    <td style="width: 205px">
                                        <telerik:RadTextBox ID="rtbSMCInsAddress2" Style="text-transform: uppercase;" MaxLength="40"
                                            Enabled="true" TabIndex="602" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server"
                                            Width="195px" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblSMCInsCity" onKeyDown="preventBackspace();" runat="server" Text="City"> </asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbSMCInsCity" Style="text-transform: uppercase;" runat="server"
                                            TabIndex="603" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                            Width="190px">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblSMCInsState" runat="server" Text="State"> </asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbSMCInsState" Style="text-transform: uppercase;" MaxLength="2"
                                            TabIndex="604" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" ReadOnly="true"
                                            Width="60px" Text="">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblSMCInsZip" runat="server" Text="Zip"> </asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbSMCInsZip" Style="text-transform: uppercase;" MaxLength="10"
                                            ReadOnly="true" Width="200px" TabIndex="605" runat="server" Text="">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="6" align="center">
                                        <asp:Label ID="lblNoSMCInsMap" runat="server" ForeColor="Red"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </fieldset>
                    </td>
                </tr>
                <tr>
                    <td>
                        <fieldset>
                            <legend>
                                <asp:Label ID="lblLocalInsCarHead" Text="[ Local Carrier ]" runat="server"></asp:Label>
                            </legend>
                            <table>
                                <tr>
                                    <td style="width: 100px">
                                        <asp:Label ID="lblLocalInsCar" runat="server" Text="Carrier"></asp:Label>
                                    </td>
                                    <td colspan="5" style="width: 250px">
                                        <telerik:RadTextBox ID="rtbLocalInsCar" Style="text-transform: uppercase;" TabIndex="600"
                                            MaxLength="60" Width="530px" runat="server" ReadOnly="true" Enabled="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                        </telerik:RadTextBox>
                                    </td>
                                    <td style="width: 100px">
                                        <asp:Label ID="lblLocalInsCarAdd1" runat="server" Text="Address1"></asp:Label>
                                    </td>
                                    <td style="width: 200px">
                                        <telerik:RadTextBox ID="rtbLocInsCarAdd1" Style="text-transform: uppercase;" MaxLength="60"
                                            Width="200px" ReadOnly="true" TabIndex="601" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Enabled="true" runat="server">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 100px">
                                        <asp:Label ID="lblLocInsCarAdd2" onKeyDown="preventBackspace();" runat="server" Text="Address2"></asp:Label>
                                    </td>
                                    <td style="width: 205px">
                                        <telerik:RadTextBox ID="rtbLocCarInsAdd2" Style="text-transform: uppercase;" MaxLength="40"
                                            Width="195px" Enabled="true" TabIndex="602" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            runat="server" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblLocInsCarCity" onKeyDown="preventBackspace();" runat="server" Text="City"> </asp:Label>
                                    </td>
                                    <td style="width: 200px">
                                        <telerik:RadTextBox ID="rtbLocCarInsCity" Style="text-transform: uppercase;" runat="server"
                                            TabIndex="603" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                            Width="190px">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblLocCarInsState" runat="server" Text="State"> </asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbLocCarInsState" Style="text-transform: uppercase;" MaxLength="2"
                                            TabIndex="604" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" ReadOnly="true"
                                            Width="60px" Text="">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblLocInsCarZip" runat="server" Text="Zip"> </asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbLocCarInsZip" Style="text-transform: uppercase;" MaxLength="10"
                                            ReadOnly="true" Width="200px" TabIndex="605" runat="server" Text="">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                        </fieldset>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    <telerik:RadWindow KeepInScreenBounds="true" ID="rwImageDetails" Behaviors="Close, Move"
        OnClientShow="rwImageDetails_OnClientShow" VisibleStatusbar="false" DestroyOnClose="true"
        runat="server" Modal="true" Width="740px" CenterIfModal="true">
        <ContentTemplate>
            <table id="tblImageDetails" runat="server" width="100%">
                <tr>
                    <td width="100%">
                        <telerik:RadGrid ID="rgRwImgDetails" runat="server" DataSourceID="sdsImgDetails"
                            AutoGenerateColumns="false" Width="100%">
                            <ClientSettings>
                                <ClientEvents OnCommand="rgRwImgDetails_OnCommand" OnRowDataBound="rgRwImgDetails_onRowDataBound" />
                                <Selecting AllowRowSelect="True" EnableDragToSelectRows="False" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            </ClientSettings>
                            <MasterTableView Width="100%" DataKeyNames="att_id">
                                <Columns>
                                    <telerik:GridTemplateColumn HeaderText="" UniqueName="AttID">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="lnkViewImage" runat="server" Text="View" SkinID="lnktxt" ForeColor="Blue"
                                                CommandName="View" OnClientClick="return lnkViewImage_OnClientClick(this);"></asp:LinkButton>
                                            <asp:HiddenField ID="hfAttID" runat="server" Value='<%# Eval("ATT_ID") %>' />
                                        </ItemTemplate>
                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="20%" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="20%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn HeaderText="Download Date" DataField="DownloadDate" UniqueName="DownloadDate">
                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="20%" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="20%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="File Name" DataField="file_name" UniqueName="FileName">
                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="50%" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="left" Font-Bold="false" Width="50%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="AttID" DataField="AttID" UniqueName="AttID"
                                        Display="false">
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    <asp:Button ID="btnAttch" runat="server" Style="display: none" />
    <UC:InsuranceCarrier ID="ucInsuranceCarrier" runat="server" />
    <telerik:RadWindow KeepInScreenBounds="true" ID="rwDownload" Title="Downloaded Image"
        OnClientShow="rwDownload_OnClientShow" Opacity="100" VisibleStatusbar="false"
        DestroyOnClose="true" runat="server" Modal="true" Width="740px" EnableShadow="true"
        OnClientClose="rwDownload_OnClientClose">
        <ContentTemplate>
            <table id="tbDownload" runat="server" width="100%">
                <tr>
                    <td width="100%">
                        <telerik:RadGrid ID="rgDownload" runat="server" AutoGenerateColumns="false" AllowSorting="true"
                            DataSourceID="sdsImgDetails" Width="100%">
                            <ClientSettings ClientEvents-OnRowSelected="rgDownload_OnRowSelected">
                                <Selecting AllowRowSelect="True" EnableDragToSelectRows="False" />
                                <Selecting AllowRowSelect="True" EnableDragToSelectRows="False"></Selecting>
                            </ClientSettings>
                            <MasterTableView DataSourceID="sdsImgDetails" DataKeyNames="edi_ext_img_id" Width="100%"
                                ClientDataKeyNames="edi_ext_img_id,att_id,file_name,description">
                                <Columns>
                                    <telerik:GridClientSelectColumn Text="Sel?" UniqueName="selectRow">
                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="5%" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="5%" />
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridBoundColumn HeaderText="Received Date" DataField="DownloadDate">
                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="20%" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="20%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Description" DataField="description">
                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="64%" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="left" Font-Bold="false" Width="64%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn HeaderText="">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="lbViewImage" runat="server" Text="View" SkinID="lnktxt" CommandName="ViewImage"></asp:LinkButton>
                                        </ItemTemplate>
                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="10%" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="10%" />
                                    </telerik:GridTemplateColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    <telerik:RadWindow ID="rwInsInfoVOIHistory" Title="View History" runat="server" Width="1000px"
        Height="400px" Behaviors="Close, Move, Resize" Modal="true" VisibleStatusbar="false"
        EnableShadow="true" Opacity="100" KeepInScreenBounds="true" OnClientShow="rwInsInfoVOIHistory_OnClientShow">
        <ContentTemplate>
            <table id="tblInsInfoVOIHistory" runat="server">
                <tr>
                    <td>
                        <asp:HiddenField ID="hfInsInfoHisEDIWorkQueID" runat="server" />
                        <telerik:RadGrid ID="rgInsInfoVOIHistory" runat="server" AutoGenerateColumns="false"
                            AllowSorting="false" Width="100%" PageSize="10" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                            PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10">
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <ClientEvents OnCommand="rgInsInfoVOIHistory_OnCommand" OnRowDataBound="rgInsInfoVOIHistory_OnRowDataBound"
                                    OnGridCreated="rgInsInfoVOIHistory_GridCreated" OnRowSelected="rgInsInfoVOIHistory_OnRowSelected" />
                                <Selecting AllowRowSelect="true" />
                            </ClientSettings>
                            <MasterTableView HeaderStyle-HorizontalAlign="Center" Width="100%" ClientDataKeyNames="EDIVOIWorkQueID,EDI270OutDetID">
                                <NoRecordsTemplate>
                                    <div style="text-align: center">
                                        There are no records to display
                                    </div>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridBoundColumn HeaderText="User" UniqueName="userName" DataField="userName"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px"
                                        HeaderStyle-VerticalAlign="Top">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Req Type" UniqueName="requestType" DataField="requestType"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                        HeaderStyle-VerticalAlign="Top">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Req Date" UniqueName="requestDate" DataField="requestDate"
                                        DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        HeaderStyle-Width="80px" HeaderStyle-VerticalAlign="Top">
                                        <ItemStyle HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Req For Date" UniqueName="requestForDate" DataField="requestForDate"
                                        DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        HeaderStyle-Width="100px" HeaderStyle-VerticalAlign="Top">
                                        <ItemStyle HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Payer ID" UniqueName="BCBSEligPayerID" DataField="BCBSEligPayerID"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="60px"
                                        HeaderStyle-VerticalAlign="Top">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Status" UniqueName="status" DataField="status"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                        HeaderStyle-VerticalAlign="Top">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn UniqueName="EDIReport" DataField="EDIReport" HeaderStyle-HorizontalAlign="Center"
                                        HeaderStyle-Font-Bold="true" HeaderStyle-Width="30px" HeaderStyle-VerticalAlign="Top"
                                        ItemStyle-HorizontalAlign="Center">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgInsInfoEDIReport" runat="server" Width="18px" Height="18px"
                                                OnClientClick="return imgInsInfoEDIReport_OnClientClick(this)" OnClick="imgInsInfoEDIReport_Click"
                                                ImageUrl="~/Picture/ViewIcon.png" ToolTip="EDI Report" />
                                        </ItemTemplate>
                                        <ClientItemTemplate>
                                        </ClientItemTemplate>
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn HeaderText="Response Date" UniqueName="responseDate" DataField="responseDate"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                        HeaderStyle-VerticalAlign="Top">
                                        <ItemStyle HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Caller Notes" UniqueName="memo" DataField="memo"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px"
                                        HeaderStyle-VerticalAlign="Top">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridCheckBoxColumn DataField="completeFlag" DataType="System.Boolean" HeaderText="Complete?"
                                        UniqueName="completeFlag">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                                    </telerik:GridCheckBoxColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblInsInfoEDIReaHistory" runat="server" Text="EDI Rejected Reasons:"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgInsInfoEDIRejReaHistory" runat="server" AutoGenerateColumns="false"
                            AllowSorting="false" Width="100%">
                            <ClientSettings EnablePostBackOnRowClick="false">
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <ClientEvents OnCommand="function(){}" OnGridCreated="rgInsInfoEDIRejReasons_GridCreated" />
                            </ClientSettings>
                            <MasterTableView Width="100%">
                                <NoRecordsTemplate>
                                    <div style="text-align: center">
                                        There are no records to display
                                    </div>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridBoundColumn HeaderText="Segment" UniqueName="rejectFrom" DataField="rejectFrom"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="150px"
                                        ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Reject Reason Desc" UniqueName="rejectReasonDesc"
                                        DataField="rejectReasonDesc" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        HeaderStyle-Width="200px" ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Followup Action Desc" UniqueName="followupActionDesc"
                                        DataField="followupActionDesc" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        HeaderStyle-Width="200px" ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top">
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    <asp:SqlDataSource ID="sdsImgDetails" runat="server" ProviderName="System.Data.OracleClient"
        SelectCommand="SELECT
	eei.edi_ext_img_id
	, eei.download_date
    , TO_CHAR(eei.download_date, 'MM-dd-YYYY')  DownloadDate
    , att.att_id  
    , att.description
    , att.file_name
    , eei.student_id
FROM
	edi_external_images eei
    JOIN attachments att ON (att.edi_ext_img_id = eei.edi_ext_img_id)
    JOIN attachment_types atype ON ( atype.att_typ_id = att.att_typ_id AND atype.att_typ_code='EXT_IMG' )
WHERE
	eei.grp_id=:P_GRP_ID
	and eei.student_id= (select student_id from students where stu_id =:P_STU_ID)
   ">
        <SelectParameters>
            <asp:ControlParameter Name="P_STU_ID" ControlID="hfStudentid" PropertyName="Value"
                DbType="Int32" />
            <asp:ControlParameter Name="P_GRP_ID" ControlID="hfSelectedGrpID" PropertyName="Value"
                DbType="Int32" />
        </SelectParameters>
    </asp:SqlDataSource>
    <asp:SqlDataSource ID="sdsInsState" runat="server" ProviderName="System.Data.OracleClient"
        SelectCommand="SELECT
	ps.payroll_state_id
	, ps.state_code primary_state
	, ps.state_name 
FROM
	payroll_states ps
ORDER BY
	state_name"></asp:SqlDataSource>
    <asp:SqlDataSource ID="sdsInsCarrierState" runat="server" ProviderName="System.Data.OracleClient"
        SelectCommand="SELECT
	ps.payroll_state_id
	, ps.state_code state
	, ps.state_name 
FROM
	payroll_states ps
ORDER BY
	state_name"></asp:SqlDataSource>
    <asp:HiddenField ID="hfImgFrontControlID" runat="server" />
    <asp:HiddenField ID="hfImgBackControlID" runat="server" />
    <asp:HiddenField ID="hfExportFileName" runat="server" />
    <asp:HiddenField ID="hfImgCount" runat="server" />
    <asp:HiddenField ID="hfInsSubState" runat="server" />
</div>
