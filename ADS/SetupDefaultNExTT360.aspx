<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupDefaultNExTT360.aspx.vb"
    Inherits="ADS_SetupDefaultNExTT360" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <style type="text/css">
        .RadWindow .rwWindowContent {
            background-color: White !important;
        }

        .lnkStyle {
            width: 73px !important;
            height: 21px !important;
            text-align: center !important;
            line-height: 21px !important;
            background-repeat: no-repeat !important;
            background-image: url('Picture/Button.png') !important;
            color: #000000 !important;
            text-decoration: none !important;
            cursor: pointer !important;
        }

        .AS_td_box {
            width: 40px;
            text-align: left;
            font-size: large !important;
            font-family: Tahoma !important;
        }

        .power_td_box {
            font-size: 25px !important;
            font-family: Tahoma !important;
            font-style: normal !important;
        }

        .weight_td_box {
            font-size: 40px !important;
            font-family: Tahoma !important;
            font-style: normal !important;
            text-align: center;
        }

        .chain_td_box {
            font-size: 23px !important;
            font-family: Tahoma !important;
            font-style: normal !important;
        }

        .load_td_box {
            font-size: 16px !important;
            font-family: Tahoma !important;
            font-style: normal !important;
            text-align: center;
            font-weight: bold;
        }

        .sets_td_box {
            font-size: 16px !important;
            font-family: Tahoma !important;
            font-style: normal !important;
        }

        .count_td_box {
            font-size: 40px !important;
            font-family: Tahoma !important;
            font-style: normal !important;
        }

        .item a {
            text-decoration: none;
            display: block;
        }

            .item a img {
                border: solid 0px;
            }

            .item a span.play {
                display: none;
                background: url('Picture/delete.ico') right top no-repeat;
                margin: -120px 5px 0 0;
                height: 120px;
                position: relative;
                z-index: 200;
                opacity: 1.5;
                filter: alpha(opacity=150);
            }

        .item span.play {
            display: block;
        }

        .ruFakeInput {
            display: none;
        }

        .ruBrowse {
            width: 180px !important;
            text-decoration: underline !important;
            background: none !important;
            color: #0000ff !important;
            padding-left: 0px;
            padding-right: 100px;
        }

        .clsHeadTxt {
            font-weight: bold;
            font-size: 14px;
            color: White;
            font-family: "segoe ui", Verdana, Arial, Helvetica, sans-serif;
            background-color: #17375D;
        }

        .clsBorderTd {
            border-right: #cbdff2 1px solid;
            border-top: #cbdff2 1px solid;
            border-left: #cbdff2 1px solid;
            border-bottom: #cbdff2 1px solid;
        }

        .rmpHDButton {
            display: none !important;
        }

        .rmpToolbarWrapper {
            display: none !important;
        }

        .rmpOverlay {
            display: none !important;
        }

        .rmpTitleBar {
            display: none !important;
        }

        .RadMediaPlayer {
            background-color: White;
        }

        .rmpAudioWrapper {
            display: none !important;
        }

        .RadMediaPlayer.RadMediaPlayer_Vista {
            height: 50px;
            width: 50px;
        }

        .RadMediaPlayer RadMediaPlayer_Vista {
            height: 50px;
            width: 50px;
        }
    </style>
    <telerik:RadScriptBlock ID="rsbSetupDefaultNExTT360" runat="server">
        <script language="javascript" type="text/javascript">           

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                if ($find("<%= rtsNExTT360.ClientID %>").get_selectedTab().get_value() == "WORKOUT_SETUP") {
                    if (document.getElementById("hfGroupId").value != "") {
                        $find('<%= ralpSetupDefaultNExTT360.ClientID %>').show('<%= tbNExTT360Setup.ClientID %>');
                        PageMethods.GetGroupDetails(document.getElementById("hfGroupId").value, GetGroupDetailsSuccess, GetGroupDetailsFailure);
                    }
                }
            }

            function imgSirenbtn_OnClientClick(sender, args) {
                if (valid == false) {
                    return false;
                }
            }

            function rauSirenFileAttachment_OnClientFileUploadFailed(sender, args) {
                alert("Unknown file format or File size > 500KB. Please select .wav file");
            }

            function rauTimeoutImage_OnClientFileUploadFailed(sender, args) {
                alert("Unknown file format or File size > 500KB. Please contact Administrator");
            }

            function FileUploaded(sender, args) {
                document.getElementById(sender.get_id().replace("rauTimeoutImage", "lblUploadErr")).innerHTML = "";
                valid = true;
                document.getElementById(sender.get_id().replace("rauTimeoutImage", "imgBtn")).click();
            }

            function SirenFileUploaded(sender, args) {
                valid = true;
                document.getElementById(sender.get_id().replace("rauSirenFile", "imgSirenbtn")).click();
            }

            function ImgPlay_OnClientClick(sender, args) {
                document.getElementById("<%= btnHiddenBtn.ClientID %>").click();
            }

            function rcbWeightDisplay_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() == "ONE_SIDE_WGT") {
                    document.getElementById("<%= tbload.ClientID %>").value = "Bar Load (Each Side)";
                    document.getElementById("<%= tbweight.ClientID %>").value = "30 lbs";
                }
                else {
                    document.getElementById("<%= tbload.ClientID %>").value = "Bar Load";
                    document.getElementById("<%= tbweight.ClientID %>").value = "60 lbs";
                }
            }

            function txtSearch_onkeydown(sender, args) {
                return false;
            }

            function rauNExTT360Logo_OnClientFileUploadFailed(sender, args) {
                alert("Unknown file format or File size > 1MB. Please contact Administrator");
            }

            function rauNExTT360Logo_FileUploaded(sender, args) {
                document.getElementById(sender.get_id().replace("rauNExTT360Logo", "lblUploadLogoErr")).innerHTML = "";
                valid = true;
                document.getElementById(sender.get_id().replace("rauNExTT360Logo", "imgLogo")).click();
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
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

            function rtsNExTT360_OnClientTabSelected(sender, args) {
                if (sender.get_selectedTab().get_value() == "WORKOUT_SETUP") {
                    $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").set_value("");
                    $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").set_text("");
                    $find("<%= rtbName.ClientID %>").set_value("");
                    $find("<%= rcbSquatType.ClientID %>").set_value("NORMAL");
                    $find("<%= rcbSquatType.ClientID %>").set_text("Normal");
                    document.getElementById("<%= chkRobotFlag.ClientID %>").checked = false;
                    document.getElementById("<%= cbAppViewFlag.ClientID %>").checked = false;
                    document.getElementById("<%= chkParentalApprovalFlag.ClientID %>").checked = false;
                    document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                    document.getElementById("<%= hfHeightUOM.ClientID %>").value = "";
                    document.getElementById("<%= hfWeightUOM.ClientID %>").value = "";
                    document.getElementById("<%= hfWingspanUOM.ClientID %>").value = "";
                    document.getElementById("<%= hfDefaultFlag.ClientID %>").value = "";
                    $find("<%= rcbTeamEventCalenderTimes.ClientID %>").set_value("");
                    $find("<%= rcbTeamEventCalenderTimes.ClientID %>").set_text("Select");
                    $find("<%= rcbSpeedLabel.ClientID %>").set_value("VELOCITY");
                    $find("<%= rcbSpeedLabel.ClientID %>").set_text("Velocity");
                    $find("<%= rcbUOMSetup.ClientID %>").set_value("IMPERIAL");
                    $find("<%= rcbUOMSetup.ClientID %>").set_text("Imperial");
                    $find("<%= rntbBarbell.ClientID %>").set_value("45");
                    $find("<%= rntbLoadWeight.ClientID %>").set_value("5");
                    document.getElementById("<%= lblSurveyValue.ClientID %>").style.display = "none";
                    $find("<%= rcbWellnessSurvey.ClientID %>").set_visible(true);
                    $find("<%= rcbWellnessSurvey.ClientID %>").clearSelection();
                    $find("<%= rtbUserName.ClientID%>").set_value("");
                    $find("<%= rtbPassword.ClientID%>").set_value("");
                    document.getElementById("<%= rtbPassword.ClientID%>").type = 'password';
                    if (document.getElementById("<%= imgShowHidePwd.ClientID %>").getAttribute("src") == '/Picture/HidePwd.png')
                        document.getElementById("<%= imgShowHidePwd.ClientID %>").src = document.getElementById('imgShowHidePwd').src.replace("HidePwd.png", "ShowPwd.png");
                }
            }

            function rbCancelWorkout_OnClientClicking(sender, args) {
                $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").set_value("");
                $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").set_text("");
                $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").clearItems();
                $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").clearSelection();
                $find("<%= rtbName.ClientID %>").set_value("");
                $find("<%= rcbSquatType.ClientID %>").set_value("NORMAL");
                $find("<%= rcbSquatType.ClientID %>").set_text("Normal");
                document.getElementById("<%= chkRobotFlag.ClientID %>").checked = false;
                document.getElementById("<%= cbAppViewFlag.ClientID %>").checked = false;
                document.getElementById("<%= chkParentalApprovalFlag.ClientID %>").checked = false;
                document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                document.getElementById("<%= hfHeightUOM.ClientID %>").value = "";
                document.getElementById("<%= hfWeightUOM.ClientID %>").value = "";
                document.getElementById("<%= hfWingspanUOM.ClientID %>").value = "";
                document.getElementById("<%= hfDefaultFlag.ClientID %>").value = "";
                $find("<%= rcbTeamEventCalenderTimes.ClientID %>").set_value("");
                $find("<%= rcbTeamEventCalenderTimes.ClientID %>").set_text("Select");
                $find("<%= rcbSpeedLabel.ClientID %>").set_value("VELOCITY");
                $find("<%= rcbSpeedLabel.ClientID %>").set_text("Velocity");
                document.getElementById("<%= lblUOMValue.ClientID %>").style.display = "none";
                document.getElementById("<%= lblSurveyValue.ClientID %>").style.display = "none";
                $find("<%= rcbUOMSetup.ClientID %>").set_visible(true);
                $find("<%= rcbUOMSetup.ClientID %>").set_value("IMPERIAL");
                $find("<%= rcbUOMSetup.ClientID %>").set_text("Imperial");
                $find("<%= rcbWellnessSurvey.ClientID %>").set_visible(true);
                $find("<%= rcbWellnessSurvey.ClientID %>").clearSelection();
                $find("<%= rtbUserName.ClientID%>").set_value("");
                $find("<%= rtbPassword.ClientID%>").set_value("");
                document.getElementById("<%= rtbPassword.ClientID%>").type = 'password';
                if (document.getElementById("<%= imgShowHidePwd.ClientID %>").getAttribute("src") == '/Picture/HidePwd.png')
                    document.getElementById("<%= imgShowHidePwd.ClientID %>").src = document.getElementById('imgShowHidePwd').src.replace("HidePwd.png", "ShowPwd.png");
                PageMethods.GetUOM("IMPERIAL", GetUOMSuccess, GetUOMFailure);
                args.set_cancel(true);
            }

            function rcbGroupNum_OnClientKeyPressing(sender, args) {
                if ((args.get_domEvent().keyCode == "38") || (args.get_domEvent().keyCode == "40")) {
                    if (sender.get_dropDownVisible() == false) {
                        sender.showDropDown();
                    }
                }
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbGroupNum_SelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find('<%= ralpSetupDefaultNExTT360.ClientID %>').show('<%= tbNExTT360Setup.ClientID %>');
                    document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_value();
                    $find("<%= rtbName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    PageMethods.GetGroupDetails(sender.get_value(), GetGroupDetailsSuccess, GetGroupDetailsFailure);
                }
            }

            function GetGroupDetailsSuccess(result) {
                var rlbGrpDetails = $find("<%= rlbGrpDetails.ClientID %>")
                if (result.split("|").length > 0) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rcbSquatType.ClientID %>").findItemByValue(result.split("|")[22]).select();
                        $find("<%= rcbSquatType.ClientID %>").set_value(result.split("|")[22]);
                        if (result.split("|")[24] != "") {
                            $find("<%= rcbTeamEventCalenderTimes.ClientID%>").findItemByValue(result.split("|")[24]).select();
                            $find("<%= rcbTeamEventCalenderTimes.ClientID%>").set_value(result.split("|")[24]);
                        }
                        else {
                            $find("<%= rcbTeamEventCalenderTimes.ClientID%>").clearSelection();
                            $find("<%= rcbTeamEventCalenderTimes.ClientID%>").set_value("");
                        }
                        if (result.split("|")[1] == "Y")
                            document.getElementById("<%= chkRobotFlag.ClientID %>").checked = true;
                        else
                            document.getElementById("<%= chkRobotFlag.ClientID %>").checked = false;
                        if (result.split("|")[23] == "Y")
                            document.getElementById("<%= cbAppViewFlag.ClientID %>").checked = true;
                        else
                            document.getElementById("<%= cbAppViewFlag.ClientID %>").checked = false;
                        if (result.split("|")[27] == "Y")
                            document.getElementById("<%= chkParentalApprovalFlag.ClientID %>").checked = true;
                        else
                            document.getElementById("<%= chkParentalApprovalFlag.ClientID %>").checked = false;

                        $find("<%= rcbSpeedLabel.ClientID %>").findItemByValue(result.split("|")[28]).select();
                        $find("<%= rcbSpeedLabel.ClientID %>").set_value(result.split("|")[28]);


                        if (result.split("|")[3] == "Y") {
                            document.getElementById("<%= lblUOMValue.ClientID %>").style.display = "none";
                            $find("<%= rcbUOMSetup.ClientID %>").set_visible(true);
                            $find("<%= rcbUOMSetup.ClientID %>").findItemByValue(result.split("|")[29]).select();
                            $find("<%= rcbUOMSetup.ClientID %>").set_value(result.split("|")[29]);
                        }
                        else {
                            if ($find("<%= rcbUOMSetup.ClientID %>") != null) {
                                $find("<%= rcbUOMSetup.ClientID %>").set_visible(false);
                            }
                            document.getElementById("<%= lblUOMValue.ClientID %>").style.display = "";
                            document.getElementById("<%= lblUOMValue.ClientID %>").innerHTML = result.split("|")[36];
                            document.getElementById("<%= hfUOM.ClientID %>").value = result.split("|")[29];
                        }

                        document.getElementById("<%= hfWeightUOM.ClientID %>").value = result.split("|")[30];
                        document.getElementById("<%= hfHeightUOM.ClientID %>").value = result.split("|")[31];
                        document.getElementById("<%= hfWingspanUOM.ClientID %>").value = result.split("|")[32];
                        document.getElementById("<%= hfDefaultFlag.ClientID %>").value = result.split("|")[3];


                        document.getElementById("<%= lblUOMWeightValue.ClientID %>").innerHTML = result.split("|")[33];
                        document.getElementById("<%= lblUOMHeightValue.ClientID %>").innerHTML = result.split("|")[34];
                        document.getElementById("<%= lblUOMWingspanValue.ClientID %>").innerHTML = result.split("|")[35];

                        if (result.split("|")[33] == "Pounds") {
                            document.getElementById("<%= lblBarbellUnits.ClientID %>").innerHTML = "lbs";
                            document.getElementById("<%= lblIncrementUnits.ClientID %>").innerHTML = "lbs";
                        }
                        if (result.split("|")[33] == "Kilograms") {
                            document.getElementById("<%= lblBarbellUnits.ClientID %>").innerHTML = "kg";
                            document.getElementById("<%= lblIncrementUnits.ClientID %>").innerHTML = "kg";
                        }

                        $find("<%= rntbBarbell.ClientID %>").set_value(result.split("|")[37]);
                        $find("<%= rntbLoadWeight.ClientID %>").set_value(result.split("|")[38]);


                        if (result.split("|")[39] != "") {
                            document.getElementById("<%= lblSurveyValue.ClientID %>").style.display = "";
                            document.getElementById("<%= lblSurveyValue.ClientID %>").innerHTML = result.split("|")[40];
                            document.getElementById("<%= hfSurvey.ClientID %>").value = result.split("|")[39];
                            $find("<%= rcbWellnessSurvey.ClientID %>").set_visible(false);
                        }
                        else {
                            document.getElementById("<%= lblSurveyValue.ClientID %>").style.display = "none";
                            $find("<%= rcbWellnessSurvey.ClientID %>").set_visible(true);

                        }

                        $find("<%= rtbUserName.ClientID%>").set_value(result.split("|")[41]);
                        $find("<%= rtbPassword.ClientID%>").set_value(result.split("|")[42]);
                        document.getElementById("<%= rtbPassword.ClientID%>").type = 'password';
                        if (document.getElementById("<%= imgShowHidePwd.ClientID %>").getAttribute("src") == '/Picture/HidePwd.png')
                            document.getElementById("<%= imgShowHidePwd.ClientID %>").src = document.getElementById('imgShowHidePwd').src.replace("HidePwd.png", "ShowPwd.png");

                        var i;
                        for (i = 0; i < result.split("|").length; i++) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(result.split("|")[i]);
                            rlbGrpDetails.trackChanges();
                            rlbGrpDetails.get_items().add(item);
                            rlbGrpDetails.commitChanges();
                        }
                    }
                    else {
                        alert(result.split("|")[0]);
                    }
                }
                $find('<%= ralpSetupDefaultNExTT360.ClientID %>').hide('<%= tbNExTT360Setup.ClientID %>');
            }

            function GetGroupDetailsFailure(result) {
                $find('<%= ralpSetupDefaultNExTT360.ClientID %>').hide('<%= tbNExTT360Setup.ClientID %>');
                alert(result.get_message());
            }

            function rcbGroupNum_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").set_value(""); // Added by Vinith C on 12/06/2019 to clear the Group comboBox
                    $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").set_text("");
                    $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").clearItems();
                    $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").clearSelection();
                    $find("<%= rtbName.ClientID %>").set_value("");
                    $find("<%= rcbSquatType.ClientID %>").set_value("NORMAL");
                    $find("<%= rcbSquatType.ClientID %>").set_text("Normal");
                    document.getElementById("<%= chkRobotFlag.ClientID %>").checked = false;
                    document.getElementById("<%= cbAppViewFlag.ClientID %>").checked = false;
                    $find("<%= rcbTeamEventCalenderTimes.ClientID%>").clearSelection();
                    $find("<%= rcbTeamEventCalenderTimes.ClientID%>").set_value("");
                    document.getElementById("<%= chkParentalApprovalFlag.ClientID %>").checked = false;
                    $find("<%= rcbTeamEventCalenderTimes.ClientID %>").set_value("");
                    $find("<%= rcbTeamEventCalenderTimes.ClientID %>").set_text("Select");
                    document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                    document.getElementById("<%= hfHeightUOM.ClientID %>").value = "";
                    document.getElementById("<%= hfWeightUOM.ClientID %>").value = "";
                    document.getElementById("<%= hfWingspanUOM.ClientID %>").value = "";
                    document.getElementById("<%= hfDefaultFlag.ClientID %>").value = "";
                    document.getElementById("<%= lblUOMValue.ClientID %>").style.display = "none";
                    document.getElementById("<%= lblSurveyValue.ClientID %>").style.display = "none";
                    $find("<%= rcbUOMSetup.ClientID %>").set_visible(true);
                    $find("<%= rcbUOMSetup.ClientID %>").set_value("IMPERIAL");
                    $find("<%= rcbUOMSetup.ClientID %>").set_text("Imperial");
                    $find("<%= rcbWellnessSurvey.ClientID %>").set_visible(true);
                    $find("<%= rcbWellnessSurvey.ClientID %>").clearSelection();
                    $find("<%= rtbUserName.ClientID%>").set_value("");
                    $find("<%= rtbPassword.ClientID%>").set_value("");
                    document.getElementById("<%= rtbPassword.ClientID%>").type = 'password';
                    if (document.getElementById("<%= imgShowHidePwd.ClientID %>").getAttribute("src") == '/Picture/HidePwd.png')
                        document.getElementById("<%= imgShowHidePwd.ClientID %>").src = document.getElementById('imgShowHidePwd').src.replace("HidePwd.png", "ShowPwd.png");
                    PageMethods.GetUOM("IMPERIAL", GetUOMSuccess, GetUOMFailure);
                }
                else {
                    if (sender._originalText != sender._cachedText) {
                        if (sender.findItemByText(sender._cachedText.toUpperCase()) != null) {
                            sender.findItemByText(sender._cachedText.toUpperCase()).select();
                        }
                        else {
                            document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                        }
                    }
                }
            }
            // ----- Added by Abinaya B on 26-Nov-2019 - For Mandatory field Changes---------// 
            function rbSaveWorkout_OnClientClicking(sender, args) {
                if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                    alert("Please select Group");
                    args.set_cancel(true);
                }
                else if ($find("<%= rntbBarbell.ClientID %>").get_value() == "" && $find("<%= rntbLoadWeight.ClientID %>").get_value() == "") {
                    alert("Please enter Barbell Weight and Load Increment Weight");
                    args.set_cancel(true);
                }
                else if ($find("<%= rntbBarbell.ClientID %>").get_value() == "") {
                    alert("Please enter Barbell Weight");
                    args.set_cancel(true);
                }
                else if ($find("<%= rntbLoadWeight.ClientID %>").get_value() == "") {
                    alert("Please enter Load Increment Weight");
                    args.set_cancel(true);
                }              
                if ($find("<%= rtbUserName.ClientID %>").get_value() == "" &&  $find("<%= rtbPassword.ClientID %>").get_value() != ""|| $find("<%= rtbUserName.ClientID %>").get_value() != "" && $find("<%= rtbPassword.ClientID %>").get_value() == "") {
                    if ($find("<%= rtbUserName.ClientID %>").get_value() == "") {
                        alert("Please enter UserName");
                        args.set_cancel(true);
                    }
                    if ($find("<%= rtbPassword.ClientID %>").get_value() == "") {
                        alert("Please enter Password");
                        args.set_cancel(true);
                    }
                }
            }
            //----- Start ----- Added by Nandhinidevi on 05-Aug-2019 - For MetricVsImperial Changes---------// 
            function rcbUOMSetup_OnClientSelectedIndexChanged(sender, args) {
                $find('<%= ralpSetupDefaultNExTT360.ClientID %>').show('<%= tbNExTT360Setup.ClientID %>');
                PageMethods.GetUOM(sender.get_value(), GetUOMSuccess, GetUOMFailure);
            }

            function GetUOMSuccess(result) {
                // Result Format --- Result|Height_uom|weight_uom|wingspan_uom ---------------------//
                // For Example   --- SUCCESS|FEET_INCHES|LBS|INCHES --------------------------------// 
                if (result.split("|").length > 0) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if ($find("<%= rcbUOMSetup.ClientID %>").get_value() == "IMPERIAL" || result.split("|")[4] == "IMPERIAL") {
                            if (result.split("|")[1] == "FEET_INCHES") {
                                document.getElementById("<%= lblUOMHeightValue.ClientID %>").innerHTML = "Feet and Inches";
                            }
                            else if (result.split("|")[1] == "FEET") {
                                document.getElementById("<%= lblUOMHeightValue.ClientID %>").innerHTML = "Feet";
                            }
                            else if (result.split("|")[1] == "INCHES") {
                                document.getElementById("<%= lblUOMHeightValue.ClientID %>").innerHTML = "Inches";
                            }
                            document.getElementById("<%= hfHeightUOM.ClientID %>").value = result.split("|")[1];
                            if (result.split("|")[2] == "LBS") {
                                document.getElementById("<%= lblUOMWeightValue.ClientID %>").innerHTML = "Pounds"
                                document.getElementById("<%= hfWeightUOM.ClientID %>").value = result.split("|")[2];
                                $find("<%= rntbBarbell.ClientID %>").set_value("45");
                                $find("<%= rntbLoadWeight.ClientID %>").set_value("5");
                                document.getElementById("<%= lblBarbellUnits.ClientID %>").innerHTML = "lbs";
                                document.getElementById("<%= lblIncrementUnits.ClientID %>").innerHTML = "lbs";
                            }
                            if (result.split("|")[3] == "INCHES") {
                                document.getElementById("<%= lblUOMWingspanValue.ClientID %>").innerHTML = "Inches";
                                document.getElementById("<%= hfWingspanUOM.ClientID %>").value = result.split("|")[3];
                            }
                        }
                        else if ($find("<%= rcbUOMSetup.ClientID %>").get_value() == "METRIC" || result.split("|")[4] == "METRIC") {
                            if (result.split("|")[1] == "CENTIMETRES") {
                                document.getElementById("<%= lblUOMHeightValue.ClientID %>").innerHTML = "Centimetres";
                                document.getElementById("<%= hfHeightUOM.ClientID %>").value = result.split("|")[1];
                            }
                            if (result.split("|")[2] == "KGS") {
                                document.getElementById("<%= lblUOMWeightValue.ClientID %>").innerHTML = "Kilograms";
                                document.getElementById("<%= hfWeightUOM.ClientID %>").value = result.split("|")[2];
                                $find("<%= rntbBarbell.ClientID %>").set_value("20");
                                $find("<%= rntbLoadWeight.ClientID %>").set_value("2");
                                document.getElementById("<%= lblBarbellUnits.ClientID %>").innerHTML = "kg";
                                document.getElementById("<%= lblIncrementUnits.ClientID %>").innerHTML = "kg";
                            }
                            if (result.split("|")[3] == "CENTIMETRES") {
                                document.getElementById("<%= lblUOMWingspanValue.ClientID %>").innerHTML = "Centimetres";
                                document.getElementById("<%= hfWingspanUOM.ClientID %>").value = result.split("|")[3];
                            }
                        }
                    }
                    else {
                        alert(result.split("|")[0]);
                    }
                }
                $find('<%= ralpSetupDefaultNExTT360.ClientID %>').hide('<%= tbNExTT360Setup.ClientID %>');
            }

            function GetUOMFailure(result) {
                $find('<%= ralpSetupDefaultNExTT360.ClientID %>').hide('<%= tbNExTT360Setup.ClientID %>');
                alert(result.get_message());
            }


            function imgShowHidePwd_Click(sender, args) {                
                if (sender.src.match("ShowPwd")) {
                    document.getElementById("<%= rtbPassword.ClientID%>").type = 'text';                   
                    sender.src = "/Picture/HidePwd.png";
                    sender.title = "To Hide Password";
                }
                else {
                    document.getElementById("<%= rtbPassword.ClientID%>").type = 'password';                    
                    sender.src = "/Picture/ShowPwd.png";
                    sender.title = "To Show Password";
                }
                return false;
            }

            //----------------------------------------End--------------------------------------------//

        </script>
    </telerik:RadScriptBlock>
    <form id="frmSetupDefaultNExTT360" runat="server">
        <telerik:RadScriptManager ID="rsmSetupDefaultNExTT360" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpSetupDefaultNExTT360" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramSetupDefaultNExTT360" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tbNExTT360Setup">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tbNExTT360Setup" LoadingPanelID="ralpSetupDefaultNExTT360" />
                        <telerik:AjaxUpdatedControl ControlID="tdGroup" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblSetupDefaultNExTT360">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tbNExTT360Setup" LoadingPanelID="ralpSetupDefaultNExTT360" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tbWorkoutSetup">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tbNExTT360Setup" LoadingPanelID="ralpSetupDefaultNExTT360" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <div>
            <table id="tbNExTT360Setup" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsNExTT360" runat="server" MultiPageID="rmpNExTT360" AutoPostBack="true" OnClientTabSelected="rtsNExTT360_OnClientTabSelected"
                            SelectedIndex="0" Width="100%">
                            <Tabs>
                                <telerik:RadTab Value="NExTT360Setup" PageViewID="rpvNExTT360Setup" Text="KONGiQ Setup">
                                </telerik:RadTab>
                                <telerik:RadTab Selected="true" runat="server" Value="WORKOUT_SETUP" PageViewID="rpvWorkoutSetup" Text="Group Setup">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmpNExTT360" Width="100%" runat="server" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvNExTT360Setup" Width="100%" runat="server">
                                <table id="tblSetupDefaultNExTT360" runat="server" cellspacing="0" cellpadding="0"
                                    style="margin-left: 0px;" width="100%">
                                    <tr>
                                        <td>
                                            <table width="500px">
                                                <tr>
                                                    <td>
                                                        <table width="280px">
                                                            <tr>
                                                                <td valign="top" style="width: 150px; height: 12px;">
                                                                    <asp:CheckBox ID="cbSirenFlag" runat="server" Text="Expired Time Siren" />
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top" style="width: 250px; height: 12px;">
                                                                    <asp:CheckBox ID="cbTimeoutFlag" runat="server" Text="Expired Time Picture" />
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top" style="width: 250px; height: 12px;">
                                                                    <asp:CheckBox ID="cbDesktopFlag" runat="server" Text="Update Wallpaper at KONGiQ startup?" />
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top" style="width: 200px; padding-left: 6px; height: 12px; display: none;">
                                                                    <asp:Label ID="lblWeightDisplay" runat="server" Text="Weight Display: &nbsp;"></asp:Label>
                                                                    <telerik:RadComboBox ID="rcbWeightDisplay" runat="server" AppendDataBoundItems="True"
                                                                        MarkFirstMatch="True" Width="140px" DropDownWidth="140px" OnClientSelectedIndexChanged="rcbWeightDisplay_OnClientSelectedIndexChanged">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem Text="One Side Weight" Value="ONE_SIDE_WGT" Selected="true" />
                                                                            <telerik:RadComboBoxItem Text="Total Weight" Value="TOTAL_WGT" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top" style="height: 12px; padding-left: 6px;">
                                                                    <asp:Label ID="lblForceVelocity" runat="server" Text="Default Velocity/Force Display :&nbsp;"></asp:Label>
                                                                    <telerik:RadComboBox ID="rcbForeVelocity" runat="server" AppendDataBoundItems="True"
                                                                        MarkFirstMatch="True" Width="75px" DropDownWidth="70px">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem Text="Peak" Value="PEAK" Selected="true" />
                                                                            <telerik:RadComboBoxItem Text="Average" Value="AVG" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                    <td>
                                                        <table width="150px">
                                                            <tr id="trsiren" runat="server">
                                                                <td style="width: 150px; border-left: 0px;" align="right" valign="top" id="tdSiren"
                                                                    runat="server">
                                                                    <div style="border-color: Black; border-width: 0px; border-style: solid; width: 70px; height: 70px; vertical-align: middle; white-space: nowrap;"
                                                                        align="center" class="item">
                                                                        <a href="#" style="margin-top: 4px; border: 0px" runat="server" id="a1">
                                                                            <asp:ImageButton ID="ImgPlay" ToolTip="Download to play" runat="server" Width="70px"
                                                                                Height="70px" Style="display: none;" ImageUrl="~/Picture/playbutton.png" OnClientClick="return ImgPlay_OnClientClick(this);" />
                                                                            <span class="play" id="span1"></span></a>
                                                                    </div>
                                                                    <div align="left" style="width: 75px;" id="div1">
                                                                        <span id="span2">
                                                                            <telerik:RadAsyncUpload ID="rauSirenFile" runat="server" AllowedFileExtensions=".wav"
                                                                                MaxFileSize="512000" MaxFileInputsCount="1" OnClientValidationFailed="rauSirenFileAttachment_OnClientFileUploadFailed"
                                                                                Width="120px" OnClientFileUploaded="SirenFileUploaded" Localization-Remove=""
                                                                                Localization-Select="Change Siren" Style="background: none;" EnableFileInputSkinning="false"
                                                                                ToolTip="Click to upload Siren">
                                                                            </telerik:RadAsyncUpload>
                                                                        </span>
                                                                    </div>
                                                                    <asp:ImageButton ID="imgSirenbtn" runat="server" ImageUrl="~/Picture/playbutton.png"
                                                                        OnClick="imgSirenbtn_Click" OnClientClick="return imgSirenbtn_OnClientClick(this);"
                                                                        Style="display: none;" ImageAlign="Middle" ToolTip="Save Photo" />
                                                                    <asp:Label ID="lblsiren" runat="server" Font-Bold="true" Font-Size="8pt" Font-Names="Verdana"
                                                                        ForeColor="Red"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                    <td style="width: 150px">
                                                        <table width="150px">
                                                            <tr id="trpoto" runat="server">
                                                                <td style="width: 150px; border-left: 0px;" align="center" valign="top" id="tdStuImage"
                                                                    runat="server">
                                                                    <div style="border-color: Black; border-width: 1px; border-style: solid; width: 70px; height: 70px; vertical-align: middle; white-space: nowrap;"
                                                                        align="left" class="item">
                                                                        <a href="#" style="margin-top: 4px; border: 0px" runat="server" id="aDelete">
                                                                            <telerik:RadBinaryImage ID="rbiImgTimeoutImage" runat="server" Height="60" Width="70"
                                                                                AutoAdjustImageControlSize="false" />
                                                                            <span class="play" id="spanDelImage"></span></a>
                                                                    </div>
                                                                    <div align="right" style="width: 120px;" id="divUpload">
                                                                        <span id="spanUpload">
                                                                            <telerik:RadAsyncUpload ID="rauTimeoutImage" runat="server" AllowedFileExtensions=".gif,.bmp,.dib,.jpg,.jpeg,.jpe,.jfif,.png,.tif,.tiff,.ico"
                                                                                AllowedMimeTypes="image/gif,image/bmp,image/x-windows-bmp,image/jpeg,image/pjpeg,image/png,image/x-png,image/tiff,image/x-tiff,image/x-icon"
                                                                                MaxFileSize="512000" MaxFileInputsCount="1" OnClientValidationFailed="rauTimeoutImage_OnClientFileUploadFailed"
                                                                                Width="120px" OnClientFileUploaded="FileUploaded" Localization-Remove="" Localization-Select="Change Timeout Picture"
                                                                                Style="background: none;" ToolTip="Click to upload Timeout Picture" EnableFileInputSkinning="false">
                                                                            </telerik:RadAsyncUpload>
                                                                        </span>
                                                                    </div>
                                                                    <asp:ImageButton ID="imgBtn" runat="server" ImageUrl="~/Picture/Update.gif" OnClick="imgBtn_Click"
                                                                        Style="display: none;" ImageAlign="Middle" ToolTip="Save Photo" />
                                                                    <asp:Label ID="lblUploadErr" runat="server" Font-Bold="true" Font-Size="8pt" Font-Names="Verdana"
                                                                        ForeColor="Red"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                    <td>
                                                        <table width="150px">
                                                            <tr id="trNExTT360Logo" runat="server">
                                                                <td style="width: 150px; border-left: 0px;" align="left" valign="top" id="tdNExTT360Logo"
                                                                    runat="server">
                                                                    <div style="border-color: Black; border-width: 1px; border-style: solid; width: 70px; height: 70px; vertical-align: middle; white-space: nowrap;"
                                                                        align="center" class="item">
                                                                        <a href="#" style="margin-top: 4px; border: 0px" runat="server" id="a2">
                                                                            <telerik:RadBinaryImage ID="rbiNExTT360Logo" runat="server" Height="60" Width="60"
                                                                                AutoAdjustImageControlSize="false" />
                                                                            <span class="play" id="spanDelNExTT360Logo"></span></a>
                                                                    </div>
                                                                    <div align="left" style="width: 30px;" id="div2">
                                                                        <span id="span4">
                                                                            <telerik:RadAsyncUpload ID="rauNExTT360Logo" runat="server" AllowedFileExtensions=".gif,.bmp,.dib,.jpg,.jpeg,.jpe,.jfif,.png,.tif,.tiff,.ico"
                                                                                AllowedMimeTypes="image/gif,image/bmp,image/x-windows-bmp,image/jpeg,image/pjpeg,image/png,image/x-png,image/tiff,image/x-tiff,image/x-icon"
                                                                                MaxFileSize="1024000" MaxFileInputsCount="1" Width="100px" OnClientValidationFailed="rauNExTT360Logo_OnClientFileUploadFailed" Localization-Remove=""
                                                                                Localization-Select="Change Logo" Style="background: none;" EnableFileInputSkinning="false" OnClientFileUploaded="rauNExTT360Logo_FileUploaded"
                                                                                ToolTip="Click to upload Logo">
                                                                            </telerik:RadAsyncUpload>
                                                                        </span>
                                                                    </div>
                                                                    <asp:ImageButton ID="imgLogo" runat="server" ImageUrl="~/Picture/Update.gif" OnClick="imgLogo_Click"
                                                                        Style="display: none;" ImageAlign="Middle" ToolTip="Save Photo" />
                                                                    <asp:Label ID="lblUploadLogoErr" runat="server" Font-Bold="true" Font-Size="8pt" Font-Names="Verdana"
                                                                        ForeColor="Red"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td align="center" class="clsHeadTxt" style="height: 10px;">
                                                        <asp:Label ID="lblnext360" runat="server" Text="Color Settings" Width="740px">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table id="tblscreensettings" runat="server" style="margin-left: 0px;">
                                                <tr>
                                                    <td valign="top" style="height: 10px; padding-left: 85px;">
                                                        <asp:Label ID="lblForeground" runat="server" Text="Foreground" Width="135px">
                                                        </asp:Label>
                                                        <asp:Label ID="lblBackground" runat="server" Text="Background">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <table width="740px">
                                                            <tr>
                                                                <td style="width: 320px; height: 300px;">
                                                                    <table style="padding-left: 10px;">
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 300px;" class="clsBorderTd">
                                                                                <table>
                                                                                    <tr align="center" valign="middle" style="height: 35px">
                                                                                        <td valign="middle" style="padding-left: 70px;">
                                                                                            <telerik:RadColorPicker ID="rcpAthNameForeCol" RenderMode="Lightweight" runat="server"
                                                                                                ShowIcon="true" Visible="true" PaletteModes="All" CssClass="ColorPickerPreview"
                                                                                                KeepInScreenBounds="true" AutoPostBack="true" OnColorChanged="rcpAthNameForeCol_ColorChanged">
                                                                                            </telerik:RadColorPicker>
                                                                                        </td>
                                                                                        <td valign="middle" style="padding-left: 70px;">
                                                                                            <telerik:RadColorPicker ID="rcpAthNameBackCol" RenderMode="Lightweight" runat="server"
                                                                                                ShowIcon="true" Visible="true" PaletteModes="All" CssClass="ColorPickerPreview"
                                                                                                KeepInScreenBounds="true" AutoPostBack="true" OnColorChanged="rcpAthNameBackCol_ColorChanged">
                                                                                            </telerik:RadColorPicker>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </td>
                                                                        </tr>
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 300px;" class="clsBorderTd">
                                                                                <table>
                                                                                    <tr align="center" valign="middle" style="height: 20px">
                                                                                        <td valign="middle" style="padding-left: 70px;">
                                                                                            <telerik:RadColorPicker ID="rcpTrainingForeClr" RenderMode="Lightweight" runat="server"
                                                                                                ShowIcon="true" Visible="true" PaletteModes="All" CssClass="ColorPickerPreview"
                                                                                                KeepInScreenBounds="true" AutoPostBack="true" OnColorChanged="rcpTrainingForeClr_ColorChanged">
                                                                                            </telerik:RadColorPicker>
                                                                                        </td>
                                                                                        <td valign="middle" style="padding-left: 70px;">
                                                                                            <telerik:RadColorPicker ID="rcpTrainingBackClr" RenderMode="Lightweight" runat="server"
                                                                                                ShowIcon="true" Visible="true" PaletteModes="All" CssClass="ColorPickerPreview"
                                                                                                KeepInScreenBounds="true" AutoPostBack="true" OnColorChanged="rcpTrainingBackClr_ColorChanged">
                                                                                            </telerik:RadColorPicker>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </td>
                                                                        </tr>
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 300px; height: 60px;" class="clsBorderTd">
                                                                                <table>
                                                                                    <tr align="center" valign="middle" style="height: 45px">
                                                                                        <td valign="middle" style="padding-left: 70px;">
                                                                                            <telerik:RadColorPicker ID="rcpVelForceForeClr" RenderMode="Lightweight" runat="server"
                                                                                                ShowIcon="true" PaletteModes="All" CssClass="ColorPickerPreview" KeepInScreenBounds="true"
                                                                                                AutoPostBack="true" OnColorChanged="rcpVelForceForeClr_ColorChanged">
                                                                                            </telerik:RadColorPicker>
                                                                                        </td>
                                                                                        <td valign="middle" style="padding-left: 70px;">
                                                                                            <telerik:RadColorPicker ID="rcpVelForceBackClr" RenderMode="Lightweight" runat="server"
                                                                                                ShowIcon="true" PaletteModes="All" CssClass="ColorPickerPreview" KeepInScreenBounds="true"
                                                                                                AutoPostBack="true" OnColorChanged="rcpVelForceBackClr_ColorChanged">
                                                                                            </telerik:RadColorPicker>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </td>
                                                                        </tr>
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 300px; height: 70px" class="clsBorderTd">
                                                                                <table>
                                                                                    <tr align="center" valign="middle" style="height: 45px">
                                                                                        <td valign="middle" style="padding-left: 70px;">
                                                                                            <telerik:RadColorPicker ID="rcpsetsforeClr" RenderMode="Lightweight" runat="server"
                                                                                                ShowIcon="true" PaletteModes="All" CssClass="ColorPickerPreview" KeepInScreenBounds="true"
                                                                                                AutoPostBack="true" OnColorChanged="rcpsetsforeClr_ColorChanged">
                                                                                            </telerik:RadColorPicker>
                                                                                        </td>
                                                                                        <td valign="middle" style="padding-left: 70px;">
                                                                                            <telerik:RadColorPicker ID="rcpsetsBackClr" RenderMode="Lightweight" runat="server"
                                                                                                ShowIcon="true" Visible="true" PaletteModes="All" CssClass="ColorPickerPreview"
                                                                                                KeepInScreenBounds="true" AutoPostBack="true" OnColorChanged="rcpsetsBackClr_ColorChanged">
                                                                                            </telerik:RadColorPicker>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </td>
                                                                        </tr>
                                                                        <tr>
                                                                            <td style="white-space: nowrap; width: 300px; height: 65px;" class="clsBorderTd">
                                                                                <table>
                                                                                    <tr align="center" valign="middle" style="height: 60px">
                                                                                        <td valign="middle" style="padding-left: 70px;">
                                                                                            <telerik:RadColorPicker ID="rcpLoadWeightForeClr" RenderMode="Lightweight" runat="server"
                                                                                                ShowIcon="true" Visible="true" PaletteModes="All" CssClass="ColorPickerPreview"
                                                                                                KeepInScreenBounds="true" AutoPostBack="true" OnColorChanged="rcpLoadWeightForeClr_ColorChanged">
                                                                                            </telerik:RadColorPicker>
                                                                                        </td>
                                                                                        <td valign="middle" style="padding-left: 70px;">
                                                                                            <telerik:RadColorPicker ID="rcpLoadWeightBackClr" RenderMode="Lightweight" runat="server"
                                                                                                ShowIcon="true" Visible="true" PaletteModes="All" CssClass="ColorPickerPreview"
                                                                                                KeepInScreenBounds="true" AutoPostBack="true" OnColorChanged="rcpLoadWeightBackClr_ColorChanged">
                                                                                            </telerik:RadColorPicker>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                                <td style="width: 300px; height: 300px;">
                                                                    <asp:PlaceHolder ID="phPreview" runat="server">
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 360px; height: 300px; background: black;">
                                                                                    <table id="tblPreview" width="360px">
                                                                                        <tr>
                                                                                            <td align="center" style="width: 360px;">
                                                                                                <asp:TextBox ID="tbAthName" ReadOnly="true" class="AS_td_box" runat="server" Text="JOHN BELL"
                                                                                                    Style="text-align: center" BorderColor="Transparent" Height="30px" Width="98%"
                                                                                                    onkeydown="return txtSearch_onkeydown(this,event)"></asp:TextBox>
                                                                                            </td>
                                                                                        </tr>
                                                                                        <tr>
                                                                                            <td align="center" style="width: 360px;">
                                                                                                <asp:TextBox ID="tbExercise" ReadOnly="true" class="AS_td_box" runat="server" Text=" BLOCK CLEAN (2Chains)  --  Warm Up - 1 "
                                                                                                    BorderColor="Transparent" Height="20px" Width="98%" onkeydown="return txtSearch_onkeydown(this,event)"></asp:TextBox>
                                                                                                <asp:TextBox ID="tbmaxcurrent" ReadOnly="true" class="AS_td_box" runat="server" Text=" Max : 200 lbs     Current : 185 lbs (93%)"
                                                                                                    BorderColor="Transparent" Height="20px" Width="98%" onkeydown="return txtSearch_onkeydown(this,event)"></asp:TextBox>
                                                                                            </td>
                                                                                        </tr>
                                                                                        <tr>
                                                                                            <td align="center" style="width: 360px;">
                                                                                                <asp:TextBox ID="tbworkpwr" ReadOnly="true" class="power_td_box" runat="server" Text="Velocity :        Force : "
                                                                                                    Style="text-align: center" BorderColor="Transparent" Height="40px" Width="98%"
                                                                                                    onkeydown="return txtSearch_onkeydown(this,event)"></asp:TextBox>
                                                                                            </td>
                                                                                        </tr>
                                                                                        <tr>
                                                                                            <td align="center" style="width: 360px;">
                                                                                                <asp:TextBox ID="tbsetsreps" ReadOnly="true" class="sets_td_box" runat="server" Text="  Sets                    Reps"
                                                                                                    Style="text-align: center" BorderColor="Transparent" Height="20px" Width="98%"
                                                                                                    onkeydown="return txtSearch_onkeydown(this,event)"></asp:TextBox>
                                                                                                <asp:TextBox ID="tbsetrepcount" ReadOnly="true" class="count_td_box" runat="server"
                                                                                                    Style="text-align: center" Text=" 1/1      0/2" BorderColor="Transparent" Height="45px"
                                                                                                    Width="98%" onkeydown="return txtSearch_onkeydown(this,event)"></asp:TextBox>
                                                                                            </td>
                                                                                        </tr>
                                                                                        <tr>
                                                                                            <td align="center" style="width: 360px;">
                                                                                                <asp:TextBox ID="tbload" ReadOnly="true" class="load_td_box" runat="server" BorderColor="Transparent"
                                                                                                    Height="20px" Width="98%" onkeydown="return txtSearch_onkeydown(this,event)"></asp:TextBox>
                                                                                                <asp:TextBox ID="tbweight" ReadOnly="true" class="weight_td_box" runat="server" Text="105 lbs"
                                                                                                    BorderColor="Transparent" Height="40px" Width="98%" onkeydown="return txtSearch_onkeydown(this,event)"></asp:TextBox>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </asp:PlaceHolder>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <table width="720px">
                                                            <tr>
                                                                <td style="white-space: nowrap; width: 720px; height: 20px;" align="center">
                                                                    <telerik:RadButton ID="rbSave" runat="server" Text="Save">
                                                                    </telerik:RadButton>
                                                                    &nbsp;
                                                    <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" OnClick="rbCancel_OnClick">
                                                    </telerik:RadButton>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="center">
                                            <asp:Label ID="lblnxt_360_grp_set_id" runat="server" Font-Bold="True" Font-Names="Segoe UI"
                                                Font-Size="Medium" ForeColor="Red" Style="display: none"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvWorkoutSetup" Width="100%" runat="server">
                                <table id="tbWorkoutSetup" runat="server">
                                    <tr>
                                        <td valign="top" style="width: 75px; padding-top: 13px;">
                                            <asp:Label ID="lblGroup" runat="server" Text="Group : "></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 175px; padding-top: 10px;">
                                            <table id="tbGroups" runat="server">
                                                <tr>
                                                    <td width="165px" align="left">
                                                        <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>

                                        <td valign="top" style="width: 50px; padding-top: 13px;">
                                            <asp:Label ID="lblGrpName" runat="server" Text="Name : "></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 330px; padding-top: 13px;">
                                            <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 75px; padding-top: 5px;">
                                            <asp:Label ID="lblSquatType" runat="server" Text="Squat Type : "></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 120px;">
                                            <table id="tblCkeck" runat="server">
                                                <tr>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbSquatType" runat="server" AppendDataBoundItems="True"
                                                            MarkFirstMatch="True" Width="100px" DropDownWidth="100px" TabIndex="2">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="Normal" Value="NORMAL" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Too Close" Value="TOO_CLOSE" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td valign="top" style="width: 75px; padding-top: 3px" colspan="2">
                                            <asp:Label ID="lblTeamEventCalenderTimes" runat="server" Text="  Event Calendar Start Time : "></asp:Label>
                                            <telerik:RadComboBox ID="rcbTeamEventCalenderTimes" runat="server" AppendDataBoundItems="True" EmptyMessage="Select" Height="200"
                                                MarkFirstMatch="True" Width="100px" DropDownWidth="100px" TabIndex="3">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="Select" Value="" />
                                                    <telerik:RadComboBoxItem Text="12:00 am" Value="0" />
                                                    <telerik:RadComboBoxItem Text="01:00 am" Value="1" />
                                                    <telerik:RadComboBoxItem Text="02:00 am" Value="2" />
                                                    <telerik:RadComboBoxItem Text="03:00 am" Value="3" />
                                                    <telerik:RadComboBoxItem Text="04:00 am" Value="4" />
                                                    <telerik:RadComboBoxItem Text="05:00 am" Value="5" />
                                                    <telerik:RadComboBoxItem Text="06:00 am" Value="6" />
                                                    <telerik:RadComboBoxItem Text="07:00 am" Value="7" />
                                                    <telerik:RadComboBoxItem Text="08:00 am" Value="8" />
                                                    <telerik:RadComboBoxItem Text="09:00 am" Value="9" />
                                                    <telerik:RadComboBoxItem Text="10:00 am" Value="10" />
                                                    <telerik:RadComboBoxItem Text="11:00 am" Value="11" />
                                                    <telerik:RadComboBoxItem Text="12:00 pm" Value="12" />
                                                    <telerik:RadComboBoxItem Text="01:00 pm" Value="13" />
                                                    <telerik:RadComboBoxItem Text="02:00 pm" Value="14" />
                                                    <telerik:RadComboBoxItem Text="03:00 pm" Value="15" />
                                                    <telerik:RadComboBoxItem Text="04:00 pm" Value="16" />
                                                    <telerik:RadComboBoxItem Text="05:00 pm" Value="17" />
                                                    <telerik:RadComboBoxItem Text="06:00 pm" Value="18" />
                                                    <telerik:RadComboBoxItem Text="07:00 pm" Value="19" />
                                                    <telerik:RadComboBoxItem Text="08:00 pm" Value="20" />
                                                    <telerik:RadComboBoxItem Text="09:00 pm" Value="21" />
                                                    <telerik:RadComboBoxItem Text="10:00 pm" Value="22" />
                                                    <telerik:RadComboBoxItem Text="11:00 pm" Value="23" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblSpeedLabel" runat="server" Text="Speed Label :"></asp:Label>
                                        </td>
                                        <td valign="top" style="padding-left: 5px">
                                            <telerik:RadComboBox ID="rcbSpeedLabel" runat="server" Width="130px" MarkFirstMatch="true" TabIndex="4">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="Velocity" Value="VELOCITY" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Bar Speed (m/s)" Value="BAR_SPEED" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" style="padding-top: 2px">
                                            <asp:Label ID="lblWellnessSurvey" runat="server" Text=" Survey : "></asp:Label>
                                        </td>
                                        <td valign="top" style="padding-top: 2px" colspan="2">
                                            <telerik:RadComboBox ID="rcbWellnessSurvey" runat="server" Width="100px" MarkFirstMatch="true"
                                                TabIndex="5" EmptyMessage="Select">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="App Only" Value="APP_ONLY" />
                                                    <telerik:RadComboBoxItem Text="Kiosk Only" Value="KIOSK_ONLY" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblSurveyValue" runat="server" Style="display: none" SkinID="NoBold"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 170px;" colspan="4">
                                            <asp:CheckBox ID="chkRobotFlag" runat="server" Text="Tilt robot present" TabIndex="6" />
                                            &nbsp;  &nbsp;  
                                            <asp:CheckBox ID="cbAppViewFlag" runat="server" Text="Allow athlete to view app?" TabIndex="7" />
                                            &nbsp; &nbsp;  
                                            <asp:CheckBox ID="chkParentalApprovalFlag" runat="server" Text="Parental approval required?" TabIndex="8" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="4">
                                            <fieldset>
                                                <legend>
                                                    <asp:Label ID="lblUOMHeader" runat="server" Text="Unit of Measurement"></asp:Label>
                                                </legend>
                                                <table>
                                                    <tr>
                                                        <td style="width: 200px;">
                                                            <asp:Label ID="lblUOMSetup" runat="server" Text="Preferred Unit of Measurement :"></asp:Label>
                                                        </td>
                                                        <td style="width: 70px;">
                                                            <telerik:RadComboBox ID="rcbUOMSetup" runat="server" AppendDataBoundItems="True" TabIndex="9"
                                                                MarkFirstMatch="True" Width="100px" DropDownWidth="100px" OnClientSelectedIndexChanged="rcbUOMSetup_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="Imperial" Value="IMPERIAL" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Metric" Value="METRIC" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblUOMValue" runat="server" Style="display: none" SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table>
                                                    <tr valign="middle" style="height: 30px;">
                                                        <td style="width: 50px;">
                                                            <asp:Label ID="lblUOMWeight" runat="server" Text="Weight :" Width="60px"></asp:Label>
                                                        </td>
                                                        <td style="width: 115px;">
                                                            <asp:Label ID="lblUOMWeightValue" SkinID="NoBold" runat="server" Font-Bold="false"></asp:Label>
                                                        </td>
                                                        <td style="width: 70px;">
                                                            <asp:Label ID="lblUOMHeight" runat="server" Text="Height :"></asp:Label>
                                                        </td>
                                                        <td style="width: 110px;">
                                                            <asp:Label ID="lblUOMHeightValue" SkinID="NoBold" runat="server" Font-Bold="false"></asp:Label>
                                                        </td>
                                                        <td style="width: 70px;">
                                                            <asp:Label ID="lblUOMWingspan" runat="server" Text="Wingspan :"></asp:Label>
                                                        </td>
                                                        <td style="width: 120px;">
                                                            <asp:Label ID="lblUOMWingspanValue" runat="server" Font-Bold="false" SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table>
                                                    <tr>
                                                        <td style="width: 95px;">
                                                            <asp:Label ID="lblBarbellwgt" runat="server" Text="Barbell Weight :"></asp:Label>
                                                        </td>
                                                        <td style="width: 80px;">
                                                            <telerik:RadNumericTextBox ID="rntbBarbell" runat="server" Width="50px"
                                                                MaxLength="6" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                Style="text-align: right" TabIndex="10">
                                                                <NumberFormat AllowRounding="false" DecimalDigits="2" DecimalSeparator="." />
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblBarbellUnits" runat="server" Font-Bold="false" SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td style="width: 165px;" colspan="1">
                                                            <asp:Label ID="lblLoadwgt" runat="server" Text="Load Increment Weight :"></asp:Label>
                                                        </td>
                                                        <td style="width: 70px;">
                                                            <telerik:RadNumericTextBox ID="rntbLoadWeight" runat="server" Width="50px"
                                                                DataType="Double" MaxLength="6" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                NumberFormat-DecimalDigits="0" Style="text-align: right" TabIndex="11">
                                                                <NumberFormat AllowRounding="false" DecimalDigits="2" DecimalSeparator="." />
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblIncrementUnits" runat="server" Font-Bold="false" SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </fieldset>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="4">
                                            <fieldset>
                                                <legend>
                                                    <asp:Label ID="lblKongiqMov" runat="server" Text="KONGiQ Movement"></asp:Label>
                                                </legend>
                                                <table>
                                                    <tr>
                                                        <td style="width: 70px;">
                                                            <asp:Label ID="lblUserName" runat="server" Text="UserName : "></asp:Label>
                                                        </td>
                                                        <td style="width: 230px;">
                                                            <telerik:RadTextBox ID="rtbUserName" runat="server" Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="12" MaxLength="20">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                        <td style="width: 65px;">
                                                            <asp:Label ID="lblPassword" runat="server" Text="Password : "></asp:Label>
                                                        </td>
                                                        <td style="width: 210px;" >
                                                            <telerik:RadTextBox ID="rtbPassword" oncopy="return false" AutoCompleteType="Disabled"
                                                                onpaste="return false" oncut="return false" Width="200px" autocomplete="off"
                                                                runat="server" TabIndex="13" MaxLength="20">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                        <td id="tdShowHidePwd" align="left" runat="server">
                                                            <asp:ImageButton ID="imgShowHidePwd" runat="server" Height="25px" ImageUrl="~/Picture/ShowPwd.png" Style="cursor: pointer;"
                                                                OnClientClick="return imgShowHidePwd_Click(this);" TabIndex="14" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </fieldset>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="4" align="center" style="padding-top: 20px;">
                                            <telerik:RadButton ID="rbSaveWorkout" runat="server" Text="Save" ValidationGroup="Group"
                                                OnClientClicking="rbSaveWorkout_OnClientClicking" TabIndex="15">
                                            </telerik:RadButton>
                                            &nbsp;
                                        <telerik:RadButton ID="rbCancelWorkout" runat="server" Text="Cancel"
                                            OnClientClicking="rbCancelWorkout_OnClientClicking" AutoPostBack="false" TabIndex="16">
                                        </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfGroupId" runat="server" />
            <asp:HiddenField ID="hfTimeoutImgFileName" runat="server" />
            <asp:HiddenField ID="hfTimeoutSireFile" runat="server" />
            <asp:HiddenField ID="hfNExTT360Logo" runat="server" />
            <asp:HiddenField ID="hfHeightUOM" runat="server" />
            <asp:HiddenField ID="hfWeightUOM" runat="server" />
            <asp:HiddenField ID="hfWingspanUOM" runat="server" />
            <asp:HiddenField ID="hfDefaultFlag" runat="server" />
            <asp:HiddenField ID="hfUOM" runat="server" />
            <asp:HiddenField ID="hfSurvey" runat="server" />
            <asp:Button ID="btnHiddenBtn" runat="server" Style="display: none" />
            <telerik:RadListBox ID="rlbGrpDetails" runat="server" Style="display: none" />
        </div>
    </form>
</body>
</html>
