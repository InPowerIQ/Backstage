<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UsualAndCustomaryRates.aspx.vb"
    Inherits="Claims_UsualAndCustomeryRates" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmUsualAndCustomary" runat="server">
    <div>
        <asp:HiddenField ID="hfUCSID" runat="server" />
        <asp:HiddenField ID="hfZipRVSID" runat="server" />
        <telerik:RadScriptManager ID="rsmConfinements" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpUCRates" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramUCRates" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblUsualAndCustomary">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblUsualAndCustomary" LoadingPanelID="ralpUCRates" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbConfinements" runat="server">
            <script type="text/javascript">
                var ZipCode = "NO";
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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
                    if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                        args.set_cancel(true);
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charcode || evt.keyCode;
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

                function rwUandCRateSource_OnClientShow(sender, args) {
                    rgUandCRateSource_GridCreated($find("<%= rgUandCRateSource.ClientID %>"), '');
                }

                function rgUandCRateSource_GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var gridMaxHt = 240;
                    var rwUandCRateSource = $find("<%= rwUandCRateSource.ClientID%>");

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

                    if (rwUandCRateSource != null) {
                        rwUandCRateSource.set_height(document.getElementById("<%= tblUandCRateSource.ClientID %>").clientHeight + 55 + "px");
                    }
                }

                function imgFind_OnClientClick(sender) {
                    $find("<%= rwUandCRateSource.ClientID %>").show();
                    var rgUandCRateSource = $find("<%= rwUandCRateSource.ClientID %>" + "_C_rgUandCRateSource").get_masterTableView().clearSelectedItems();
                    return false;
                }

                function clearItems() {
                    $find("<%= rtbVersion.ClientID %>").set_value("");
                    $find("<%= rtbZipCode.ClientID %>").set_value("");
                    $find("<%= rtbStart.ClientID %>").set_value("");
                    $find("<%= rtbEnd.ClientID %>").set_value("");
                    $find("<%= rtbGeoZip.ClientID %>").set_value("");
                    $find("<%= rtbDescription.ClientID %>").set_value("");
                    $find("<%= rtbSubCode.ClientID %>").set_value("");
                    $find("<%= rntbRelativeVal.ClientID %>").set_value("");
                    $find("<%= rcbProcedure.ClientID %>").clearSelection("");
                    $find("<%= rcbProcedure.ClientID %>").clearItems();
                    $find("<%= rtbProcDesc.ClientID %>").set_value("");
                    $find("<%= rcbRelModifier.ClientID %>").clearSelection("");
                    $find("<%= rcbRelModifier.ClientID %>").clearItems();
                }

                function clearPriceUC() {
                    $find("<%= rcbTypeOfServ.ClientID %>").clearSelection("");
                    $find("<%= rcbTypeOfServ.ClientID %>").clearItems();
                    $find("<%= rcbModifier.ClientID %>").clearSelection("");
                    $find("<%= rcbModifier.ClientID %>").clearItems();
                    $find("<%= rcbPercentile.ClientID %>").clearSelection("");
                    $find("<%= rcbPercentile.ClientID %>").clearItems();
                    $find("<%= rntbUnits.ClientID %>").set_value("");
                    $find("<%= rcbUnitType.ClientID %>").clearSelection("");
                    $find("<%= rntbUC.ClientID %>").set_value("");
                }

                function rgUandCRateSource_OnRowSelected(sender, args) {
                    clearItems();
                    clearPriceUC();

                    var ucsCode = args.getDataKeyValue("ucs_code");
                    var Desc = args.getDataKeyValue("description");
                    $find("<%= rtbUandCSource.ClientID %>").set_value(ucsCode);
                    $find("<%= rtbDesc.ClientID %>").set_value(Desc);
                    ucs_id = args.getDataKeyValue("ucs_id");
                    document.getElementById("<%= hfUCSID.ClientID %>").value = ucs_id;
                    $find("<%= rwUandCRateSource.ClientID %>").close();
                    BindrgGeographicFactorEmptyGrid();
                    getUCVersion(ucs_id, $find("<%= rcbModule.ClientID %>").get_value());
                }

                function getUCVersion(ucs_id, moduleVal) {
                    wsClaims.getUCVersion(ucs_id, moduleVal, GetVersionSuccess, GetVersionFailure);
                    return false;

                    function GetVersionSuccess(Version) {
                        $find("<%= rtbVersion.ClientID %>").set_value(Version);
                    }

                    function GetVersionFailure(result) {
                        $find("<%= rgGeographicFactor.ClientID %>").get_masterTableView().set_dataSource("");
                        $find("<%= rgGeographicFactor.ClientID %>").get_masterTableView().rebind();
                        $find("<%= rtbVersion.ClientID %>").set_value("");
                    }
                }

                function rcbModule_OnClientSelectedIndexChanged(sender, args) {
                    clearPriceUC();
                    $find("<%= rtbZipCode.ClientID %>").set_value("");
                    $find("<%= rtbStart.ClientID %>").set_value("");
                    $find("<%= rtbEnd.ClientID %>").set_value("");
                    $find("<%= rtbGeoZip.ClientID %>").set_value("");
                    $find("<%= rtbDescription.ClientID %>").set_value("");
                    $find("<%= rntbRelativeVal.ClientID %>").set_value("");
                    $find("<%= rcbProcedure.ClientID %>").clearSelection("");
                    $find("<%= rcbProcedure.ClientID %>").clearItems();
                    $find("<%= rtbProcDesc.ClientID %>").set_value("");
                    $find("<%= rtbSubCode.ClientID %>").set_value("");
                    $find("<%= rcbRelModifier.ClientID %>").clearSelection("");
                    $find("<%= rcbRelModifier.ClientID %>").clearItems();
                    getUCVersion(ucs_id, $find("<%= rcbModule.ClientID %>").get_value());
                    BindrgGeographicFactorEmptyGrid();
                }

                function rtbZipCode_OnValueChanged(sender, args) {
                    clearPriceUC();
                    var ucModule = $find("<%= rcbModule.ClientID %>").get_value();
                    var zipCode = $find("<%= rtbZipCode.ClientID %>").get_value();
                    var ProcCode = $find("<%= rcbProcedure.ClientID %>").get_value();
                    var RVModifier = $find("<%= rcbRelModifier.ClientID %>").get_value();
                    if (sender.get_value() != null) {
                        PageMethods.GetZipCode(ucModule, ucs_id, zipCode, ProcCode, RVModifier, GetZipCodeSuccess, GetZipCodeFailure)
                        function GetZipCodeSuccess(result) {
                            if (result.split("|")[0] != "SUCCESS") {
                                if (result != "") {
                                    alert(result);
                                }
                                ZipCode = "NO";
                                $find("<%= rtbStart.ClientID %>").set_value("");
                                $find("<%= rtbEnd.ClientID %>").set_value("");
                                $find("<%= rtbGeoZip.ClientID %>").set_value("");
                                $find("<%= rtbDescription.ClientID %>").set_value("");
                                document.getElementById("<%= hfZipRVSID.ClientID %>").value = "";
                                $find("<%= rntbRelativeVal.ClientID %>").set_value("");
                                $find("<%= rcbProcedure.ClientID %>").clearSelection("");
                                $find("<%= rcbProcedure.ClientID %>").clearItems();
                                $find("<%= rtbProcDesc.ClientID %>").set_value("");
                                $find("<%= rtbSubCode.ClientID %>").set_value("");
                                $find("<%= rcbRelModifier.ClientID %>").clearSelection("");
                                $find("<%= rcbRelModifier.ClientID %>").clearItems();
                                BindrgGeographicFactorEmptyGrid();
                            }
                            else {
                                ZipCode = "YES";
                                $find("<%= rtbStart.ClientID %>").set_value(result.split("|")[1]);
                                $find("<%= rtbEnd.ClientID %>").set_value(result.split("|")[2]);
                                $find("<%= rtbGeoZip.ClientID %>").set_value(result.split("|")[3]);
                                $find("<%= rtbDescription.ClientID %>").set_value(result.split("|")[4]);
                                document.getElementById("<%= hfZipRVSID.ClientID %>").value = result.split("|")[5];
                                $find("<%= rntbRelativeVal.ClientID %>").set_value(result.split("|")[6]);
                            }
                        }

                        function GetZipCodeFailure(result) {
                            alert(result.get_message());
                        }
                    }
                }

                function rcbProcedure_OnClientSelectedIndexChanged(sender, args) {
                    clearPriceUC();                  
                    var ZipRVSId = "";
                    var UCModule = $find("<%= rcbModule.ClientID %>").get_value();
                    var ProcedureCode = sender.get_value();
                    var UCSID = ucs_id;
                    ZipRVSId = document.getElementById("<%= hfZipRVSID.ClientID %>").value;
                    var RVModifier = $find("<%= rcbRelModifier.ClientID %>").get_value();

                    if (sender.get_value() != null) {
                        PageMethods.ValidateProcedureCode(UCModule, ProcedureCode, UCSID, ZipRVSId, RVModifier, GetValProcSuccess, GetValProcFailure)
                        function GetValProcSuccess(result) {
                            if (result.split("|")[0] != "SUCCESS") {
                                alert(result.split("|")[0]);
                                $find("<%= rtbProcDesc.ClientID %>").set_value(result.split("|")[1]);
                                $find("<%= rtbSubCode.ClientID %>").set_value(result.split("|")[2]);
                                $find("<%= rntbRelativeVal.ClientID %>").set_value(result.split("|")[3]);
                            }
                            else {
                                $find("<%= rtbProcDesc.ClientID %>").set_value(result.split("|")[1]);
                                $find("<%= rtbSubCode.ClientID %>").set_value(result.split("|")[2]);
                                $find("<%= rntbRelativeVal.ClientID %>").set_value(result.split("|")[3]);
                            }
                        }
                        function GetValProcFailure(result) {
                            alert(result.get_message());
                        }
                    }
                }

                function rcbRelModifier_OnClientSelectedIndexChanged(sender, args) {
                    var ucModule = $find("<%= rcbModule.ClientID %>").get_value();
                    var procedureCode = $find("<%= rcbProcedure.ClientID %>").get_value();
                    var ucsID = ucs_id;
                    var zipRVSID = document.getElementById("<%= hfZipRVSID.ClientID %>").value;
                    var rvModifier = sender.get_text();
                    if (sender.get_value() != null) {
                        PageMethods.GetRelativeValue(ucModule, procedureCode, ucsID, zipRVSID, rvModifier, GetRelativeValueSuccess, GetRelativeValueFailure)
                        function GetRelativeValueSuccess(result) {
                            if (result.split("|")[0] != "SUCCESS") {
                                alert(result);
                                $find("<%= rntbRelativeVal.ClientID %>").set_value("");
                            }
                            else {
                                $find("<%= rntbRelativeVal.ClientID %>").set_value(result.split("|")[1]);
                            }
                        }
                        function GetRelativeValueFailure(result) {
                            alert(result.get_message());
                        }
                    }
                }

                function rgGeographicFactor_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (document.getElementById("<%= hfUCSID.ClientID %>").value == "") {
                        BindrgGeographicFactorEmptyGrid()
                    }

                    else {
                        if (150 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgGeographicFactor.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgGeographicFactor.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = (150 * 0.67) + "px";
                            $find("<%= rgGeographicFactor.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgGeographicFactor.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }


                function BindrgGeographicFactorEmptyGrid() {
                    var rgGeographicFactor = $find("<%= rgGeographicFactor.ClientID%>").get_masterTableView();
                    rgGeographicFactor.set_virtualItemCount(0);
                    rgGeographicFactor.set_dataSource(new Array());
                    rgGeographicFactor.dataBind();

                    var scrollArea = $find("<%= rgGeographicFactor.ClientID %>").GridDataDiv;
                    scrollArea.style.height = "30px"
                }

                function BindGeoFactor() {
                    var UCSID = ucs_id;
                    var geoZip = $find("<%= rtbGeoZip.ClientID %>").get_value();
                    var moduleval = $find("<%= rcbModule.ClientID %>").get_value();
                    var procVal = $find("<%= rcbProcedure.ClientID %>").get_value();
                    var RelativeVal = $find("<%= rntbRelativeVal.ClientID %>").get_value();

                    $find("<%= ralpUCRates.ClientID %>").show("<%= tblUsualAndCustomary.ClientID %>");

                    PageMethods.ShowGeoFactor(UCSID, geoZip, procVal, moduleval, RelativeVal, GetFactorSuccess, GetFactorFailure)
                    function GetFactorSuccess(result) {
                        var rgGeographicFactor = $find("<%= rgGeographicFactor.ClientID %>").get_masterTableView();

                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgGeographicFactor.set_virtualItemCount(result[0].RowCount);
                                rgGeographicFactor.set_dataSource(result);
                                rgGeographicFactor.dataBind();
                                rgGeographicFactor_OnGridCreated($find("<%= rgGeographicFactor.ClientID %>"), '');
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            $find("<%= ralpUCRates.ClientID %>").hide("<%= tblUsualAndCustomary.ClientID %>");
                            BindrgGeographicFactorEmptyGrid();

                        }
                        $find("<%= ralpUCRates.ClientID %>").hide("<%= tblUsualAndCustomary.ClientID %>");
                    }
                    function GetFactorFailure(result) {
                        alert(result.get_message());
                    }
                }

                function rbtnShowUCFactors_OnClientClicked(sender, args) {
                    var UCSID = ucs_id;
                    var geoZip = $find("<%= rtbGeoZip.ClientID %>").get_value();
                    var moduleval = $find("<%= rcbModule.ClientID %>").get_value();
                    var procVal = $find("<%= rcbProcedure.ClientID %>").get_value();
                    var ZipRVSID = document.getElementById("<%= hfZipRVSID.ClientID %>").value;
                    var RVModifier = "";
                    if ($find("<%= rcbRelModifier.ClientID %>").get_value() != "") {
                        RVModifier = $find("<%= rcbRelModifier.ClientID %>").get_value();
                    }
                    else {
                         RVModifier = ""
                    }                    
                    PageMethods.RelValCount(procVal, ZipRVSID, moduleval, UCSID, RVModifier, GetRelValCountSuccess, GetRelValCountFailure)
                    function GetRelValCountSuccess(result) {
                        if (result > 1) {
                            alert("Too many rows found. Contact Support.");
                            PageMethods.GeoFactorCount(UCSID, geoZip, moduleval, procVal, GetCountSuccess, GetCountFailure)
                            function GetCountSuccess(result) {
                                if (result == 0) {
                                    alert("Geographic Factor not found.");
                                }
                                else {
                                    BindGeoFactor();
                                }
                            }
                            function GetCountFailure(result) {
                                alert(result.get_message());
                            }
                        }
                        else {
                            PageMethods.GeoFactorCount(UCSID, geoZip, moduleval, procVal, GetCountSuccess, GetCountFailure)
                            function GetCountSuccess(result) {
                                if (result == 0) {
                                    alert("Geographic Factor not found.");
                                }
                                else {
                                    BindGeoFactor();
                                }
                            }
                            function GetCountFailure(result) {
                                alert(result.get_message());
                            }
                        }
                    }
                    function GetRelValCountFailure(result) {
                        alert(result.get_message());
                    }
                    
                }

                function rbtnShowUCFactors_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfUCSID.ClientID%>").value == "") {
                        alert("U&C Module must be chosen before viewing factors.");
                        args.set_cancel(true);
                    }
                    if ($find("<%= rcbModule.ClientID %>").get_value() == "") {
                        alert("U&C Module must be chosen before viewing factors.");
                        args.set_cancel(true);
                    }
                    if ($find("<%= rtbZipCode.ClientID %>").get_value() == "" || ZipCode == "NO") {
                        alert("Zip Code must be entered before viewing factors.");
                        args.set_cancel(true);
                    }
                    if ($find("<%= rcbProcedure.ClientID %>").get_value() == "") {
                        alert("Procedure Code must be entered before viewing factors.");
                        args.set_cancel(true);
                    }
                }

                function rbtnCalcUC_OnClientClicking(sender, args) {
                    if ($find("<%= rcbTypeOfServ.ClientID %>").get_value() == "") {
                        alert("Type of Service must be entered before calculating U&C.");
                        args.set_cancel(true);
                    }
                    if ($find("<%=rcbPercentile.ClientID %>").get_value() == "") {
                        alert("Percentile must be entered before calculating U&C.");
                        args.set_cancel(true);
                    }
                    if ($find("<%= rcbProcedure.ClientID %>").get_value() == "") {
                        alert("Procedure must be entered before calculating U&C.");
                        args.set_cancel(true);
                    }
                    if ($find("<%= rtbZipCode.ClientID %>").get_value() == "") {
                        alert("ZIP Code must be entered before calculating U&C.");
                        args.set_cancel(true);
                    }
                }

                function rbtnCalcUC_OnClientClicked(sender, args) {
                    var TosCode = $find("<%= rcbTypeOfServ.ClientID %>").get_value();
                    var ProcCode = $find("<%= rcbProcedure.ClientID %>").get_value();
                    var ModCode = "";
                    if ($find("<%= rcbModifier.ClientID %>").get_value() != "") {
                        ModCode = $find("<%= rcbModifier.ClientID %>").get_value();
                    }
                    var ZipCode = $find("<%= rtbZipCode.ClientID %>").get_value();
                    var Percen = $find("<%= rcbPercentile.ClientID %>").get_value();
                    var UnitVal = "";
                    if ($find("<%= rntbUnits.ClientID %>").get_value() != "") {
                        UnitVal = $find("<%= rntbUnits.ClientID %>").get_value();
                    }

                    var UnitType = "";
                    if ($find("<%= rcbUnitType.ClientID %>").get_value() != "") {
                       UnitType =  $find("<%= rcbUnitType.ClientID %>").get_value();
                    }
                    var UCSID = ucs_id;
                    PageMethods.GetUCValue(TosCode, ProcCode, ModCode, ZipCode, Percen, UnitVal, UnitType, UCSID, GetUCValueSuccess, GetUCValueFailure)
                    function GetUCValueSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            $find(sender.get_id().replace("rbtnCalcUC", "rntbUC")).set_value(result.split("|")[1]);
                        }
                        else {
                            alert(result.split("|")[1])
                        }
                    }

                    function GetUCValueFailure(result) {
                        alert(result.get_message());
                    }
                }


                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }
                function rcbProcedure_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["Module"] = $find("<%= rcbModule.ClientID %>").get_value();
                    args.get_context()["UcsId"] = document.getElementById("<%= hfUCSID.clientID%>").value;
                }
                var alertFlag = "YES";
                function rcbProcedure_OnClientItemsRequested(sender, args) {
                    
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }
                function rcbProcedure_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rcbRelModifier.ClientID %>").clearSelection("");
                        $find("<%= rcbRelModifier.ClientID %>").clearItems();
                        $find("<%= rntbRelativeVal.ClientID %>").set_value("");
                        $find("<%= rcbProcedure.ClientID %>").set_text("");
                        $find("<%= rtbProcDesc.ClientID %>").set_value("");
                        $find("<%= rtbSubCode.ClientID %>").set_value("");
                    }
                }

                function rcbRelModifier_OnClientItemsRequesting(sender, args) {
                    args.get_context()["Module"] = $find("<%= rcbModule.ClientID %>").get_value();
                    args.get_context()["Proccode"] = $find("<%= rcbProcedure.ClientID %>").get_value();
                    args.get_context()["Ziprvsid"] = document.getElementById("<%= hfZipRVSID.ClientID %>").value;
                    args.get_context()["UcsID"] = document.getElementById("<%= hfUCSID.clientID%>").value;
                }
                var alertFlag = "YES";
                function rcbRelModifier_OnClientItemsRequested(sender, args) {
                    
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }                

                function rgGeographicFactor_OnCommand(sender, args) { }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblUsualAndCustomary" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table width="750px" style="table-layout: fixed;">
                        <tr>
                            <td style="width: 30px;">
                                <asp:ImageButton ID="imgFind" runat="server" ImageUrl="~/Picture/FindImage.jpg" Width="18px"
                                    Height="18px" ToolTip="Enter value for Find" OnClientClick="return imgFind_OnClientClick(this)" />
                            </td>
                            <td style="width: 80px;">
                                <asp:Label ID="lblUandCSource" runat="server" Text="U&C Source"></asp:Label>
                            </td>
                            <td style="width: 140px;">
                                <telerik:RadTextBox ID="rtbUandCSource" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="120px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 80px;">
                                <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                            </td>
                            <td style="width: 390px;">
                                <telerik:RadTextBox ID="rtbDesc" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="390px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 30px;">
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblModVersion" runat="server" width="750px" style="table-layout: fixed;">
                        <tr>
                            <td style="width: 30px;">
                            </td>
                            <td style="width: 80px;">
                                <asp:Label ID="lblModule" runat="server" Text="Module"></asp:Label>
                            </td>
                            <td style="width: 140px;">
                                <telerik:RadComboBox ID="rcbModule" runat="server" Width="120px" OnClientSelectedIndexChanged="rcbModule_OnClientSelectedIndexChanged"
                                    Filter="StartsWith" MarkFirstMatch="true" AutoPostBack="false" AllowCustomText="true"
                                    HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Value="AMBULATORY" Text="AMBULATORY" />
                                        <telerik:RadComboBoxItem runat="server" Value="ANESTHESIA" Text="ANESTHESIA" />
                                        <telerik:RadComboBoxItem runat="server" Value="DENTAL" Text="DENTAL" />
                                        <telerik:RadComboBoxItem runat="server" Value="MEDICAL" Text="MEDICAL" Selected="true" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td style="width: 80px;">
                                <asp:Label ID="lblVersion" runat="server" Text="Version"></asp:Label>
                            </td>
                            <td style="width: 120px;">
                                <telerik:RadTextBox ID="rtbVersion" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="100px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 300px;">
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblZipCode" runat="server" width="750px" style="table-layout: fixed;">
                        <tr>
                            <td style="width: 30px;">
                            </td>
                            <td style="width: 80px;">
                                <asp:Label ID="lblZipCode" runat="server" Text="Zip Code"></asp:Label>
                            </td>
                            <td style="width: 50px;">
                                <telerik:RadTextBox ID="rtbZipCode" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="50px" onkeydown="PreventBackSpaceTemp(this, event);">
                                    <ClientEvents OnValueChanged="rtbZipCode_OnValueChanged" />
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 30px;">
                                <asp:Label ID="lblStart" runat="server" Text="Start"></asp:Label>
                            </td>
                            <td style="width: 50px;">
                                <telerik:RadTextBox ID="rtbStart" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="40px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 40px;">
                                <asp:Label ID="lblEnd" runat="server" Text="End"></asp:Label>
                            </td>
                            <td style="width: 40px;">
                                <telerik:RadTextBox ID="rtbEnd" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="40px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 70px;">
                                <asp:Label ID="lblGeoZip" runat="server" Text="Geo Zip"></asp:Label>
                            </td>
                            <td style="width: 40px;">
                                <telerik:RadTextBox ID="rtbGeoZip" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="40px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 80px;">
                                <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                            </td>
                            <td style="width: 280px;">
                                <telerik:RadTextBox ID="rtbDescription" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="280px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 40px;">
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblProcedure" runat="server" width="750px" style="table-layout: fixed;">
                        <tr>
                            <td style="width: 30px;">
                            </td>
                            <td style="width: 80px;">
                                <asp:Label ID="lblProcedure" runat="server" Text="Procedure"></asp:Label>
                            </td>
                            <td style="width: 140px;">
                                <telerik:RadComboBox ID="rcbProcedure" runat="server" AppendDataBoundItems="true"
                                    Width="120px" Height="300" EmptyMessage="Select" DropDownWidth="650px" HighlightTemplatedItems="true"
                                    TabIndex="2" EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientItemsRequesting="rcbProcedure_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbProcedure_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbProcedure_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                    OnClientDropDownClosed="rcbProcedure_OnClientDropDownClosed" Filter="StartsWith"
                                    AutoPostBack="false">
                                    <HeaderTemplate>
                                        <table width="490px" style="table-layout: fixed;">
                                            <tr>
                                                <td style="width: 200px">
                                                    <asp:Label ID="lblhdrProcCode" runat="server" Text="Procedure Code"></asp:Label>
                                                </td>
                                                <td style="width: 250px">
                                                    <asp:Label ID="lblhdrDesc" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td style="width: 150px">
                                                    <asp:Label ID="lblhdrSubcode" runat="server" Text="Subcode"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                                          <table width="490Px" style="table-layout: fixed;">
                                                                           <tr>
                                                                            <td style="width: 200px">
                                                   #= Text #
                                                </td>
                                                <td style="width: 250px">
                                                    #= Attributes.description #    
                                                </td>
                                                <td style="width: 150px">
                                                    #= Attributes.subcode #    
                                                </td></tr>
                                                                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="UsualAndCustomaryRates.aspx" Method="GetrcbProcedure">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td style="width: 80px;">
                                <asp:Label ID="lblProcDesc" runat="server" Text="Description"></asp:Label>
                            </td>
                            <td style="width: 260px;">
                                <telerik:RadTextBox ID="rtbProcDesc" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="255px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 80px;">
                                <asp:Label ID="lblRelModifier" runat="server" Text="Modifier"></asp:Label>
                                <%--<asp:Label ID="lblSubCode" runat="server" Text="Sub Code"></asp:Label>--%>
                            </td>
                            <td style="width: 40px;">
                                <telerik:RadComboBox ID="rcbRelModifier" runat="server" EnableLoadOnDemand="true"
                                    MarkFirstMatch="true" OnClientItemsRequesting="rcbRelModifier_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbRelModifier_OnClientItemsRequested" OnClientKeyPressing="OnClientKeyPressing"
                                    ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith" AutoPostBack="false" OnClientSelectedIndexChanged="rcbRelModifier_OnClientSelectedIndexChanged">
                                    <HeaderTemplate>
                                        <table width="100Px" style="table-layout: fixed;">
                                            <tr>
                                                <td style="width: 80px">
                                                    <asp:Label ID="lblRelValModifier" runat="server" Text="Modifier"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table width="100Px" style="table-layout: fixed;">
                                                                           <tr>
                                                                            <td style="width: 80px">
                                                   #= Text #
                                                </td>                                                
                                               </tr>
                                                                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Method="GetRelModifier" Path="UsualAndCustomaryRates.aspx">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>                               
                            </td>
                            <td style="width: 100px;">
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblRelativeVal" runat="server" width="750px" style="table-layout: fixed;">
                        <tr>
                            <td style="width: 30px;">
                            </td>
                            <td style="width: 80px;">
                                <asp:Label ID="lblSubCode" runat="server" Text="Sub Code"></asp:Label>                                
                            </td>
                            <td style="width: 140px;">
                                  <telerik:RadTextBox ID="rtbSubCode" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="50px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>                               
                            </td>
                            <td style="width: 80px;">
                                <asp:Label ID="lblRelativeVal" runat="server" Text="Relative Val"></asp:Label>
                            </td>
                            <td style="width: 250px;">
                                 <telerik:RadNumericTextBox ID="rntbRelativeVal" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="120px" NumberFormat-DecimalDigits="3" Style="text-align: right" ReadOnly="true"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadNumericTextBox>
                            </td>
                            <td style="width: 80px;">
                            </td>
                            <td style="width: 40px;">
                            </td>
                            <td style="width: 100px;">
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblShowUCFactor" runat="server" width="750px" style="table-layout: fixed;">
                        <tr>
                            <td style="width: 30px;">
                            </td>
                            <td style="width: 80px;">
                            </td>
                            <td style="width: 140px;">
                                <telerik:RadButton ID="rbtnShowUCFactors" runat="server" AutoPostBack="false" Text="Show UC Factors"
                                    OnClientClicking="rbtnShowUCFactors_OnClientClicking" ToolTip="Enter value for Show U&C Factors"
                                    Width="120px" OnClientClicked="rbtnShowUCFactors_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                            <td style="width: 500px;">
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="100%">
                        <tr>
                            <td style="width: 10%">
                            </td>
                            <td style="width: 90%">
                                <fieldset style="width: 750px">
                                    <legend>
                                        <asp:Label ID="lblPriceUC" runat="server" Text="Price U&C"></asp:Label>
                                    </legend>
                                    <table width="750px" style="table-layout: fixed;">
                                        <tr>
                                            <td style="width: 20px;">
                                            </td>
                                            <td style="width: 100px;">
                                                <asp:Label ID="lblTypeOfServ" runat="server" Text="Type of Service"></asp:Label>
                                            </td>
                                            <td style="width: 140px;">
                                                <telerik:RadComboBox ID="rcbTypeOfServ" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                    AllowCustomText="true" AutoPostBack="false" EnableLoadOnDemand="true" OnClientKeyPressing="OnClientKeyPressing"
                                                    Width="120px" AppendDataBoundItems="true" EmptyMessage="Select" HighlightTemplatedItems="true"
                                                    ChangeTextOnKeyBoardNavigation="true" DropDownWidth="500px">
                                                    <HeaderTemplate>
                                                        <table id="tblhdrTOS" runat="server" width="470px">
                                                            <tr>
                                                                <td style="width: 170px">
                                                                    <asp:Label ID="lblhdrTOSCode" runat="server" Text="Code"></asp:Label>
                                                                </td>
                                                                <td style="width: 300px">
                                                                    <asp:Label ID="lblhdrTOSDesc" runat="server" Text="Description"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                                          <table width="470Px" style="table-layout: fixed;">
                                                                           <tr>
                                                                            <td style="width: 170px">
                                                   #= Text #
                                                </td>
                                                <td style="width: 300px">
                                                    #= Attributes.description #    
                                                </td>
                                               </tr>
                                                                                        </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="UsualAndCustomaryRates.aspx" Method="GetTypeofService">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td style="width: 80px;">
                                                <asp:Label ID="lblModifier" runat="server" Text="Modifier"></asp:Label>
                                            </td>
                                            <td style="width: 140px;">
                                                <telerik:RadComboBox ID="rcbModifier" runat="server" Width="120px" EnableLoadOnDemand="true"
                                                    EmptyMessage="Select" AppendDataBoundItems="true" DropDownWidth="550px" Filter="StartsWith" AllowCustomText="true"
                                                    MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                    <HeaderTemplate>
                                                        <table id="tblhdrMod" runat="server" width="470px">
                                                            <tr>
                                                                <td style="width: 170px">
                                                                    <asp:Label ID="lblModCode" runat="server" Text="Code"></asp:Label>
                                                                </td>
                                                                <td style="width: 300px">
                                                                    <asp:Label ID="lblhdrModDesc" runat="server" Text="Description"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                                          <table width="470Px" style="table-layout: fixed;">
                                                                           <tr>
                                                                            <td style="width: 170px">
                                                   #= Value #
                                                </td>
                                                <td style="width: 300px">
                                                    #= Attributes.description #    
                                                </td>
                                               </tr>
                                                                                        </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="UsualAndCustomaryRates.aspx" Method="GetModifiers">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td style="width: 80px;">
                                                <asp:Label ID="lblPercentile" runat="server" Text="Percentile"></asp:Label>
                                            </td>
                                            <td style="width: 140px;">
                                                <telerik:RadComboBox ID="rcbPercentile" runat="server" Width="120px" Filter="StartsWith"
                                                    MarkFirstMatch="true" AutoPostBack="false" EnableLoadOnDemand="true" AllowCustomText="true"
                                                    HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Value="95" Text="95" />
                                                        <telerik:RadComboBoxItem Value="90" Text="90" />
                                                        <telerik:RadComboBoxItem Value="85" Text="85" />
                                                        <telerik:RadComboBoxItem Value="80" Text="80" />
                                                        <telerik:RadComboBoxItem Value="75" Text="75" />
                                                        <telerik:RadComboBoxItem Value="70" Text="70" />
                                                        <telerik:RadComboBoxItem Value="60" Text="60" />
                                                        <telerik:RadComboBoxItem Value="50" Text="50" />
                                                        <telerik:RadComboBoxItem Value="40" Text="40" />
                                                        <telerik:RadComboBoxItem Value="30" Text="30" />
                                                        <telerik:RadComboBoxItem Value="25" Text="25" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td style="width: 40px;">
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="750px" style="table-layout: fixed;">
                                        <tr>
                                            <td style="width: 20px;">
                                            </td>
                                            <td style="width: 100px;">
                                                <asp:Label ID="lblUnits" runat="server" Text="Units"></asp:Label>
                                            </td>
                                            <td style="width: 140px;">
                                                <telerik:RadNumericTextBox ID="rntbUnits" runat="server" Width="120px" Style="text-align: right"
                                                    NumberFormat-DecimalDigits="2" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadNumericTextBox>
                                            </td>
                                            <td style="width: 80px;">
                                                <asp:Label ID="lblUnitType" runat="server" Text="Unit Type"></asp:Label>
                                            </td>
                                            <td style="width: 140px;">
                                                <telerik:RadComboBox ID="rcbUnitType" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                    AllowCustomText="true" HighlightTemplatedItems="true" Width="120px" DropDownWidth="370px"
                                                    DataValueField="ID" DataTextField="ID" OnClientKeyPressing="OnClientKeyPressing">
                                                    <HeaderTemplate>
                                                        <table width="360px">
                                                            <tr>
                                                                <td align="left" style="width: 80px">
                                                                    <asp:Label ID="lblHdrValue" runat="server" Text="Value"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 100px">
                                                                    <asp:Label ID="lblHdrMeaning" runat="server" Text="Meaning"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 170px">
                                                                    <asp:Label ID="lblHdrAbbr" runat="server" Text="Abbreviation"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <table width="360px">
                                                            <tr>
                                                                <td align="left" style="width: 80px; vertical-align: top">
                                                                    <asp:Label ID="lblItmsValue" runat="server" Text='<%# Eval("ID")%>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 100px; vertical-align: top">
                                                                    <asp:Label ID="lblItmsMeaning" runat="server" Text='<%# Eval("Name")%>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 170px; vertical-align: top">
                                                                    <asp:Label ID="lblItmsAbbr" runat="server" Text='<%# Eval("Attribute1")%>' SkinID="NoBold"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td style="width: 270px;">
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="750px" style="table-layout: fixed;">
                                        <tr>
                                            <td style="width: 20px;">
                                            </td>
                                            <td style="width: 100px;">
                                            </td>
                                            <td style="width: 140px;">
                                                <telerik:RadButton ID="rbtnCalcUC" runat="server" Text="Calculate UC" OnClientClicking="rbtnCalcUC_OnClientClicking"
                                                    ToolTip="Enter value for Calculate UC" AutoPostBack="false" Width="120px" OnClientClicked="rbtnCalcUC_OnClientClicked">
                                                </telerik:RadButton>
                                            </td>
                                            <td style="width: 80px;">
                                                <asp:Label ID="lblUC" runat="server" Text="UC"></asp:Label>
                                            </td>
                                            <td style="width: 140px;">
                                                <telerik:RadNumericTextBox ID="rntbUC" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    Width="120px" NumberFormat-DecimalDigits="2" Style="text-align: right" ReadOnly="true"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadNumericTextBox>
                                            </td>
                                            <td style="width: 270px;">
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblGeoFact" runat="server" Text="Geographic Factors"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblUCGeoFactors" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgGeographicFactor" runat="server" Width="100%">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgGeographicFactor_OnGridCreated" OnCommand="rgGeographicFactor_OnCommand" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" Width="100%">
                                        <NoRecordsTemplate>
                                            <div align="left">
                                                No records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn HeaderText="Conv Factor" DataField="con_fac_id" HeaderStyle-Width="100px"
                                                DataType="System.Int32" ItemStyle-Width="100px" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" DataFormatString="{0:n}">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Procedure Start" DataField="procedure_code_start"
                                                HeaderStyle-Width="120px" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Procedure End" DataField="procedure_code_end"
                                                HeaderStyle-Width="120px" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="95th" DataField="pctl95" DataFormatString="{0:n3}"
                                                HeaderStyle-Width="120px" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="90th" DataField="pctl90" DataFormatString="{0:n3}"
                                                HeaderStyle-Width="120px" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="85th" DataField="pctl85" DataFormatString="{0:n3}"
                                                HeaderStyle-Width="120px" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="80th" DataField="pctl80" DataFormatString="{0:n3}"
                                                HeaderStyle-Width="120px" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="75th" DataField="pctl75" DataFormatString="{0:n3}"
                                                HeaderStyle-Width="120px" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="60th" DataField="pctl60" DataFormatString="{0:n3}"
                                                HeaderStyle-Width="120px" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="50th" DataField="pctl50" DataFormatString="{0:n3}"
                                                HeaderStyle-Width="120px" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblUAndCRate" runat="server">
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwUandCRateSource" runat="server" Title="U&C Rate Sources"
                                    VisibleStatusbar="false" Width="660px" Height="320px" Modal="true" Behaviors="Move,Close"
                                    KeepInScreenBounds="true" OnClientShow="rwUandCRateSource_OnClientShow">
                                    <ContentTemplate>
                                        <table id="tblUandCRateSource" runat="server">
                                            <tr>
                                                <td colspan="2">
                                                    <telerik:RadGrid ID="rgUandCRateSource" runat="server" Width="620px" DataSourceID="sdsUCSources"
                                                        AutoGenerateColumns="false">
                                                        <ClientSettings ClientEvents-OnGridCreated="rgUandCRateSource_GridCreated" Selecting-AllowRowSelect="true"
                                                            ClientEvents-OnRowSelected="rgUandCRateSource_OnRowSelected" Scrolling-AllowScroll="true"
                                                            Scrolling-UseStaticHeaders="true" Scrolling-ScrollHeight="300px">
                                                        </ClientSettings>
                                                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                            ClientDataKeyNames="ucs_id,ucs_code,description" CommandItemDisplay="None">
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display.</center>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                                                </telerik:GridClientSelectColumn>
                                                                <telerik:GridBoundColumn HeaderText="Ucs Code" DataField="ucs_code" HeaderStyle-Font-Bold="true"
                                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="100px"
                                                                    ItemStyle-Width="100px">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Description" DataField="description" HeaderStyle-Font-Bold="true"
                                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </ContentTemplate>
                                </telerik:RadWindow>
                                <asp:SqlDataSource ID="sdsUCSources" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT 
                                ucs_id
                                , ucs_code
                                , description
                                , allow_modifications
                        FROM 
	                            u_c_sources uc
                                 WHERE
                                                                      ucs_code LIKE '%FAIR%'"></asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
