<%@ Page Language="VB" AutoEventWireup="false" CodeFile="TestGeneralList.aspx.vb"
    Inherits="ADS_TestGeneralList" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .RadButton_WebBlue .rbDecorated {
            width: 60px;
            padding-left: 0px;
            padding-right: 0px;
        }

        .SmallCheckbox input {
            width: 18px;
            height: 12px;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <telerik:RadScriptManager ID="rsmTestGeneralList" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpTest" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramTest" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblTest">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblTest" LoadingPanelID="ralpTest" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbTestGeneralList" runat="server">
                <script type="text/javascript" language="javascript">
                    var Testmode = "";
                    function pageLoad() {
                        $find("<%= rgSportTest.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgSportTest.ClientID%>").get_element(), "lnkSportTestClearFilter").style.display = "none";
                        $telerik.findElement($find("<%= rgSportTest.ClientID%>").get_element(), "lnkSportTestShowHideFilter").innerHTML = "Show Filter";
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });                       
                    }

                    function RedirectToWelcomeScreen() {                        
                        var url = location.href;
                        var urlparts = url.split("/");
                        var refloc = '';
                        if (urlparts[2].substr(9, 1) == ":") {
                            refloc = "/" + urlparts[3];
                        }
                        window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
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

                    function rtsTestGeneralList_OnClientTabSelected(sender, args) {
                        rgTestGeneralList_OnGridCreated($find("<%= rgTest.ClientID %>"), "");
                        var SelTab = sender.get_selectedTab().get_value();
                        if (SelTab == "SPORT_TEST")
                            if ($find("<%= rcbSportList.CLientID %>").get_value() == "") {
                                BindSportTestEmptyGrid();
                            }
                            else {
                                BindSportTest();
                            }
                    }

                    var BrowserWinHeight = "";
                    function BrowserHeight() {
                        if (typeof (window.innerWidth) == 'number') {
                            //Non-IE                  
                            BrowserWinHeight = window.innerHeight;
                            browserWinWidth = window.innerWidth;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            //IE 6+ in 'standards compliant mode'                   
                            BrowserWinHeight = document.documentElement.clientHeight;
                            browserWinWidth = document.documentElement.clientWidth;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            //IE 4 compatible                  
                            BrowserWinHeight = document.body.clientHeight;
                            browserWinWidth = document.body.clientWidth;
                        }
                    }

                    function rgTestGeneralList_OnGridCreated(sender, args) {
                        BrowserHeight();
                        var decidedHt = BrowserWinHeight * 0.70;
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (scrollArea != null) {
                            if (decidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 0 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = decidedHt + "px";
                                sender.GridHeaderDiv.style.marginRight = "17px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                                scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                            }
                        }
                    }

                    function rgSportTest_OnGridCreated(sender, args) {
                        BrowserHeight();
                        var scrollArea = sender.GridDataDiv;
                        var decidedHt = BrowserWinHeight * 0.60;
                        if (scrollArea != null) {
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            if (decidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 0 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = decidedHt + "px";
                                sender.GridHeaderDiv.style.marginRight = "17px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                             if (sender.get_masterTableView().get_selectedItems().length > 0) {
                                scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                            }
                        }
                    }

                    function rgTestForSport_OnGridCreated(sender, args) {
                        BrowserHeight();
                        var rwSportTest = $find("<%= rwSportTest.ClientID %>")
                        var decidedHt = (BrowserWinHeight - 100) * 0.68;
                        if (sender != null) {
                            var scrollArea = sender.GridDataDiv;
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            if (decidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 0 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = decidedHt + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                        if (rwSportTest != null) {
                            rwSportTest.set_height(document.getElementById("<%= tblTestForSport.ClientID %>").clientHeight + 73 + "px");
                        }
                    }

                    function rgTest_OnCommand(sender, args) {                         
                        if (args.get_commandName() == "Edit") {
                            args.set_cancel(true);
                            Testmode = "UPDATE";
                            var MasterTableView = sender.get_masterTableView();
                            var editedIndex = args.get_commandArgument();
                            var CondTestID = MasterTableView.get_dataItems()[editedIndex].getDataKeyValue("cond_test_id");
                            MasterTableView.clearSelectedItems();
                            MasterTableView.get_dataItems()[editedIndex].set_selected(true);
                            var Code = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("Code");
                            var Test_Description = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("Test_Description");
                            var Trackable_Source = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("trackable_source");
                            var imperialUOMID = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("imperialUOMID");
                            var metricUOMID = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("metricUOMID");
                            var Unit_Of_Measurement = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("unit_of_measurement");
                            var Result_Format_UOM = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("result_format_uom");
                            var Result_Format_Decimal = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("result_format_decimals");
                            var Result_RoundOff_Type = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("result_roundoff_type");
                            var Intensity_weight_lbs = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("Intensity_weight_lbs");
                            var category_desc = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("category_desc");
                            var test_cat_id = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("test_cat_id");
                            var test_display_seq = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("test_display_seq");
                            var Sets_Reps_Needed_Flag = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("Sets_Reps_Needed_Flag");
                            var Measure_Maximum_Flag = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("Measure_Maximum_Flag");
                            var Multi_Reps_Flag = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("Multi_Reps_Flag");
                            var Dtl_Exists_Flag = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("Dtl_Exists_Flag");
                            var Requires_weight_flag = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("Requires_weight_flag");
                            var ParentCondTestID = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("parent_cond_test_id");
                            var Parent_Cond_Test = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("Parent_Cond_Test");
                            var Video_Allowed_Flag = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("Video_Allowed_Flag");
                            var Metric_UOM = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("metric_uom");
                            var Metric_result_format_UOM = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("metric_result_format_uom");
                            var Acc_calib_UOM = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("acc_calib_uom");
                            var acc_calib_distance = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("acc_calib_distance");
                            var Intensity_weight_kgs = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("Intensity_weight_kgs");
                            var sys_default_flag = MasterTableView.get_dataItems()[args.get_commandArgument()].getDataKeyValue("sys_default_flag");

                            $find("<%= rcbResultFormat.ClientID%>").requestItems();

                            document.getElementById("<%= lblAccCalibUOM.ClientID %>").style.display = "none";
                            document.getElementById("<%= lblCalDis.ClientID %>").style.display = "none";
                            ValidatorEnable(document.getElementById("<%= rfvAccCalibUOM.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvAccCalDis.ClientID %>"), false);

                            if (document.getElementById("<%= chkRequiresWeight.ClientID %>").checked == true) {
                                document.getElementById("<%= lblIntensitywght.ClientID %>").style.display = "";
                                document.getElementById("<%= lblMetricIntensitywght.ClientID %>").style.display = "";
                                ValidatorEnable(document.getElementById("<%= rfvIntenwght.ClientID %>"), true);
                                ValidatorEnable(document.getElementById("<%= rfvMetricIntenwght.ClientID %>"), true);
                            }
                            else {
                                document.getElementById("<%= lblIntensitywght.ClientID %>").style.display = "none";
                                document.getElementById("<%= lblMetricIntensitywght.ClientID %>").style.display = "none";
                                ValidatorEnable(document.getElementById("<%= rfvIntenwght.ClientID %>"), false);
                                ValidatorEnable(document.getElementById("<%= rfvMetricIntenwght.ClientID %>"), false);
                            }
                            $find("<%=rcbTrackableSource.ClientID %>").findItemByValue(Trackable_Source).select();

                            if ($find("<%= rcbTrackableSource.ClientID%>").get_text() == "ACCELERATION") {
                                document.getElementById("<%= lblAccCalibUOM.ClientID %>").style.display = "";
                                document.getElementById("<%= lblCalDis.ClientID %>").style.display = "";

                                ValidatorEnable(document.getElementById("<%= rfvAccCalibUOM.ClientID %>"), true);
                                ValidatorEnable(document.getElementById("<%= rfvAccCalDis.ClientID %>"), true);
                            }
                            else {
                                document.getElementById("<%= lblAccCalibUOM.ClientID %>").style.display = "none";
                                document.getElementById("<%= lblCalDis.ClientID %>").style.display = "none";
                                ValidatorEnable(document.getElementById("<%= rfvAccCalibUOM.ClientID %>"), false);
                                ValidatorEnable(document.getElementById("<%= rfvAccCalDis.ClientID %>"), false);
                            }

                            $find("<%= rcbCategory.ClientID%>").set_text(category_desc);
                            $find("<%= rcbCategory.ClientID%>").disable();

                            $find("<%= rtbTestCode.ClientID%>").set_value(Code);
                            $find("<%= rtbTestCode.ClientID%>").disable();

                            $find("<%= rtbTestDesc.ClientID%>").set_value(Test_Description);

                            if (Unit_Of_Measurement != "" && Unit_Of_Measurement != null) {

                                $find("<%= rcbUOM.ClientID%>").set_text(Unit_Of_Measurement);
                                $find("<%= rcbUOM.ClientID%>").set_value(imperialUOMID);                               
                            }
                            else {
                                $find("<%= rcbUOM.ClientID%>").set_text("");
                            }

                            if (Result_Format_UOM != "" && Result_Format_UOM != null) {                              
                               $find("<%=rcbResultFormat.ClientID %>").set_text(Result_Format_UOM);                               
                            }
                            else {
                                $find("<%= rcbResultFormat.ClientID%>").set_text("");
                            }

                            if (Metric_UOM != "" && Metric_UOM != null) {

                                $find("<%= rcbMetricUOM.ClientID%>").set_text(Metric_UOM);
                                $find("<%= rcbMetricUOM.ClientID%>").set_value(metricUOMID);
                            }
                            else {
                                $find("<%= rcbMetricUOM.ClientID%>").set_text("");
                            }

                            if (Metric_result_format_UOM != "" && Metric_result_format_UOM != null) {

                                $find("<%=rcbMetricResultFormat.ClientID %>").set_text(Metric_result_format_UOM);                                
                            }
                            else {
                                $find("<%= rcbMetricResultFormat.ClientID%>").set_text("");
                            }

                            if (Intensity_weight_lbs != "" && Intensity_weight_lbs != null) {

                                $find("<%=rtbIntenwght.ClientID %>").set_value(Intensity_weight_lbs);
                            }
                            else {
                                $find("<%= rtbIntenwght.ClientID%>").set_value("");
                            }

                            if (Intensity_weight_kgs != "" && Intensity_weight_kgs != null) {

                                $find("<%=rtbMetricIntenwght.ClientID %>").set_value(Intensity_weight_kgs);
                            }
                            else {
                                $find("<%= rtbMetricIntenwght.ClientID%>").set_value("");
                            }

                            if (Acc_calib_UOM != "" && Acc_calib_UOM != null) {
                                 $find("<%=rcbAccUOM.ClientID %>").findItemByValue(Acc_calib_UOM).select();                               
                            }
                            else {
                                $find("<%= rcbAccUOM.ClientID%>").set_text("");
                            }

                            if (acc_calib_distance != "" && acc_calib_distance != null) {

                                $find("<%=rntbAccCalDis.ClientID %>").set_value(acc_calib_distance);
                            }
                            else {
                                $find("<%= rntbAccCalDis.ClientID%>").set_value("");
                            }

                            $find("<%= rntbResFormatDecimals.ClientID%>").set_value(Result_Format_Decimal);


                            $find("<%=rcbRoundOffType.ClientID %>").findItemByValue(Result_RoundOff_Type).select();


                            if (Requires_weight_flag == "Y") {
                                document.getElementById("<%= chkRequiresWeight.ClientID%>").checked = true;
                            }
                            else {
                                document.getElementById("<%= chkRequiresWeight.ClientID%>").checked = false;
                            }

                            if (sys_default_flag == "Y") {
                                document.getElementById("<%= chkSysDefault.ClientID%>").checked = true;
                            }
                            else {
                                document.getElementById("<%= chkSysDefault.ClientID%>").checked = false;
                            }
                            if (test_display_seq != null) {
                                $find("<%= rntbDisplaySeq.ClientID%>").set_value(test_display_seq);
                            }
                            else {
                                $find("<%= rntbDisplaySeq.ClientID%>").set_value("");
                            }
                            if (Sets_Reps_Needed_Flag == "Y") {
                                document.getElementById("<%= chksSetsRepsNeeded.ClientID%>").checked = true;
                            }
                            else {
                                document.getElementById("<%= chksSetsRepsNeeded.ClientID%>").checked = false;
                            }


                            if (Measure_Maximum_Flag == "Y") {
                                document.getElementById("<%= chkMeasureMaxium.ClientID%>").checked = true;
                            }
                            else {
                                document.getElementById("<%= chkMeasureMaxium.ClientID%>").checked = false;
                            }


                            if (Multi_Reps_Flag == "Y") {
                                document.getElementById("<%= chkMultiRep.ClientID%>").checked = true;
                            }
                            else {
                                document.getElementById("<%= chkMultiRep.ClientID%>").checked = false;
                            }


                            if (Dtl_Exists_Flag == "Y") {
                                document.getElementById("<%= chkDtlExists.ClientID%>").checked = true;
                                $find("<%= rcbParentTest.ClientID %>").disable();
                            }
                            else {
                                document.getElementById("<%= chkDtlExists.ClientID%>").checked = false;
                                $find("<%= rcbParentTest.ClientID %>").enable();
                            }


                            if (Parent_Cond_Test != null) {
                                $find("<%= rcbParentTest.ClientID%>").set_text(Parent_Cond_Test);
                                $find("<%= rcbParentTest.ClientID%>").set_value(ParentCondTestID);
                            }
                            else {
                                $find("<%= rcbParentTest.ClientID%>").set_value("");
                                $find("<%= rcbParentTest.ClientID%>").set_text("");
                            }

                            if (Video_Allowed_Flag == "Y") {
                                document.getElementById("<%= ChkVideoAllowed.ClientID%>").checked = true;
                            }
                            else {
                                document.getElementById("<%= ChkVideoAllowed.ClientID%>").checked = false;
                            }


                            $find("<%= rwTest.ClientID%>").set_title("Edit Test: " + Test_Description);
                            $find("<%= rwTest.ClientID%>").show();
                            $find("<%=rwTest.ClientID %>_C_rtbTestDesc").focus();
                        }
                        if (args.get_commandName() == "Delete") {
                            args.set_cancel(true);
                            Testmode = "DELETE";
                            var Code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Code");
                            var Test_Description = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Test_Description")
                            var cond_test_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cond_test_id");
                            if (confirm("Are you sure you want to delete the Test - " + Code + " - " + Test_Description + "?")) {
                                PageMethods.Insert_Update_Delete_Test("DELETE", cond_test_id, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", Insert_Update_Delete_TestSuccess, Insert_Update_Delete_TestFailure);
                            }
                        }
                    }

                    function AddTestNewRecord_OnClientClick(sender, args) {                       
                        ValidatorEnable(document.getElementById("<%= rfvTestCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvTestDesc.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvTracableSource.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvResForDtls.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvResRoundOff.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvCategory.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvDisplaySeq.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvIntenwght.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvMetricIntenwght.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvAccCalibUOM.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvAccCalDis.ClientID %>"), false);
                        document.getElementById("<%= lblIntensitywght.ClientID %>").style.display = "none";
                        ValidatorEnable(document.getElementById("<%= rfvIntenwght.ClientID %>"), false);
                        document.getElementById("<%= lblMetricIntensitywght.ClientID %>").style.display = "none";
                        document.getElementById("<%= lblAccCalibUOM.ClientID %>").style.display = "none";
                        document.getElementById("<%= lblCalDis.ClientID %>").style.display = "none";
                        ValidatorEnable(document.getElementById("<%= rfvMetricIntenwght.ClientID %>"), false);
                        $find("<%= rwTest.ClientID %>").set_title("Add Test");
                        $find("<%= rwTest.ClientID %>").show();
                        $find("<%= rtbTestCode.ClientID %>").focus();
                        $find("<%= rtbTestCode.ClientID %>").set_value("");
                        $find("<%= rtbTestDesc.ClientID %>").set_value("");
                        $find("<%= rcbTrackableSource.ClientID %>").findItemByValue("0").select();
                        $find("<%= rntbResFormatDecimals.ClientID %>").set_value("");
                        $find("<%= rcbRoundOffType.ClientID %>").findItemByValue("0").select();
                        $find("<%=rcbCategory.ClientID %>").set_text("");
                        $find("<%=rcbCategory.ClientID %>").set_value("");
                        $find("<%=rntbDisplaySeq.ClientID %>").set_value("");
                        document.getElementById("<%= chkRequiresWeight.ClientID %>").checked = false;
                        document.getElementById("<%= chksSetsRepsNeeded.ClientID %>").checked = false;
                        document.getElementById("<%= chkMeasureMaxium.ClientID %>").checked = false;
                        document.getElementById("<%= chkMultiRep.ClientID %>").checked = false;
                        document.getElementById("<%= chkDtlExists.ClientID %>").checked = false;
                        document.getElementById("<%= ChkVideoAllowed.ClientID %>").checked = false;
                        document.getElementById("<%= chkSysDefault.ClientID %>").checked = false;
                        $find("<%=rcbParentTest.ClientID %>").set_text("");
                        $find("<%=rcbParentTest.ClientID %>").set_value("");
                        $find("<%=rcbAccUOM.ClientID %>").enable();
                        $find("<%=rntbAccCalDis.ClientID %>").enable();
                        $find("<%=rcbUOM.ClientID %>").set_value("");
                        $find("<%=rcbUOM.ClientID %>").set_text("");
                        $find("<%=rcbResultFormat.ClientID %>").set_text("");
                        $find("<%=rtbIntenwght.ClientID %>").set_value("");
                        $find("<%=rcbMetricUOM.ClientID %>").set_value("");
                        $find("<%=rcbMetricUOM.ClientID %>").set_text("");
                        $find("<%=rcbMetricResultFormat.ClientID %>").set_text("");
                        $find("<%=rtbMetricIntenwght.ClientID %>").set_value("");
                        $find("<%=rcbAccUOM.ClientID %>").set_value("");
                        $find("<%=rcbAccUOM.ClientID %>").set_text("");
                        $find("<%=rntbAccCalDis.ClientID %>").set_value("");
                        Testmode = "INSERT";
                        return false;
                    }

                    function chkDtlExists_OnClientClick(sender, args) {
                        if (sender.checked == true) {
                            $find("<%= rcbParentTest.ClientID %>").disable();
                            $find("<%= rcbParentTest.ClientID %>").clearItems();
                            $find("<%= rcbParentTest.ClientID %>").clearSelection();
                        }
                        else {
                            $find("<%= rcbParentTest.ClientID %>").enable();
                        }
                    }

                    function chkRequiresWeight_OnClientClick(sender, args) {
                        if (sender.checked == true) {
                            document.getElementById("<%= lblIntensitywght.ClientID%>").style.display = "";
                            ValidatorEnable(document.getElementById("<%= rfvIntenwght.ClientID %>"), true);
                        }
                        else {
                            document.getElementById("<%= lblIntensitywght.ClientID%>").style.display = "none";
                            ValidatorEnable(document.getElementById("<%= rfvIntenwght.ClientID %>"), false);
                        }
                        if (sender.checked == true) {
                            document.getElementById("<%= lblMetricIntensitywght.ClientID%>").style.display = "";
                            ValidatorEnable(document.getElementById("<%= rfvMetricIntenwght.ClientID %>"), true);
                        }
                        else {
                            document.getElementById("<%= lblMetricIntensitywght.ClientID%>").style.display = "none";
                            ValidatorEnable(document.getElementById("<%= rfvMetricIntenwght.ClientID %>"), false);
                        }
                    }

                    function rbTestSave_OnClientClicking(sender, args) {                        
                        var TestID;
                        ValidatorEnable(document.getElementById("<%= rfvTestCode.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvTestDesc.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvTracableSource.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvResForDtls.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvResRoundOff.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvCategory.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvDisplaySeq.ClientID %>"), true);
                        if (document.getElementById("<%= chkRequiresWeight.ClientID %>").checked == true) {
                            ValidatorEnable(document.getElementById("<%= rfvIntenwght.ClientID %>"), true);
                            ValidatorEnable(document.getElementById("<%= rfvMetricIntenwght.ClientID %>"), true);
                        }
                        else {
                            ValidatorEnable(document.getElementById("<%= rfvIntenwght.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvMetricIntenwght.ClientID %>"), false);
                        }

                        if ($find("<%= rcbTrackableSource.ClientID%>").get_text() == "ACCELERATION") {
                            document.getElementById("<%= lblAccCalibUOM.ClientID %>").style.display = "";
                            document.getElementById("<%= lblCalDis.ClientID %>").style.display = "";
                            ValidatorEnable(document.getElementById("<%= rfvAccCalibUOM.ClientID %>"), true);
                            ValidatorEnable(document.getElementById("<%= rfvAccCalDis.ClientID %>"), true);
                        }
                        else {
                            document.getElementById("<%= lblAccCalibUOM.ClientID %>").style.display = "none";
                            document.getElementById("<%= lblCalDis.ClientID %>").style.display = "none";
                            ValidatorEnable(document.getElementById("<%= rfvAccCalibUOM.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvAccCalDis.ClientID %>"), false);
                        }

                        if (!Page_ClientValidate("VgTest")) {
                            args.set_cancel(true);
                            return false;
                        }
                        else {
                            $find("<%= ralpTest.ClientID %>").show("<%= rwTest.ClientID %>_C");
                            if (Testmode == "INSERT") {
                                TestID = "";
                            }
                            else {
                                TestID = $find("<%= rgTest.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cond_test_id");
                            }
                            var Test_code = $find("<%= rtbTestCode.ClientID%>").get_value();
                            var Test_Desc = $find("<%= rtbTestDesc.ClientID%>").get_value();
                            var Trackable_Source = $find("<%= rcbTrackableSource.ClientID %>").get_text();
                            var Category = $find("<%= rcbCategory.ClientID %>").get_value();
                            var Unit_Of_Measurement = $find("<%= rcbUOM.ClientID%>").get_text();
                            var ImpIntenWeight = $find("<%= rtbIntenwght.ClientID%>").get_value();
                            var MetricUOM = $find("<%= rcbMetricUOM.ClientID%>").get_text();
                            var ResultMetricUOM = $find("<%= rcbMetricResultFormat.ClientID%>").get_text();
                            var MetIntenWeight = $find("<%= rtbMetricIntenwght.ClientID%>").get_value();
                            var CalibUOM = $find("<%= rcbAccUOM.ClientID%>").get_value();
                            var CalDistance = $find("<%= rntbAccCalDis.ClientID%>").get_value();
                            var SysFlag = document.getElementById("<%= chkSysDefault.ClientID %>").checked == true ? "Y" : "N";
                            var Result_Format_Decimal = $find("<%= rntbResFormatDecimals.ClientID%>").get_value();
                            var Result_RoundOff_Type = $find("<%= rcbRoundOffType.ClientID%>").get_text();
                            var Result_Format_UOM = $find("<%= rcbResultFormat.ClientID%>").get_text();                       
                            var display_seq = $find("<%= rntbDisplaySeq.ClientID%>").get_value();
                            var sets_reps_needed_flag = document.getElementById("<%= chksSetsRepsNeeded.ClientID %>").checked == true ? "Y" : "N";
                            var measure_maximum_flag = document.getElementById("<%= chkMeasureMaxium.ClientID %>").checked == true ? "Y" : "N";
                            var multi_reps_flag = document.getElementById("<%= chkMultiRep.ClientID %>").checked == true ? "Y" : "N";
                            var dtl_exists_flag = document.getElementById("<%= chkDtlExists.ClientID %>").checked == true ? "Y" : "N";
                            var parent_cond_test = $find("<%= rcbParentTest.ClientID %>").get_value();
                            var Requires_weight_flag = document.getElementById("<%= chkRequiresWeight.ClientID %>").checked == true ? "Y" : "N";
                            var video_allowed_flag = document.getElementById("<%= ChkVideoAllowed.ClientID %>").checked == true ? "Y" : "N";
                            if (Unit_Of_Measurement == "Select") {
                                Unit_Of_Measurement = "";
                            }
                            if (MetricUOM == "Select") {
                                MetricUOM = "";
                            }
                            if (ResultMetricUOM == "Select") {
                                ResultMetricUOM = "";
                            }
                            if (Result_Format_UOM == "Select") {
                                Result_Format_UOM = "";
                            }
                            PageMethods.Insert_Update_Delete_Test(Testmode, TestID, Test_code, Test_Desc, Trackable_Source, Category, Unit_Of_Measurement, ImpIntenWeight, MetricUOM, ResultMetricUOM, MetIntenWeight, CalibUOM, CalDistance, SysFlag, Result_Format_Decimal, Result_RoundOff_Type, Result_Format_UOM, display_seq, sets_reps_needed_flag, measure_maximum_flag, multi_reps_flag, dtl_exists_flag, parent_cond_test, Requires_weight_flag, video_allowed_flag, Insert_Update_Delete_TestSuccess, Insert_Update_Delete_TestFailure);
                                                   
                        }
                    }

                    function rbTestCancel_OnClientClicked(sender, args) {
                        $find("<%= rwTest.ClientID %>").close();
                    }

                    function Insert_Update_Delete_TestSuccess(retval) {
                        $find("<%= ralpTest.ClientID %>").hide("<%= rwTest.ClientID %>_C");
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfSelTestID.ClientID%>").value = retval.split("|")[1];
                            $find("<%= rwTest.ClientID%>").close();
                            $find("<%= rgTest.ClientID %>").get_masterTableView().rebind();
                        }
                        else {
                            alert(retval.split("|")[1]);
                        }
                    }

                    function Insert_Update_Delete_TestFailure(result) {
                        $find("<%= ralpTest.ClientID %>").hide("<%= rwTest.ClientID %>_C");
                        alert(result.get_message());
                    }

                    function rwTest_OnClientClose(sender, args) {
                        $find("<%= rcbAccUOM.ClientID%>").enable();
                        $find("<%= rntbAccCalDis.ClientID%>").enable();
                        $find("<%= rtbTestCode.ClientID%>").enable();
                        $find("<%=rcbCategory.ClientID %>").enable();
                        $find("<%=rcbParentTest.ClientID %>").enable();
                        document.getElementById("<%= lblResForDtls.ClientID%>").style.display = "";
                    }

                    function rwTest_OnClientShow(sender, args) {                        
                        $find("<%= rcbUOM.ClientID%>").requestItems();
                        $find("<%= rcbResultFormat.ClientID%>").requestItems();
                        $find("<%= rcbMetricResultFormat.ClientID%>").requestItems();
                    }

                    function imgSportIcon_OnClientClick(sender, Index) {
                        var rgTest = $find("<%= rgTest.ClientID %>").get_masterTableView();
                        $find("<%= rgTest.ClientID %>").clearSelectedItems();
                        rgTest.selectItem(Index);
                        rgTest.get_dataItems()[Index].set_selected(true);
                        var browserWinHeight = window.innerHeight;
                        var OtherCtrlHT = 80;
                        var ListviewHt = (browserWinHeight - OtherCtrlHT) * 0.88;
                        $find("<%= rwSportList.ClientID %>").set_height(document.getElementById("<%=tblSportList.ClientID %>").clientHeight + ListviewHt + "px");
                        PageMethods.GetSports($find("<%= rgTest.ClientID %>").get_masterTableView().get_dataItems()[Index].getDataKeyValue("cond_test_id"), GetSportsSuccess, GetSportsFailure);
                        return false;
                    }

                    function GetSportsSuccess(SportsList) {
                        $find("<%= ralpTest.ClientID %>").hide("<%= tblTest.ClientID %>");
                        var UncheckedCount = "";
                        if (SportsList.length > 0) {
                            if (SportsList[0].ErrMsg == "SUCCESS") {
                                var rlvSportList = $find("<%= rlvSportList.ClientID %>");
                                rlvSportList.set_dataSource(SportsList);
                                rlvSportList.dataBind();
                                var item;
                                var rblitems = document.getElementById("chksportList").parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.getElementsByTagName("input");
                                for (item = 0; item < rlvSportList.get_dataSource().length; item++) {
                                    if (rlvSportList.get_dataSource()[item].SelSport == "True") {
                                        rblitems[item].checked = true;
                                    }
                                    else {
                                        UncheckedCount = "Y";
                                    }
                                }

                                if (UncheckedCount != "") {
                                    document.getElementById("<%= chkSelectAll.ClientID %>").checked = false;
                                }
                                else {
                                    document.getElementById("<%= chkSelectAll.ClientID %>").checked = true;
                                }

                                $find("<%= rwSportList.ClientID %>").set_title("Sports");
                                $find("<%= rwSportList.ClientID %>").show();
                                return false;
                            }
                            else {
                                alert(SportsList[0].ErrMsg);
                            }
                        }
                    }

                    function GetSportsFailure(result) {
                        $find("<%= ralpTest.ClientID %>").hide("<%= tblTest.ClientID %>_C");
                        alert(result.get_message());
                    }

                    // when select all is selected

                    function chkSelectAll_onclick(sender) {
                        var rblitems = $find(sender.id.replace("chkSelectAll", "rlvSportList")).get_element().parentNode.getElementsByTagName("input");
                        for (var item = 0; item < rblitems.length; item++) {
                            if (rblitems[item].type == "checkbox") {
                                rblitems[item].checked = sender.checked;
                            }
                        }
                    }

                    function chksportList_onclick(sender) {
                        var rlChk = sender.id;
                        var allitemscheck = "";
                        var chkSelectAll = document.getElementById("<%= chkSelectAll.ClientID%>");
                        if (!(sender.checked)) {
                            if ((chkSelectAll.checked)) {
                                chkSelectAll.checked = false;
                            }
                        }
                        else {
                            var rblitems = sender.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.getElementsByTagName("input");
                            for (var item = 0; item < rblitems.length; item++) {
                                if (rblitems[item].type == "checkbox") {
                                    if (!(rblitems[item].checked)) {
                                        allitemscheck = "false";
                                        break;
                                    }
                                }
                            }
                            if (allitemscheck == "") {
                                chkSelectAll.checked = true;
                            }
                        }
                    }

                    function imgSportListBtnSave_OnClientClick(sender, args) {
                        $find("<%= ralpTest.ClientID %>").show("<%= tblSportList.ClientID %>");
                        var item;
                        var l_SportListXML = "";
                        var rlvSportList = $find("<%= rlvSportList.ClientID %>");
                        var TestID = $find("<%= rgTest.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cond_test_id");
                        var rblitems = document.getElementById("chksportList").parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.getElementsByTagName("input");
                        for (item = 0; item < rlvSportList.get_dataSource().length; item++) {
                            if (rblitems[item].checked == true) {
                                l_SportListXML = l_SportListXML + "<sport_id>" + rlvSportList.get_dataSource()[item].sport_id + "</sport_id>";
                            }
                        }
                        PageMethods.ModifySports("<Sports>" + l_SportListXML + "</Sports>", TestID, ModifySportsSuccess, ModifySportsFailure);
                        return false;
                    }

                    function ModifySportsSuccess(result) {
                        $find("<%= ralpTest.ClientID %>").hide("<%= tblSportList.ClientID %>");
                        var rlvSportList = $find("<%= rlvSportList.ClientID %>");
                        if (result.split("|")[0] == "ERROR") {
                            alert(result.split("|")[1]);
                        }
                        else {
                            $find("<%= rwSportList.ClientID %>").close();
                        }
                    }

                    function ModifySportsFailure(result) {
                        $find("<%= ralpTest.ClientID %>").hide("<%= tblSportList.ClientID %>");
                        alert(result.get_message());
                    }

                    function imgSportListBtnCancel_OnClientClick(sender) {
                        $find("<%= rwSportList.ClientID%>").close();
                        return false;
                    }

                    //------------Sport Test Grid--------------------//

                    function BindSportTestEmptyGrid() {
                        var masterTableView = $find("<%= rgSportTest.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgSportTest_OnGridCreated($find("<%= rgSportTest.ClientID %>"), "");
                    }

                    function BindSportTest() {
                        $find("<%= ralpTest.ClientID %>").show("<%= tblTestGeneralList.ClientID %>");
                        var masterTableView = $find("<%= rgSportTest.ClientID %>").get_masterTableView();
                        var sortExpression = masterTableView.get_sortExpressions().toString();
                        var filterExpression = masterTableView.get_filterExpressions().toList();
                        var pageIndex = masterTableView.get_currentPageIndex();
                        var pageSize = masterTableView.get_pageSize();
                        PageMethods.GetSportTest($find("<%= rcbSportList.ClientID %>").get_value(), pageIndex, pageSize, sortExpression, filterExpression, GetSportTestSuccess, GetSportTestFailure);
                    }

                    function GetSportTestSuccess(retList) {
                        var masterTableView = $find("<%= rgSportTest.ClientID %>").get_masterTableView();
                        if (retList.length > 0) {
                            if (retList[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_virtualItemCount(retList[0].RowCount);
                                masterTableView.set_dataSource(retList);
                                masterTableView.dataBind();
                                masterTableView.clearSelectedItems();
                                if (masterTableView.get_selectedItems().length == 0) {
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                                }
                            }
                            else {
                                $find("<%= ralpTest.ClientID %>").hide("<%= tblTestGeneralList.ClientID %>");
                                alert(retList[0].ErrMsg);
                                return false;
                            }
                        }
                        else {
                            BindSportTestEmptyGrid();
                        }
                        rgSportTest_OnGridCreated($find("<%= rgSportTest.ClientID %>"), '');
                        $find("<%= ralpTest.ClientID %>").hide("<%= tblTestGeneralList.ClientID %>");
                    }

                    function GetSportTestFailure(result) {
                        $find("<%= ralpTest.ClientID %>").hide("<%= tblTestGeneralList.ClientID %>");
                        alert(result.get_message());
                    }

                    function rgSportTest_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            BindSportTest();
                        }
                    }

                    function lnkSportTestClearFilter_OnClientClick() {
                        ClearSportTestFilter();
                        return false;
                    }

                    function ClearSportTestFilter() {
                        var rgSportTest = $find("<%= rgSportTest.ClientID%>");
                        var filterRow = $telerik.$(rgSportTest.get_element()).find(".rgFilterRow");
                        rgSportTest.get_masterTableView().get_filterExpressions().clear();
                        $telerik.findElement(filterRow[0], "Code").value = "";
                        $telerik.findElement(filterRow[0], "SportTest_Description").value = "";
                        $telerik.findElement(filterRow[0], "trackable_source").value = "";
                        BindSportTest();
                    }

                    function lnkSportTestShowHideFilter_OnClientClick(sender, args) {
                        if ($find("<%= rcbSportList.ClientID %>").get_value() != "") {
                            if (sender.innerHTML == "Show Filter") {
                                $find("<%= rgSportTest.ClientID%>").get_masterTableView().showFilterItem();
                                sender.innerHTML = "Hide Filter";
                                $telerik.findElement($find("<%= rgSportTest.ClientID%>").get_element(), "lnkSportTestClearFilter").style.display = "";
                                rgSportTest_OnGridCreated($find("<%= rgSportTest.ClientID%>"), '');
                            }
                            else {
                                $find("<%= rgSportTest.ClientID%>").get_masterTableView().hideFilterItem();
                                sender.innerHTML = "Show Filter";
                                $telerik.findElement($find("<%= rgSportTest.ClientID%>").get_element(), "lnkSportTestClearFilter").style.display = "none";
                                ClearSportTestFilter();
                            }
                        }
                        else {
                            BindSportTestEmptyGrid();
                        }
                        return false;
                    }

                    function SportTestRefreshBtn_OnClientClick() {
                        if ($find("<%= rcbSportList.ClientID %>").get_value() == "") {
                            BindSportTestEmptyGrid();
                        }
                        else {
                            BindSportTest();
                        }
                        return false;
                    }

                    function rcb_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                sender.set_text(sender.get_highlightedItem().get_text());
                            }
                        }
                    }

                    function rcbSportList_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            BindSportTestEmptyGrid();
                        }
                        else {
                            BindSportTest();
                        }
                    }

                    function rgTestForSport_OnCommand(sender, args) {
                        if (args.get_commandName() == "Sort") {
                            BindTestForSport();
                            args.set_cancel(true);
                        }
                    }
                    var SelectAll = "N";
                    function rgTestForSport_OnRowDataBound(sender, args) {
                        var CurrentRow = args.get_item().get_itemIndexHierarchical()
                        if (args.get_dataItem().sort_order == "1") {
                            sender.get_masterTableView().get_dataItems()[CurrentRow].set_selected(true);
                            SelectAll = "Y";
                        }
                        else {
                            SelectAll = "N";
                        }
                        var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "SelectColumn").style.textAlign = "center";
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "Code").style.verticalAlign = "top";
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "Test_Description").style.verticalAlign = "top";
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "trackable_source").style.verticalAlign = "top";
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "unit_of_measurement").style.verticalAlign = "top";
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "result_format_uom").style.verticalAlign = "top";
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "metric_uom").style.verticalAlign = "top";
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "metric_result_format_uom").style.verticalAlign = "top";
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "acc_calib_uom").style.verticalAlign = "top";
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "acc_calib_distance").style.verticalAlign = "top";

                        if (SelectAll == "N") {
                            $telerik.findElement($find("<%= rgTestForSport.ClientID %>").get_element(), "SelectColumnSelectCheckBox").checked = false;
                        }
                        else {
                            $telerik.findElement($find("<%= rgTestForSport.ClientID %>").get_element(), "SelectColumnSelectCheckBox").checked = true;
                        }
                    }

                    function AddSportTestNewRecord_OnClientClick(sender, args) {
                        if ($find("<%= rcbSportList.ClientID %>").get_value() == "") {
                            alert("Please select a Sport");
                            return false;
                        }
                        else {
                            $find("<%= rwSportTest.ClientID %>").show();
                            BindTestForSport();
                        }
                        return false;
                    }

                    function BindTestForSportEmptyGrid() {
                        var masterTableView = $find("<%= rgTestForSport.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgTestForSport_OnGridCreated($find("<%= rgTestForSport.ClientID %>"), "");
                    }
                    function BindTestForSport() {
                        $find("<%= ralpTest.ClientID %>").show("<%= tblTestForSport.ClientID %>");
                        $find("<%= rgTestForSport.ClientID %>").get_masterTableView().clearSelectedItems();
                        PageMethods.GetTestForSport($find("<%= rcbSportList.ClientID %>").get_value(), $find("<%= rgTestForSport.ClientID %>").get_masterTableView().get_sortExpressions().toString(), $find("<%= rgTestForSport.ClientID %>").get_masterTableView().get_sortExpressions().toString(), GetTestForSportSuccess, GetTestForSportFailure);
                    }

                    function GetTestForSportSuccess(retList) {
                        var masterTableView = $find("<%= rgTestForSport.ClientID %>").get_masterTableView();
                        if (retList.length > 0) {
                            if (retList[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_virtualItemCount(retList[0].RowCount);
                                masterTableView.set_dataSource(retList);
                                masterTableView.dataBind();
                                rgTestForSport_OnGridCreated($find("<%= rgTestForSport.ClientID %>"), "");
                            }
                            else {
                                alert(retList[0].ErrMsg);
                            }
                        }
                        else {
                            BindTestForSportEmptyGrid();
                        }
                        var SportName = $find("<%= rcbSportList.ClientID %>").get_text();
                        if (SportName != "") {
                            $find("<%= rwSportTest.ClientID %>").set_title("Add / Delete Test For: " + SportName)
                        }
                        $find("<%= ralpTest.ClientID %>").hide("<%= tblTestForSport.ClientID %>");
                        return false;
                    }

                    function GetTestForSportFailure(result) {
                        $find("<%= ralpTest.ClientID %>").hide("<%= tblTestForSport.ClientID %>");
                        alert(result.get_message());
                    }

                    function imgTestListBtnSave_OnClientClick() {                        
                        $find("<%= ralpTest.ClientID %>").show("<%= tblSportTestRadWindow.ClientID %>");
                        var CondTestID = "";
                        var TestXmlString = "";
                        var SelectCount = $find("<%= rgTestForSport.ClientID %>").get_masterTableView().get_selectedItems();
                        for (var Item = 0; Item < SelectCount.length; Item++) {
                            var CondTestID = $find("<%= rgTestForSport.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("cond_test_id")
                            TestXmlString = TestXmlString + "<cond_test_id> " + CondTestID + "</cond_test_id> ";
                        }
                        PageMethods.ModifyTests("<CondTest>" + TestXmlString + "</CondTest>", $find("<%= rcbSportList.ClientID %>").get_value(), ModifyTestsSuccess, ModifyTestsFailure);
                        return false;
                    }

                    function ModifyTestsSuccess(result) {
                        $find("<%= ralpTest.ClientID %>").hide("<%= tblSportTestRadWindow.ClientID %>");
                        if (result.split("|")[0] == "ERROR") {
                            alert(result.split("|")[1]);
                        }
                        else {
                            $find("<%= rwSportTest.ClientID %>").close();
                            BindSportTest();
                        }
                    }

                    function ModifyTestsFailure(result) {
                        alert(result.get_message());
                    }

                    function imgTestListBtnCancel_OnClientClick() {
                        $find("<%= rwSportTest.ClientID %>").close();
                        return false;
                    }

                    function rwSportTest_OnClientClose(sender, args) {
                        $find("<%= rwSportTest.ClientID %>").close();
                    }

                    function rcbUOM_OnClientDropDownOpening(sender) {                        
                        $find("<%= rcbUOM.ClientID%>").requestItems();
                    }

                    function rcbUOM_OnClientSelectedIndexChanged(sender, args) {
                        $find("<%= rcbResultFormat.ClientID %>").requestItems();                        
                    }               

                    function rcbCategory_OnClientDropDownOpening(sender, args) {
                        sender.requestItems();
                    }

                    function rcbParentTest_OnClientDropDownOpening(sender, args) {
                        sender.requestItems();
                    }

                    function rcbTrackableSource_OnClientSelectedIndexChanged(sender, args) {                        
                        var rcbTrackableSource = $find("<%= rcbTrackableSource.ClientID%>").get_text();                       
                        if (rcbTrackableSource == "ACCELERATION") {
                            document.getElementById("<%= lblAccCalibUOM.ClientID %>").style.display = "";
                            document.getElementById("<%= lblCalDis.ClientID %>").style.display = "";
                            $find("<%= rcbAccUOM.ClientID %>").enable();
                            $find("<%= rntbAccCalDis.ClientID %>").enable();                          
                        }
                        else {
                            document.getElementById("<%= lblAccCalibUOM.ClientID %>").style.display = "none";
                            document.getElementById("<%= lblCalDis.ClientID %>").style.display = "none";
                            $find("<%= rcbAccUOM.ClientID %>").disable();
                            $find("<%= rntbAccCalDis.ClientID %>").disable();
                            $find("<%= rcbAccUOM.ClientID %>").set_value("");
                            $find("<%= rcbAccUOM.ClientID %>").set_text("");
                            $find("<%= rntbAccCalDis.ClientID %>").set_value("");
                            
                        }

                    }
                    function rcbResultFormat_OnClientDropDownOpening(sender, args) {
                       $find("<%= rcbResultFormat.ClientID %>").requestItems();
                    }
                    function rcbResultFormat_OnClientItemsRequesting(sender, args) {                       
                        args.get_context()["uom_id"] = $find("<%=rcbUOM.ClientID%>").get_value();
                    }

                    function rcbMetricResultFormat_OnClientItemsRequesting(sender, args) {

                        args.get_context()["uom_id"] = $find("<%=rcbMetricUOM.ClientID%>").get_value();
                    }

                    function rcbMetricUOM_OnClientSelectedIndexChanged(sender, args) {
                        $find("<%= rcbMetricResultFormat.ClientID %>").requestItems();
                    }

                    function rcbMetricUOM_OnClientDropDownOpening(sender) {
                        $find("<%= rcbMetricUOM.ClientID%>").requestItems();
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblTestGeneralList" runat="server" width="100%">
                <tr>
                    <td valign="top">
                        <telerik:RadTabStrip ID="rtsTestGeneralList" runat="server" MultiPageID="rmpTestGeneralList"
                            OnClientTabSelected="rtsTestGeneralList_OnClientTabSelected" SelectedIndex="0">
                            <Tabs>
                                <telerik:RadTab Text="Tests" Value="TEST" PageViewID="rpvTest">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Sports" Value="SPORT_TEST" PageViewID="rpvSportTest">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadMultiPage ID="rmpTestGeneralList" runat="server" Width="100%" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvTest" runat="server" Width="100%">
                                <table id="tblTest" runat="server" style="table-layout: fixed; width: 100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgTest" runat="server" AutoGenerateColumns="false" GroupPanelPostition="Top"
                                                PagerStyle-AlwaysVisible="false" TableLayout="Fixed" OnRowDrop="RowDropped" DataSourceID="sdsTest"
                                                AllowPaging="false" PageSize="50" Width="100%" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                AllowSorting="true">
                                                <ClientSettings AllowRowsDragDrop="true">
                                                    <ClientEvents OnGridCreated="rgTestGeneralList_OnGridCreated" OnCommand="rgTest_OnCommand" />
                                                    <Selecting AllowRowSelect="true" EnableDragToSelectRows="false" />
                                                    <Scrolling AllowScroll="true" FrozenColumnsCount="6" UseStaticHeaders="true" ScrollHeight="120px" />
                                                </ClientSettings>
                                                <PagerStyle PageSizeControlType="None" />
                                                <GroupingSettings CaseSensitive="false" />
                                                <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                    DataKeyNames="cond_test_id, parent_cond_test_id" ClientDataKeyNames="cond_test_id, test_display_seq, Code, Test_Description, trackable_source, unit_of_measurement, result_format_uom, result_format_decimals, result_roundoff_type, Intensity_weight_lbs, category_desc, Sets_Reps_Needed_Flag, Measure_Maximum_Flag, Multi_Reps_Flag, Dtl_Exists_Flag, Parent_Cond_Test, Requires_weight_flag, parent_cond_test_id,test_cat_id,Video_Allowed_Flag,metric_uom,metric_result_format_uom
                                                ,acc_calib_distance,Intensity_weight_kgs,acc_calib_uom,sys_default_flag,imperialUOMID,metricUOMID">
                                                    <CommandItemTemplate>
                                                        <table id="tblTestItemTemplate" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="imgAddNewTestRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        OnClientClick="return AddTestNewRecord_OnClientClick(this);" ToolTip="Add Test" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddTestButton" runat="server" OnClientClick="return AddTestNewRecord_OnClientClick(this);"
                                                                        Text="Add Test" SkinID="NoBold" ToolTip="Add Test"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkTestClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkTestShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgTestRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="TestEditColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridDragDropColumn UniqueName="TestDragColumn" Visible="true">
                                                            <HeaderStyle Width="15px" />
                                                            <ItemStyle Width="15px" VerticalAlign="Top" />
                                                        </telerik:GridDragDropColumn>
                                                        <telerik:GridTemplateColumn DataField="SportIcon" HeaderText="" UniqueName="SportIcon"
                                                            AllowFiltering="false">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="imgSportIcon" runat="server" ImageUrl="~/Picture/SportIcon.png"
                                                                    Width="20px" Height="20px" ToolTip="Sport" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="category_desc" UniqueName="category_desc" DataType="System.String"
                                                            FilterControlAltText="Filter category_desc column" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                                            HeaderText="Category" AutoPostBackOnFilter="true" SortExpression="category_desc">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="135px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="135px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="test_display_seq" UniqueName="test_display_seq"
                                                            DataType="System.String" FilterControlAltText="Filter test_display_seq column"
                                                            FilterControlWidth="64%" CurrentFilterFunction="StartsWith" HeaderText="Display Seq"
                                                            AutoPostBackOnFilter="true" SortExpression="test_display_seq">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="90px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Code" UniqueName="Test_Code" DataType="System.String"
                                                            FilterControlAltText="Filter Code column" FilterControlWidth="60%" CurrentFilterFunction="StartsWith"
                                                            HeaderText="Code" AutoPostBackOnFilter="true" SortExpression="Code">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="85px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="85px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Test_Description" UniqueName="Test_Description"
                                                            DataType="System.String" FilterControlAltText="Filter Test_Description column"
                                                            FilterControlWidth="89%" CurrentFilterFunction="StartsWith" HeaderText="Description"
                                                            AutoPostBackOnFilter="true" SortExpression="Test_Description">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="290px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="290px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="trackable_source" UniqueName="trackable_source"
                                                            DataType="System.String" FilterControlAltText="Filter trackable_source column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="StartsWith" HeaderText="Trackable Source"
                                                            AutoPostBackOnFilter="true" SortExpression="trackable_source">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="135px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="135px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="unit_of_measurement" UniqueName="unit_of_measurement"
                                                            DataType="System.String" FilterControlAltText="Filter unit_of_measurement column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Imperial UOM"
                                                            AutoPostBackOnFilter="true" SortExpression="unit_of_measurement">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="155px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="result_format_uom" UniqueName="result_format_uom"
                                                            DataType="System.String" FilterControlAltText="Filter result_format_uom column"
                                                            FilterControlWidth="82%" CurrentFilterFunction="StartsWith" HeaderText="Imperial Result Format UOM"
                                                            AutoPostBackOnFilter="true" SortExpression="result_format_uom">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="176px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="176px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="metric_uom" UniqueName="metric_uom"
                                                            DataType="System.String" FilterControlAltText="Filter metric_uom column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Metric UOM"
                                                            AutoPostBackOnFilter="true" SortExpression="metric_uom">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="metric_result_format_uom" UniqueName="metric_result_format_uom"
                                                            DataType="System.String" FilterControlAltText="Filter metric_result_format_uom column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Metric Result Format UOM"
                                                            AutoPostBackOnFilter="true" SortExpression="metric_result_format_uom">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="165px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="165px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="acc_calib_uom" UniqueName="acc_calib_uom"
                                                            DataType="System.String" FilterControlAltText="Filter acc_calib_uom column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Calibration UOM"
                                                            AutoPostBackOnFilter="true" SortExpression="acc_calib_uom">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="155px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="acc_calib_distance" UniqueName="acc_calib_distance"
                                                            DataType="System.String" FilterControlAltText="Filter acc_calib_distance column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="EqualTo" HeaderText="Calibration Distance"
                                                            AutoPostBackOnFilter="true" SortExpression="acc_calib_distance">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="155px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="result_format_decimals" UniqueName="result_format_decimals"
                                                            DataType="System.String" FilterControlAltText="Filter result_format_decimals column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="EqualTo" HeaderText="No of Decimals"
                                                            AutoPostBackOnFilter="true" SortExpression="result_format_decimals">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="135px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="135px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="result_roundoff_type" UniqueName="result_roundoff_type"
                                                            DataType="System.String" FilterControlAltText="Filter result_roundoff_type column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Roundoff Type"
                                                            AutoPostBackOnFilter="true" SortExpression="result_roundoff_type">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="135px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="135px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Intensity_weight_lbs" UniqueName="Intensity_weight_lbs"
                                                            DataType="System.String" FilterControlAltText="Filter Intensity_weight_lbs column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="EqualTo" HeaderText="Intensity Weight (lbs)"
                                                            AutoPostBackOnFilter="true" SortExpression="Intensity_weight_lbs">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="155px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Intensity_weight_kgs" UniqueName="Intensity_weight_kgs"
                                                            DataType="System.String" FilterControlAltText="Filter Intensity_weight_kgs column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="EqualTo" HeaderText="Intensity Weight (kg)"
                                                            AutoPostBackOnFilter="true" SortExpression="Intensity_weight_kgs">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="155px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="Requires_weight_flag" FilterControlAltText="Filter Requires_weight_flag column"
                                                            HeaderText="Requires Weight?" SortExpression="Requires_weight_flag" UniqueName="Requires_weight_flag"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbReqWfeight" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("Requires_weight_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbReqWeight_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbReqWeight" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbReqWeight_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("Requires_weight_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("Requires_weight_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkReqWeightFlag" runat="server" Enabled="false" CssClass="SmallCheckbox"
                                                                    Checked='<%# IIf(Eval("Requires_weight_flag") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="Sets_Reps_Needed_Flag" FilterControlAltText="Filter Sets_Reps_Needed_Flag column"
                                                            HeaderText="Sets/Reps Needed?" SortExpression="Sets_Reps_Needed_Flag" UniqueName="Sets_Reps_Needed_Flag"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbSetRepsNeededFlag" Width="100%" MarkFirstMatch="true"
                                                                    runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Sets_Reps_Needed_Flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbSetRepsNeededFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbSetRepsNeeded" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbSetRepsNeededFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("Sets_Reps_Needed_Flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("Sets_Reps_Needed_Flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkSetsRepsNeededFlag" runat="server" Enabled="false" CssClass="SmallCheckbox"
                                                                    Checked='<%# IIF(Eval("Sets_Reps_Needed_Flag")="Y","True","False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="175px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="175px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="Measure_Maximum_Flag" FilterControlAltText="Filter Measure_Maximum_Flag column"
                                                            HeaderText="Measure Maximum?" SortExpression="Measure_Maximum_Flag" UniqueName="Measure_Maximum_Flag"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbMeasureMaximumFlag" Width="100%" MarkFirstMatch="true"
                                                                    runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Measure_Maximum_Flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbMeasureMaximumFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbMeasureMax" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbMeasureMaximumFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("Measure_Maximum_Flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("Measure_Maximum_Flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkMeasureMaximumFlag" runat="server" Enabled="false" CssClass="SmallCheckbox"
                                                                    Checked='<%# IIF(Eval("Measure_Maximum_Flag")="Y","True","False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="175px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="175px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="Multi_Reps_Flag" FilterControlAltText="Filter Multi_Reps_Flag column"
                                                            HeaderText="Multi Reps?" SortExpression="Multi_Reps_Flag" UniqueName="Multi_Reps_Flag"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbMultiRepsFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("Multi_Reps_Flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbMultiRepsFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbMultiReps" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbMultiRepsFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("Multi_Reps_Flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("Multi_Reps_Flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkMultiRepsFlag" runat="server" Enabled="false" CssClass="SmallCheckbox"
                                                                    Checked='<%# IIf(Eval("Multi_Reps_Flag") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="175px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="175px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="Dtl_Exists_Flag" FilterControlAltText="Filter Dtl_Exists_Flag column"
                                                            HeaderText="Dtl Exists?" SortExpression="Dtl_Exists_Flag" UniqueName="Dtl_Exists_Flag"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbDtlExistsFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Dtl_Exists_Flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbDtlExistsFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbDtlsExist" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbDtlExistsFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("Dtl_Exists_Flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("Dtl_Exists_Flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkDtlExistsFlag" runat="server" Enabled="false" CssClass="SmallCheckbox"
                                                                    Checked='<%# IIF(Eval("Dtl_Exists_Flag")="Y","True","False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="175px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="175px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="sys_default_flag" FilterControlAltText="Filter sys_default_flag column"
                                                            HeaderText="Use Sys Default?" SortExpression="sys_default_flag" UniqueName="sys_default_flag"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbSysDefaultFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("sys_default_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbSysDefaultFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbsysDefaultFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbSysDefaultFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("sys_default_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("sys_default_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkSysDefaultFlag" runat="server" Enabled="false" CssClass="SmallCheckbox"
                                                                    Checked='<%# IIf(Eval("sys_default_flag") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="Parent_Cond_Test" UniqueName="Parent_Cond_Test"
                                                            DataType="System.String" FilterControlAltText="Filter Parent_Cond_Test column"
                                                            FilterControlWidth="82%" CurrentFilterFunction="StartsWith" HeaderText="Parent Test"
                                                            AutoPostBackOnFilter="true" SortExpression="Parent_Cond_Test">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="195px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="195px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="Video_Allowed_Flag" FilterControlAltText="Filter Video_Allowed_Flag column"
                                                            HeaderText="Video Recording?" SortExpression="Video_Allowed_Flag" UniqueName="Video_Allowed_Flag"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbVidAllowFlag" Width="90%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("Video_Allowed_Flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbVidAllowFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbVidAllow" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbVidAllowFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("Video_Allowed_Flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("Video_Allowed_Flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkvideoallowedFlag" runat="server" Enabled="false" CssClass="SmallCheckbox"
                                                                    Checked='<%# IIF(Eval("Video_Allowed_Flag")="Y","True","False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                                            UniqueName="TestDeleteColum">
                                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="40px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="40px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                                <asp:SqlDataSource ID="sdsTest" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT  
                                                    ct.cond_test_id  
                                                    , ct.test_code                Code 
                                                    , ct.description             Test_Description 
                                                    , ct.trackable_source         
                                                    , ct.unit_of_measurement      
                                                    , ct.result_format_uom         
                                                    , ct.result_format_decimals   
                                                    , ct.result_roundoff_type      
                                                    , ct.Intensity_weight_lbs     
                                                    , ct.display_seq             test_display_seq 
                                                    , tc.description             category_desc 
                                                    , ct.Sets_Reps_Needed_Flag
                                                    , ct.Measure_Maximum_Flag
                                                    , ct.Multi_Reps_Flag
                                                    , ct.Dtl_Exists_Flag
                                                    , ct.Requires_weight_flag
                                                    , ct.parent_cond_test_id  
                                                    , (SELECT test_code || '-' || description FROM conditioning_tests WHERE cond_test_id = ct.parent_cond_test_id ) Parent_Cond_Test   
                                                    , tc.display_seq
                                                    , ct.test_cat_id 
                                                    , ct.Video_Allowed_Flag
                                                    , ct.metric_uom
                                                    , ct.metric_result_format_uom
                                                    , ct.acc_calib_uom
                                                    , ct.acc_calib_distance
                                                    , ct.Intensity_weight_kgs
                                                    , ct.sys_default_flag
                                                    , (SELECT uom_id from unit_of_measurements WHERE uom_code = ct.unit_of_measurement)  imperialUOMID                                                
                                                    , (SELECT uom_id from unit_of_measurements WHERE uom_code = ct.metric_uom)  metricUOMID                                                
                                            FROM  
                                                    conditioning_tests ct  
                                                    JOIN test_categories tc ON (tc.test_cat_id = ct.test_cat_id)  
								            ORDER BY
										            tc.display_seq, ct.display_seq, ct.description"></asp:SqlDataSource>
                                <table id="tblTestRadWindow" runat="server">
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwTest" runat="server" Modal="true" VisibleStatusbar="false"
                                                Behaviors="Move, close" Width="850px" Height="520px" OnClientClose="rwTest_OnClientClose" OnClientShow="rwTest_OnClientShow">
                                                <ContentTemplate>
                                                    <table>
                                                        <tr>
                                                            <td id="tdCode" style="width: 120px; padding-left: 8px;vertical-align:top;" runat="server">
                                                                <asp:Label ID="lblTestcode" runat="server" Text="  Code: " Width="40px"></asp:Label>
                                                            </td>
                                                            <td style="white-space: nowrap;width:160px;vertical-align:top;">
                                                                <telerik:RadTextBox ID="rtbTestCode" runat="server" Width="145px" TabIndex="1" Style="text-transform: uppercase;"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    MaxLength="20" ShowClearButton="false">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblErrTestCode" runat="server" Text="*" ForeColor="Red" />
                                                                <asp:RequiredFieldValidator ID="rfvTestCode" runat="server" ControlToValidate="rtbTestCode"
                                                                    ValidationGroup="VgTest" Display="Dynamic" ErrorMessage="<br/>Please enter Code"
                                                                    ForeColor="Red" />
                                                            </td>
                                                            <td style="width: 70px;vertical-align:top;">
                                                                <asp:Label ID="lblTestDescWindow" runat="server" Text="Description: " Width="60px"></asp:Label>
                                                            </td>
                                                            <td style="vertical-align:top;" >
                                                                <telerik:RadTextBox ID="rtbTestDesc" runat="server" Width="260px" TabIndex="2" MaxLength="60"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    Style="text-transform: uppercase;">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblErrTestDesc" runat="server" Text="*" ForeColor="Red" />
                                                                <asp:RequiredFieldValidator ID="rfvTestDesc" runat="server" ControlToValidate="rtbTestDesc"
                                                                    ValidationGroup="VgTest" Display="Dynamic" ErrorMessage="<br/>Please enter Description"
                                                                    ForeColor="Red" />
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 120px; padding-left: 8px;vertical-align:top;">
                                                                <asp:Label ID="lblTrackableSource" runat="server" Text="  Trackable Source: " Width="100px"></asp:Label>
                                                            </td>
                                                            <td style="white-space: nowrap;width:160px;vertical-align:top;">
                                                                <telerik:RadComboBox ID="rcbTrackableSource" runat="server" Width="145px" AutoPostBack="false"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="3" DropDownWidth="110px" OnClientSelectedIndexChanged="rcbTrackableSource_OnClientSelectedIndexChanged"
                                                                    EmptyMessage="" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="ACCELERATION" Value="ACCELERATION" />
                                                                        <telerik:RadComboBoxItem Text="KINECT" Value="KINECT" />
                                                                        <telerik:RadComboBoxItem Text="MANUAL" Value="MANUAL" />
                                                                        <telerik:RadComboBoxItem Text="" Value="0" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblErrTrackableSource" runat="server" Text="*" ForeColor="Red" />
                                                                <asp:RequiredFieldValidator ID="rfvTracableSource" runat="server" ControlToValidate="rcbTrackableSource"
                                                                    ValidationGroup="VgTest" Display="Dynamic" ErrorMessage="<br/>Please enter Trackable <br/> Source"
                                                                    ForeColor="Red" />
                                                            </td>
                                                            <td style="width: 70px;vertical-align:top;">
                                                                <asp:Label ID="lblCategory" runat="server" Text="Category: " Width="70px"></asp:Label>
                                                            </td>
                                                            <td style="vertical-align:top;">
                                                                <telerik:RadComboBox ID="rcbCategory" runat="server" Width="260px" AutoPostBack="false"
                                                                    TabIndex="4" DataTextField="category_desc" DataValueField="test_cat_id" AppendDataBoundItems="true"
                                                                    EmptyMessage="" OnClientDropDownOpening="rcbCategory_OnClientDropDownOpening">
                                                                    <WebServiceSettings Path="TestGeneralList.aspx" Method="GetTestCategory" />
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblErrMsg" runat="server" Text="*" ForeColor="Red" />
                                                                <asp:RequiredFieldValidator ID="rfvCategory" runat="server" ControlToValidate="rcbCategory"
                                                                    ValidationGroup="VgTest" Display="Dynamic" ErrorMessage="<br/>Please select a Category"
                                                                    ForeColor="Red" />
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td colspan="4" style="vertical-align:top;">
                                                                <fieldset>
                                                                    <legend><b>Imperial:</b></legend>
                                                                    <table id="tblUnitOfMeasurement" runat="server">
                                                                        <tr>
                                                                            <td id="tdImperial" style="white-space: nowrap;width:129px;vertical-align:top;" runat="server">
                                                                                <asp:Label ID="lblUOM" runat="server" Text="Unit of Measurement: " Width="120px"></asp:Label>
                                                                            </td>
                                                                            <td style="white-space: nowrap;width:160px;vertical-align:top;">
                                                                                <telerik:RadComboBox ID="rcbUOM" runat="server" Width="148px" AutoPostBack="false" 
                                                                                    onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="5" EmptyMessage="Select" ClientEvents-OnKeyPress="RestrictEnterKey" 
                                                                                    OnClientSelectedIndexChanged="rcbUOM_OnClientSelectedIndexChanged" OnClientDropDownOpening="rcbUOM_OnClientDropDownOpening" 
                                                                                    EnableLoadOnDemand="true" DropDownWidth="200px">
                                                                                    <WebServiceSettings Path="TestGeneralList.aspx" Method="GetImperialUOM"></WebServiceSettings>
                                                                                    <HeaderTemplate>
                                                                                        <table>
                                                                                            <tr>
                                                                                                <td style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                                                    <asp:Label ID="lblCode" runat="server" Text="Code"></asp:Label>
                                                                                                </td>
                                                                                                <td style="padding-left: 30px">
                                                                                                    <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                                                                    </asp:Label>
                                                                                                </td>
                                                                                            </tr>
                                                                                        </table>
                                                                                    </HeaderTemplate>
                                                                                    <ClientItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td valign="top" align="left" style="width: 70px; min-width: 70px; max-width: 70px;">                                                                                 
                                                                                #= Text #  
                                                                            </td>
                                                                            <td style="padding-left:30px">                                                                                
                                                                                 #=  Attributes.uom_description #
                                                                           </td>
                                                                        </tr>
                                                                    </table>                                                                                              
                                                                                    </ClientItemTemplate>
                                                                                </telerik:RadComboBox>
                                                                            </td>
                                                                            <td style="width: 70px;vertical-align:top;">
                                                                                <asp:Label ID="lblResultFormat" runat="server" Text="Result Format UOM: " Width="125px"></asp:Label>
                                                                            </td>
                                                                            <td id="tdInches" style="vertical-align:top;width:160px;" >
                                                                                <telerik:RadComboBox ID="rcbResultFormat" runat="server" Width="148px" AutoPostBack="false" 
                                                                                    onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="6" DropDownWidth="185px"
                                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" EmptyMessage="Select" DataTextField="uom_description" DataValueField="uom_id" 
                                                                                    OnClientDropDownOpening="rcbResultFormat_OnClientDropDownOpening" OnClientItemsRequesting="rcbResultFormat_OnClientItemsRequesting" EnableLoadOnDemand="true">
                                                                                    <WebServiceSettings Path="TestGeneralList.aspx" Method="GetResultImperialUOM"></WebServiceSettings>
                                                                                    <HeaderTemplate>
                                                                                        <table>
                                                                                            <tr>
                                                                                                <td style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                                                    <asp:Label ID="lblImpResCode" runat="server" Text="Code"></asp:Label>
                                                                                                </td>
                                                                                                <td style="padding-left: 21px">
                                                                                                    <asp:Label ID="lblImpResDesc" runat="server" Text="Description">
                                                                                                    </asp:Label>
                                                                                                </td>
                                                                                            </tr>
                                                                                        </table>
                                                                                    </HeaderTemplate>
                                                                                    <ClientItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td valign="top" align="left" style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                                 #= Text #   
                                                                            </td>
                                                                            <td valign="top" align="left" style="padding-left:20px">
                                                                                #=  Attributes.uom_description #
                                                                           </td>
                                                                        </tr>
                                                                    </table>                                                                                              
                                                                                    </ClientItemTemplate>
                                                                                </telerik:RadComboBox>
                                                                            </td>
                                                                            <td style="width: 70px;vertical-align:top;" runat="server">
                                                                                <asp:Label ID="lblIntenwght" runat="server" Text="Intensity Weight: " Width="100px"></asp:Label>
                                                                            </td>
                                                                            <td id="tdImpIntensityWeight" style="vertical-align:top;">
                                                                                <telerik:RadNumericTextBox ID="rtbIntenwght" runat="server" Width="100px"
                                                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="7"
                                                                                    Style="text-transform: uppercase;">
                                                                                </telerik:RadNumericTextBox>
                                                                                <asp:Label ID="lblIntensitywght" runat="server" Text="*" ForeColor="Red" />
                                                                                <asp:RequiredFieldValidator ID="rfvIntenwght" runat="server" ControlToValidate="rtbIntenwght"
                                                                                    ValidationGroup="VgTest" Display="Dynamic" ErrorMessage="<br/>Please enter Intensity Weight"
                                                                                    ForeColor="Red" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </fieldset>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td colspan="4" style="vertical-align:top;">
                                                                <fieldset>
                                                                    <legend><b>Metric:</b></legend>
                                                                    <table id="tblMetricUnitOfMeasurement" runat="server">
                                                                        <tr>
                                                                            <td id="tdmetric" style="white-space: nowrap;width:129px;vertical-align:top;" runat="server">
                                                                                <asp:Label ID="lblMetricUOM" runat="server" Text="Unit of Measurement: " Width="120px"></asp:Label>
                                                                            </td>
                                                                            <td style="white-space: nowrap;width:160px;vertical-align:top;">
                                                                                <telerik:RadComboBox ID="rcbMetricUOM" runat="server" Width="148px" AutoPostBack="false" TabIndex="8"
                                                                                    onkeydown="PreventBackSpaceTemp(this, event);" EmptyMessage="Select" ClientEvents-OnKeyPress="RestrictEnterKey" 
                                                                                    DataTextField="uom_description" DataValueField="uom_id" OnClientSelectedIndexChanged="rcbMetricUOM_OnClientSelectedIndexChanged" 
                                                                                    OnClientDropDownOpening="rcbMetricUOM_OnClientDropDownOpening" DropDownWidth="190px" EnableLoadOnDemand="true" >
                                                                                    <WebServiceSettings Path="TestGeneralList.aspx" Method="GetMetricUOM"></WebServiceSettings>
                                                                                    <HeaderTemplate>
                                                                                        <table>
                                                                                            <tr>
                                                                                                <td style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                                                    <asp:Label ID="lblMetricCode" runat="server" Text="Code"></asp:Label>
                                                                                                </td>
                                                                                                <td style="padding-left: 28px">
                                                                                                    <asp:Label ID="lblMetricDesc" runat="server" Text="Description">
                                                                                                    </asp:Label>
                                                                                                </td>
                                                                                            </tr>
                                                                                        </table>
                                                                                    </HeaderTemplate>
                                                                                    <ClientItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td valign="top" align="left" style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                                 #= Text #   
                                                                            </td>
                                                                            <td valign="top" align="left" style="padding-left:24px">
                                                                                #=  Attributes.uom_description #
                                                                           </td>
                                                                        </tr>
                                                                    </table>                                                                                              
                                                                                    </ClientItemTemplate>
                                                                                </telerik:RadComboBox>
                                                                            </td>
                                                                            <td style="width: 70px;vertical-align:top; ">
                                                                                <asp:Label ID="lblMetricResultFormat" runat="server" Text="Result Format UOM: " Width="125px"></asp:Label>
                                                                            </td>
                                                                            <td id="tdMetricInches" style="vertical-align:top;width:160px;" >
                                                                                <telerik:RadComboBox ID="rcbMetricResultFormat" runat="server" Width="148px" AutoPostBack="false" 
                                                                                    onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="9" DropDownWidth="230px" 
                                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" EmptyMessage="Select" EnableTextSelection="true"
                                                                                    OnClientItemsRequesting="rcbMetricResultFormat_OnClientItemsRequesting" EnableLoadOnDemand="true">
                                                                                    <WebServiceSettings Path="TestGeneralList.aspx" Method="GetResultMetricUOM"></WebServiceSettings>
                                                                                    <HeaderTemplate>
                                                                                        <table>
                                                                                            <tr>
                                                                                                <td style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                                                    <asp:Label ID="lblMetricResCode" runat="server" Text="Code"></asp:Label>
                                                                                                </td>
                                                                                                <td style="padding-left: 65px">
                                                                                                    <asp:Label ID="lblMetricResDesc" runat="server" Text="Description">
                                                                                                    </asp:Label>
                                                                                                </td>
                                                                                            </tr>
                                                                                        </table>
                                                                                    </HeaderTemplate>
                                                                                    <ClientItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                                 #= Text #   
                                                                            </td>
                                                                            <td style="padding-left:65px">
                                                                                #=  Attributes.uom_description #
                                                                           </td>
                                                                        </tr>
                                                                    </table>                                                                                              
                                                                                    </ClientItemTemplate>
                                                                                </telerik:RadComboBox>
                                                                            </td>
                                                                            <td style="width: 70px;vertical-align:top;">
                                                                                <asp:Label ID="lblMetricIntenwght" runat="server" Text="Intensity Weight: " Width="100px"></asp:Label>
                                                                            </td>
                                                                            <td id="tdMetIntensityWeight" style="vertical-align:top;" runat="server">
                                                                                <telerik:RadNumericTextBox ID="rtbMetricIntenwght" runat="server" Width="100px" TabIndex="10"
                                                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                    Style="text-transform: uppercase;">
                                                                                </telerik:RadNumericTextBox>
                                                                                <asp:Label ID="lblMetricIntensitywght" runat="server" Text="*" ForeColor="Red" />
                                                                                <asp:RequiredFieldValidator ID="rfvMetricIntenwght" runat="server" ControlToValidate="rtbMetricIntenwght"
                                                                                    ValidationGroup="VgTest" Display="Dynamic" ErrorMessage="<br/>Please enter Intensity Weight"
                                                                                    ForeColor="Red" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </fieldset>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td style="width: 120px; padding-left: 8px;vertical-align:top;">
                                                                <asp:Label ID="lblAccUOM" runat="server" Text="Calibration UOM: " Width="110px"></asp:Label>
                                                            </td>
                                                            <td style="white-space: nowrap;width:160px;vertical-align:top;">
                                                                <telerik:RadComboBox ID="rcbAccUOM" runat="server" Width="145px" AutoPostBack="false" TabIndex="11"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" DropDownWidth="110px"
                                                                    EmptyMessage="Select" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="YARDS" Value="YARDS" />
                                                                        <telerik:RadComboBoxItem Text="METRES" Value="METRES" />
                                                                        <telerik:RadComboBoxItem Text="" Value="0" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblAccCalibUOM" runat="server" Text="*" ForeColor="Red" />
                                                                <asp:RequiredFieldValidator ID="rfvAccCalibUOM" runat="server" ControlToValidate="rcbAccUOM"
                                                                    ValidationGroup="VgTest" Display="Dynamic" ErrorMessage="<br/>Please enter Calibration <br/> UOM"
                                                                    ForeColor="Red" />
                                                            </td>
                                                            <td style="width: 70px;vertical-align:top;">
                                                                <asp:Label ID="lblAccCalDis" runat="server" Text="Calibration Distance: " Width="126px"></asp:Label>
                                                            </td>
                                                            <td style="vertical-align:top;" >
                                                                <telerik:RadNumericTextBox ID="rntbAccCalDis" runat="server" Width="150px" Style="text-transform: uppercase;" TabIndex="12"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    MaxLength="10" ShowClearButton="false" NumberFormat-DecimalDigits="0">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblCalDis" runat="server" Text="*" ForeColor="Red" />
                                                                <asp:RequiredFieldValidator ID="rfvAccCalDis" runat="server" ControlToValidate="rntbAccCalDis"
                                                                    ValidationGroup="VgTest" Display="Dynamic" ErrorMessage="<br/>Please enter Calibration Distance"
                                                                    ForeColor="Red" />
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td style="width: 120px; padding-left: 8px;vertical-align:top;">
                                                                <asp:Label ID="lblResFormatDecimals" runat="server" Text="No of Decimals: " Width="100px"></asp:Label>
                                                            </td>
                                                            <td style="white-space: nowrap;width:160px;vertical-align:top;">
                                                                <telerik:RadNumericTextBox ID="rntbResFormatDecimals" runat="server" MaxValue="5"
                                                                    EnabledStyle-HorizontalAlign="Right" NumberFormat-DecimalDigits="0" MaxLength="1"
                                                                    MinValue="0" Width="145px" TabIndex="13">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblResForDtls" runat="server" Text="*" ForeColor="Red" />
                                                                <asp:RequiredFieldValidator ID="rfvResForDtls" runat="server" ControlToValidate="rntbResFormatDecimals"
                                                                    ValidationGroup="VgTest" Display="Dynamic" ErrorMessage="<br/>Please enter No of <br/>Decimals"
                                                                    ForeColor="Red" />
                                                            </td>
                                                            <td style="width: 70px;vertical-align:top;">
                                                                <asp:Label ID="lblResultRoundOFFType" runat="server" Text="Roundoff Type: " Width="100px"></asp:Label>
                                                            </td>
                                                            <td style="vertical-align:top;" >
                                                                <telerik:RadComboBox ID="rcbRoundOffType" runat="server" Width="150px" AutoPostBack="false"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="14" DropDownWidth="110px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" EmptyMessage="">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="CEIL" Value="CEIL" />
                                                                        <telerik:RadComboBoxItem Text="FLOOR" Value="FLOOR" />
                                                                        <telerik:RadComboBoxItem Text="ROUND" Value="ROUND" />
                                                                        <telerik:RadComboBoxItem Text="NONE" Value="NONE" />
                                                                        <telerik:RadComboBoxItem Text="" Value="0" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblRoundOff" runat="server" Text="*" ForeColor="Red" />
                                                                <asp:RequiredFieldValidator ID="rfvResRoundOff" runat="server" ControlToValidate="rcbRoundOffType"
                                                                    ValidationGroup="VgTest" Display="Dynamic" ErrorMessage="<br/>Please enter Roundoff Type"
                                                                    ForeColor="Red" />
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 120px; padding-left: 8px;vertical-align:top;">
                                                                <asp:Label ID="lblReqWgt" runat="server" Text="Requires Weight?: " Width="100px"></asp:Label>
                                                            </td>
                                                            <td style="white-space: nowrap;width:160px;vertical-align:top;" align="left" >
                                                                <asp:CheckBox ID="chkRequiresWeight" runat="server" TabIndex="15" OnClick="return chkRequiresWeight_OnClientClick(this);" />
                                                            </td>
                                                            <td align="left" style="width: 70px;vertical-align:top;">
                                                                <asp:Label ID="lblVideoAllowedFlag" runat="server" Text="Video Recording?: " Width="115px"></asp:Label>
                                                            </td>
                                                            <td align="left" style="vertical-align:top;" >
                                                                <asp:CheckBox ID="ChkVideoAllowed" runat="server" TabIndex="16" />
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td style="white-space: nowrap; width: 120px; padding-left: 8px;vertical-align:top;">
                                                                <asp:Label ID="lblDisplaySeq" runat="server" Text="Display Seq: " Width="100px"></asp:Label>
                                                            </td>
                                                            <td style="white-space: nowrap;width:160px;vertical-align:top;">
                                                                <telerik:RadNumericTextBox ID="rntbDisplaySeq" runat="server" MaxLength="5" EnabledStyle-HorizontalAlign="Right"
                                                                    NumberFormat-DecimalDigits="0" Width="145px" TabIndex="17" IncrementSettings-InterceptArrowKeys="false"
                                                                    IncrementSettings-InterceptMouseWheel="false">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblErrDisplaySeq" runat="server" Text="*" ForeColor="Red" />
                                                                <asp:RequiredFieldValidator ID="rfvDisplaySeq" runat="server" ControlToValidate="rntbDisplaySeq"
                                                                    ValidationGroup="VgTest" Display="Dynamic" ErrorMessage="<br/>Please enter Display <br/>seq"
                                                                    ForeColor="Red" />
                                                            </td>
                                                            <td align="left" style="width: 70px;vertical-align:top; ">
                                                                <asp:Label ID="lblSetRepsNeededflag" runat="server" Text="Sets/Reps Needed?: " Width="120px"></asp:Label>
                                                            </td>
                                                            <td align="left" style="vertical-align:top;" >
                                                                <asp:CheckBox ID="chksSetsRepsNeeded" runat="server" TabIndex="18" />
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td align="left" style="width: 120px; padding-left: 8px;vertical-align:top;">
                                                                <asp:Label ID="lblMeasureMaxiumFlag" runat="server" Text="Measure Maximum?: "> </asp:Label>
                                                            </td>
                                                            <td align="left"  style="white-space: nowrap;width:160px;vertical-align:top;">
                                                                <asp:CheckBox ID="chkMeasureMaxium" runat="server" TabIndex="19" />
                                                            </td>
                                                            <td align="left"  style="width: 70px;vertical-align:top; ">
                                                                <asp:Label ID="lblMultiRepsFlag" runat="server" Text="Multi Reps?: "></asp:Label>
                                                            </td>
                                                            <td align="left" style="vertical-align:top;">
                                                                <asp:CheckBox ID="chkMultiRep" runat="server" TabIndex="20" />
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td align="left"  style="width: 120px; padding-left: 8px;vertical-align:top;">
                                                                <asp:Label ID="lblDtlExistsFlag" runat="server" Text="Dtl Exists?: "></asp:Label>
                                                            </td>
                                                            <td align="left" style="white-space: nowrap;width:160px;vertical-align:top;">
                                                                <asp:CheckBox ID="chkDtlExists" runat="server" TabIndex="21" OnClick="return chkDtlExists_OnClientClick(this);" />
                                                            </td>
                                                            <td align="left" style="width: 70px;vertical-align:top;">
                                                                <asp:Label ID="lblParentCondTest" runat="server" Text="Parent Test: "></asp:Label>
                                                            </td>
                                                            <td style="vertical-align:top;" >
                                                                <telerik:RadComboBox ID="rcbParentTest" runat="server" Width="260px" AutoPostBack="false"
                                                                    OnClientDropDownOpening="rcbParentTest_OnClientDropDownOpening" TabIndex="22"
                                                                    ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true" AppendDataBoundItems="true"
                                                                    DataValueField="cond_test_id" DataTextField="Test_Description" EmptyMessage="">
                                                                    <WebServiceSettings Path="TestGeneralList.aspx" Method="GetParentTest" />
                                                                </telerik:RadComboBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td align="left"  style="width: 120px; padding-left: 8px;vertical-align:top;">
                                                                <asp:Label ID="lblSysDefault" runat="server" Text="Use System Default?: " Width="130px"></asp:Label>
                                                            </td>
                                                            <td align="left"  style="white-space: nowrap;width:160px;vertical-align:top;">
                                                                <asp:CheckBox ID="chkSysDefault" runat="server" TabIndex="23" />
                                                            </td>
                                                            <td></td>
                                                            <td></td>
                                                        </tr>
                                                        <tr>
                                                            <td colspan="4" align="center">
                                                                <telerik:RadButton ID="rbTestSave" runat="server" OnClientClicking="rbTestSave_OnClientClicking"
                                                                    Text="Save" TabIndex="24" Width="100px" ToolTip="Save" AutoPostBack="false" ValidationGroup="VgTest">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbTestCancel" runat="server" TabIndex="25" Text="Cancel" ToolTip="Cancel"
                                                                    Width="100px" AutoPostBack="false" OnClientClicked="rbTestCancel_OnClientClicked">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadWindow>
                                        </td>
                                    </tr>
                                </table>
                                <table id="tblSportList" runat="server">
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwSportList" runat="server" Modal="true" VisibleStatusbar="false"
                                                Behaviors="Move, close" Width="1100px" Height="780px">
                                                <ContentTemplate>
                                                    <fieldset style="border-style: none">
                                                        <table cellpadding="0" cellspacing="0">
                                                            <tr>
                                                                <td>
                                                                    <fieldset style="border-style: none; width: 170px;">
                                                                        <table cellpadding="0" cellspacing="0" style="padding-left: 0px; padding-top: 0px; padding-bottom: 0px;">
                                                                            <tr>
                                                                                <td style="padding-left: 7px">
                                                                                    <asp:CheckBox ID="chkSelectAll" runat="server" onclick="return chkSelectAll_onclick(this)"
                                                                                        AutoPostBack="false" />
                                                                                </td>
                                                                                <td align="left" style="white-space: nowrap">
                                                                                    <asp:Label ID="lblSelSport" runat="server" Text="Select All" SkinID="NoBold"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </fieldset>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td>
                                                                    <telerik:RadListView ID="rlvSportList" runat="server" ClientDataKeyNames="Sport_Desc, Sport_id, cond_test_id"
                                                                        ItemPlaceholderID="SportList" AllowMultiItemSelection="true">
                                                                        <ClientSettings>
                                                                            <DataBinding ItemPlaceHolderID="SportList">
                                                                                <LayoutTemplate>
                                                                                    <table>
                                                                                        <tbody>
                                                                                            <tr id="SportList">
                                                                                                <td>
                                                                                                </td>
                                                                                            </tr>
                                                                                        </tbody>
                                                                                    </table>
                                                                                </LayoutTemplate>
                                                                                <ItemTemplate>                                                                               
                                                                                    <fieldset style="border-style: none; float: left; width: 230px;">
                                                                                    <table style="float: left;" cellpadding="0" cellspacing="0">
                                                                                        <tr>
                                                                                            <td align="left" style="white-space: nowrap">
                                                                                                <table cellpadding="0" cellspacing="0">
                                                                                                    <tr>
                                                                                                        <td align="left">
                                                                                                            <input type="checkbox" name="chkBox" id="chksportList" onclick="return chksportList_onclick(this);"</input>    
                                                                                                        </td>   
                                                                                                        <td align="left" style="white-space: nowrap">
                                                                                                             #= Sport_Desc #
                                                                                                        </td>
                                                                                                        <td style="display: none">
                                                                                                            #= sport_id #
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </table>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </fieldset>                                                                                                                                         
                                                                                </ItemTemplate>
                                                                            </DataBinding>
                                                                        </ClientSettings>
                                                                    </telerik:RadListView>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </fieldset>
                                                    <table>
                                                        <tr>
                                                            <td valign="top" align="center" style="padding-left: 500px">
                                                                <asp:ImageButton ID="imgSportListBtnSave" runat="server" ToolTip="Save" ImageUrl="~/Picture/Update.gif"
                                                                    OnClientClick="return imgSportListBtnSave_OnClientClick(this);" />
                                                                <asp:ImageButton ID="imgSportListBtnCancel" runat="server" ToolTip="Cancel the Changes"
                                                                    ImageUrl="~/Picture/Cancel.gif" OnClientClick="return imgSportListBtnCancel_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadWindow>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvSportTest" runat="server" Width="100%">
                                <table>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblSport" runat="server" Text="Sport" Width="40px"></asp:Label>
                                        </td>
                                        <td align="left" style="width: 20px">
                                            <telerik:RadComboBox ID="rcbSportList" runat="server" EmptyMessage="" Width="190px"
                                                DropDownWidth="250px" Height="350px" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                OnClientDropDownClosed="rcbSportList_OnClientDropDownClosed" AutoPostBack="false"
                                                EnableLoadOnDemand="true" Filter="StartsWith" DataTextField="Sport_Desc" DataValueField="sport_id">
                                                <WebServiceSettings Path="TestGeneralList.aspx" Method="GetSportList">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                </table>
                                <table id="tbSportTest" runat="server" style="table-layout: fixed; width:100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgSportTest" runat="server" AutoGenerateColumns="false" AllowMultiRowSelection="true"
                                                AllowFilteringByColumn="true" GroupPanelPostition="Top" PagerStyle-AlwaysVisible="true"
                                                AllowPaging="true" PageSize="50" Width="100%" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                AllowSorting="true">
                                                <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                                                    <ClientEvents OnGridCreated="rgSportTest_OnGridCreated" OnCommand="rgSportTest_OnCommand" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3"/>
                                                </ClientSettings>
                                                <PagerStyle PageSizeControlType="None" />
                                                <GroupingSettings CaseSensitive="false" />
                                                <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                    ClientDataKeyNames="cond_test_id, sport_id, camp_sport_test_id, Code, Test_Description, trackable_source">
                                                    <CommandItemTemplate>
                                                        <table id="tblSportTestItemTemplate" runat="server" width="100%">
                                                            <tr>
                                                                <td align="left" style="width: 20px;">
                                                                    <asp:ImageButton ID="imgAddNewSportTestRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add / Delete Test" CommandName="InitInsert" OnClientClick="return AddSportTestNewRecord_OnClientClick(this);" />
                                                                </td>
                                                                <td align="left" style="white-space: nowrap;" width="40px;">
                                                                    <asp:LinkButton ID="lnkAddSportTestButton" runat="server" Text="Add / Delete Test"
                                                                        SkinID="NoBold" OnClientClick="return AddSportTestNewRecord_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="84%">
                                                                    <asp:LinkButton ID="lnkSportTestClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkSportTestClearFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkSportTestShowHideFilter" runat="server" Text="Show Filter"
                                                                        CommandName="ShowFilter" OnClientClick="return lnkSportTestShowHideFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="1%" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgSportTestRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return SportTestRefreshBtn_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="Code" UniqueName="Code" DataType="System.String"
                                                            FilterControlAltText="Filter Code column" FilterControlWidth="60%" CurrentFilterFunction="StartsWith"
                                                            HeaderText="Code" AutoPostBackOnFilter="true" SortExpression="Code">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Wrap="false" Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="140px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Test_Description" UniqueName="SportTest_Description"
                                                            DataType="System.String" FilterControlAltText="Filter Test_Description column"
                                                            FilterControlWidth="60%" CurrentFilterFunction="StartsWith" HeaderText="Description"
                                                            AutoPostBackOnFilter="true" SortExpression="Test_Description">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" Wrap="false" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="trackable_source" UniqueName="trackable_source"
                                                            DataType="System.String" FilterControlAltText="Filter trackable_source column"
                                                            FilterControlWidth="60%" CurrentFilterFunction="StartsWith" HeaderText="Trackable Source"
                                                            AutoPostBackOnFilter="true" SortExpression="trackable_source">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="unit_of_measurement" UniqueName="unit_of_measurement"
                                                            DataType="System.String" FilterControlAltText="Filter unit_of_measurement column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Imperial UOM"
                                                            AutoPostBackOnFilter="true" SortExpression="unit_of_measurement">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="155px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="result_format_uom" UniqueName="result_format_uom"
                                                            DataType="System.String" FilterControlAltText="Filter result_format_uom column"
                                                            FilterControlWidth="82%" CurrentFilterFunction="StartsWith" HeaderText="Imperial Result Format UOM"
                                                            AutoPostBackOnFilter="true" SortExpression="result_format_uom">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="190px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="190px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="metric_uom" UniqueName="metric_uom"
                                                            DataType="System.String" FilterControlAltText="Filter metric_uom column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Metric UOM"
                                                            AutoPostBackOnFilter="true" SortExpression="metric_uom">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="metric_result_format_uom" UniqueName="metric_result_format_uom"
                                                            DataType="System.String" FilterControlAltText="Filter metric_result_format_uom column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Metric Result Format UOM"
                                                            AutoPostBackOnFilter="true" SortExpression="metric_result_format_uom">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="190px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="190px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="acc_calib_uom" UniqueName="acc_calib_uom"
                                                            DataType="System.String" FilterControlAltText="Filter acc_calib_uom column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Calibration UOM"
                                                            AutoPostBackOnFilter="true" SortExpression="acc_calib_uom">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="155px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="acc_calib_distance" UniqueName="acc_calib_distance"
                                                            DataType="System.String" FilterControlAltText="Filter acc_calib_distance column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="EqualTo" HeaderText="Calibration Distance"
                                                            AutoPostBackOnFilter="true" SortExpression="acc_calib_distance">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="155px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                                <table id="tblSportTestRadWindow" runat="server">
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwSportTest" runat="server" Title="Tests" Modal="true" Width="760px"
                                                VisibleStatusbar="false" Behaviors="Close,Move" KeepInScreenBounds="true" OnClientClose="rwSportTest_OnClientClose">
                                                <ContentTemplate>
                                                    <table id="tblTestForSport" runat="server">
                                                        <tr>
                                                            <td>
                                                                <telerik:RadGrid ID="rgTestForSport" runat="server" GridLines="None" GroupPanelPosition="Top"
                                                                    Width="727px" AllowMultiRowSelection="true" AllowSorting="true" AutoGenerateColumns="false">
                                                                    <ClientSettings>
                                                                        <ClientEvents OnCommand="rgTestForSport_OnCommand" OnRowDataBound="rgTestForSport_OnRowDataBound"
                                                                            OnGridCreated="rgTestForSport_OnGridCreated" />
                                                                        <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                    </ClientSettings>
                                                                    <MasterTableView AllowMultiColumnSorting="true" ClientDataKeyNames="cond_test_id, sport_id, Code, Test_Description, trackable_source, sort_order">
                                                                        <Columns>
                                                                            <telerik:GridClientSelectColumn UniqueName="SelectColumn">
                                                                                <HeaderStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                <ItemStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                            </telerik:GridClientSelectColumn>
                                                                            <telerik:GridBoundColumn DataField="Code" FilterControlAltText="Filter Code column"
                                                                                HeaderText="Code " SortExpression="Code" UniqueName="Code" DataType="System.String"
                                                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="Test_Description" FilterControlAltText="Filter Test_Description column"
                                                                                HeaderText="Description " SortExpression="Test_Description" UniqueName="Test_Description"
                                                                                DataType="System.String" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                                                AutoPostBackOnFilter="true">
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="trackable_source" FilterControlAltText="Filter trackable_source column"
                                                                                HeaderText="Trackable Source " SortExpression="trackable_source" UniqueName="trackable_source"
                                                                                DataType="System.String" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                                                AutoPostBackOnFilter="true">
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                                            </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="unit_of_measurement" UniqueName="unit_of_measurement"
                                                                                DataType="System.String" FilterControlAltText="Filter unit_of_measurement column"
                                                                                FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Imperial UOM"
                                                                                AutoPostBackOnFilter="true" SortExpression="unit_of_measurement">
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false"
                                                                                Font-Bold="true" />
                                                                           <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="155px" Wrap="false" />
                                                                          </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="result_format_uom" UniqueName="result_format_uom"
                                                                                DataType="System.String" FilterControlAltText="Filter result_format_uom column"
                                                                               FilterControlWidth="82%" CurrentFilterFunction="StartsWith" HeaderText="Imperial Result Format UOM"
                                                                               AutoPostBackOnFilter="true" SortExpression="result_format_uom">
                                                                          <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="190px" Wrap="false"
                                                                           Font-Bold ="true" />
                                                                          <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="190px" Wrap="false" />
                                                                         </telerik:GridBoundColumn>
                                                                       <telerik:GridBoundColumn DataField="metric_uom" UniqueName="metric_uom"
                                                                       DataType ="System.String" FilterControlAltText="Filter metric_uom column"
                                                                       FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderText="Metric UOM"
                                                                       AutoPostBackOnFilter="true" SortExpression="metric_uom">
                                                                          <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false"
                                                                          Font-Bold="true" />
                                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                                          </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="metric_result_format_uom" UniqueName="metric_result_format_uom"
                                                                    DataType="System.String" FilterControlAltText="Filter metric_result_format_uom column"
                                                                  FilterControlWidth ="80%" CurrentFilterFunction="StartsWith" HeaderText="Metric Result Format UOM"
                                                                  AutoPostBackOnFilter="true" SortExpression="metric_result_format_uom">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Wrap="false"
                                                                     Font-Bold="true" />
                                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                                   </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="acc_calib_uom" UniqueName="acc_calib_uom"
                                                                    DataType ="System.String" FilterControlAltText="Filter acc_calib_uom column"
                                                             FilterControlWidth ="80%" CurrentFilterFunction="StartsWith" HeaderText="Calibration UOM"
                                                            AutoPostBackOnFilter="true" SortExpression="acc_calib_uom">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="155px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="acc_calib_distance" UniqueName="acc_calib_distance"
                                                            DataType="System.String" FilterControlAltText="Filter acc_calib_distance column"
                                                            FilterControlWidth="80%" CurrentFilterFunction="EqualTo" HeaderText="Calibration Distance"
                                                            AutoPostBackOnFilter="true" SortExpression="acc_calib_distance">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="155px" Wrap="false" />
                                                             </telerik:GridBoundColumn>

                                                                        </Columns>
                                                                    </MasterTableView>
                                                                </telerik:RadGrid>
                                                            </td>
                                                        </tr>
                                                        <tr style="width: 150px">
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td valign="top" align="center" style="padding-left: 340px">
                                                                <asp:ImageButton ID="imgTestListBtnSave" runat="server" ToolTip="Save" ImageUrl="~/Picture/Update.gif"
                                                                    OnClientClick="return imgTestListBtnSave_OnClientClick(this);" />
                                                                <asp:ImageButton ID="imgTestListBtnCancel" runat="server" ToolTip="Cancel the Changes"
                                                                    ImageUrl="~/Picture/Cancel.gif" OnClientClick="return imgTestListBtnCancel_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadWindow>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfSelTestID" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
