<%@ Page Language="VB" AutoEventWireup="false" CodeFile="HDHPAccumulatorsSetup.aspx.vb"
    Inherits="Claims_HDHPAccumulatorsSetup" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .SmallCheckbox input
        {
            width: 20px;
            height: 11px;
        }
    </style>
</head>
<body>
    <form id="fmHDHP" runat="server">
    <telerik:RadScriptManager ID="rsmHDHPHDHPAccumulators" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpHDHPAccumulators" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbHDHPAccumulators" runat="server">
        <script type="text/javascript">
            var alertFlag = 'YES';
            var HDHPAccumulatorsXML = "";

            function pageLoad() {
                if ($telerik.findElement($find("<%= rgHDHPAccumulators.ClientID %>").get_element(), "lnkHDHPAccumulatorsShowFilter").innerHTML == "Hide Filter") {
                    $telerik.findElement($find("<%= rgHDHPAccumulators.ClientID %>").get_element(), "lnkHDHPAccumulatorsShowFilter").click();
                }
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function rgHDHPAccumulators_OnClientItemsRequested(sender, args) {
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

            function rcbgroup_OnClientItemsRequested(sender, args) {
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
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            function rgHDHPAccumulators_OnGridCreated(sender, args) {
                var browserWinHeight;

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
                browserWinHeight = browserWinHeight - 30;
                var provdecidedHt = browserWinHeight * 0.72;
                var scrollArea = $find("<%= rgHDHPAccumulators.ClientID %>").GridDataDiv;
                var dataHeight = $find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView().get_element().clientHeight;

                if (provdecidedHt < 50)
                    provdecidedHt = 50;

                if (scrollArea != null) {

                    if (provdecidedHt > dataHeight) {

                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgHDHPAccumulators.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgHDHPAccumulators.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%"
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgHDHPAccumulators.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgHDHPAccumulators.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }

                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }

            function rgHDHPAccumulators_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rgHDHPAccumulators_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    if ($find("<%= rgHDHPAccumulators.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes.");
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView().clearSelectedItems();
                        BindHDHPAccumulators();
                    }
                }
            }

            function rgHDHPAccumulators_OnRowDataBound(sender, args) {

                var cbApplyDedFamFlag = args.get_item().findElement("cbApplyDedFamFlag");
                if (cbApplyDedFamFlag != null) {
                    if (args.get_dataItem()["Ded_flag"] == "Y") {
                        cbApplyDedFamFlag.checked = true;
                    }
                    else {
                        cbApplyDedFamFlag.checked = false;
                    }
                }

                var cbApplyOopFamFlag = args.get_item().findElement("cbApplyOopFamFlag");
                if (cbApplyOopFamFlag != null) {
                    if (args.get_dataItem()["OOP_flag"] == "Y") {
                        cbApplyOopFamFlag.checked = true;
                    }
                    else {
                        cbApplyOopFamFlag.checked = false;
                    }
                }

                var cbApplyPslFamFlag = args.get_item().findElement("cbApplyPslFamFlag");
                if (cbApplyPslFamFlag != null) {
                    if (args.get_dataItem()["psl_flag"] == "Y") {
                        cbApplyPslFamFlag.checked = true;
                    }
                    else {
                        cbApplyPslFamFlag.checked = false;
                    }
                }

                if (args.get_item().findElement("DeleteCommand") != null) {
                    args.get_item().findElement("DeleteCommand").setAttribute("hdhp_acc_id", args.get_dataItem()["hdhp_acc_id"]);
                    args.get_item().findElement("DeleteCommand").setAttribute("grp_num", args.get_dataItem()["grp_num"]);
                    args.get_item().findElement("DeleteCommand").setAttribute("onclick", "javascript:return DeleteHDHPAccumulators(this);");
                }
            }

            function rgHDHPAccumulators_OnBatchEditOpening(sender, args) {
                if (args.get_row().id.split("__")[1] >= 0) {
                    if (args.get_columnUniqueName() == "grp_num") {
                        args.set_cancel(true);
                    }
                }
            }

            function rgHDHPAccumulators_OnBatchEditOpened(sender, args) {
                if (args.get_row().id.split("__")[1] <= -1) {
                    if (args.get_columnUniqueName() == "vendor") {
                           $telerik.findControl(document, "rcbVendor").set_text("CERPASS");
                    }
                }

                if (args.get_columnUniqueName() == "Ded_flag" || args.get_columnUniqueName() == "OOP_flag" || args.get_columnUniqueName() == "psl_flag") {
                    if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                        var element = document.createElement("input");
                        element.setAttribute("type", "checkbox");
                        element.setAttribute("disabled", "true");
                        element.style.textAlign = "center";
                        args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                        args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                    }
                }
            }

            function rgHDHPAccumulators_OnBatchEditCellValueChanged(sender, args) {
                if (args.get_row().id.toString().indexOf("-") == -1) {
                    if (args.get_columnUniqueName() == "grp_id" || args.get_columnUniqueName() == "plan_num" || args.get_columnUniqueName() == "acc_id_ded" || args.get_columnUniqueName() == "Ded_flag" || args.get_columnUniqueName() == "acc_id_oop" || args.get_columnUniqueName() == "OOP_flag" || args.get_columnUniqueName() == "acc_id_psl" || args.get_columnUniqueName() == "psl_flag" || args.get_columnUniqueName() == "acc_id_lmax" || args.get_columnUniqueName() == "vendor" || args.get_columnUniqueName() == "notes") {
                        var dataItem = args.get_row().control;
                        var hdhp_acc_id = dataItem.getDataKeyValue("hdhp_acc_id");
                        var Oldgrp_num = dataItem.getDataKeyValue("grp_id");
                        var Oldplan_num = dataItem.getDataKeyValue("plan_num");
                        var OldDeductable = dataItem.getDataKeyValue("acc_id_ded");
                        var OldDed_flag = dataItem.getDataKeyValue("Ded_flag");
                        var OldOOP = dataItem.getDataKeyValue("acc_id_oop");
                        var OldOOP_flag = dataItem.getDataKeyValue("OOP_flag");
                        var Oldpsl = dataItem.getDataKeyValue("acc_id_psl");
                        var Oldpsl_flag = dataItem.getDataKeyValue("psl_flag");
                        var Oldlife_max = dataItem.getDataKeyValue("acc_id_lmax");
                        var Oldvendor = dataItem.getDataKeyValue("vendor");
                        var Oldnotes = dataItem.getDataKeyValue("notes");

                        //grp_num
                        if (args.get_columnUniqueName() == "grp_id") {
                            var Newgrp_num = args.get_editorValue();
                            var Newplan_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "plan_num"));
                            var NewDeductable = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_ded"));
                            var NewDed_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Ded_flag")) == true)
                                NewDed_flag = "Y";
                            else
                                NewDed_flag = "N";
                            var NewOOP = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_oop"));
                            var NewOOP_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "OOP_flag")) == true)
                                NewOOP_flag = "Y";
                            else
                                NewOOP_flag = "N";
                            var Newpsl = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_psl"));
                            var Newpsl_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "psl_flag")) == true)
                                Newpsl_flag = "Y";
                            else
                                Newpsl_flag = "N";
                            var Newlife_max = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_lmax"));
                            var Newvendor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "vendor"));
                            var Newnotes = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "notes"));
                        }

                        //plan_num
                        if (args.get_columnUniqueName() == "plan_num") {
                            var Newplan_num = args.get_editorValue();
                            var Newgrp_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                            var NewDeductable = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_ded"));
                            var NewDed_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Ded_flag")) == true)
                                NewDed_flag = "Y";
                            else
                                NewDed_flag = "N";
                            var NewOOP = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_oop"));
                            var NewOOP_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "OOP_flag")) == true)
                                NewOOP_flag = "Y";
                            else
                                NewOOP_flag = "N";
                            var Newpsl = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_psl"));
                            var Newpsl_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "psl_flag")) == true)
                                Newpsl_flag = "Y";
                            else
                                Newpsl_flag = "N";
                            var Newlife_max = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_lmax"));
                            var Newvendor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "vendor"));
                            var Newnotes = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "notes"));
                        }

                        //Deductable
                        if (args.get_columnUniqueName() == "acc_id_ded") {
                            var NewDeductable = args.get_editorValue();
                            var Newgrp_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                            var Newplan_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "plan_num"));
                            var NewDed_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Ded_flag")) == true)
                                NewDed_flag = "Y";
                            else
                                NewDed_flag = "N";
                            var NewOOP = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_oop"));
                            var NewOOP_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "OOP_flag")) == true)
                                NewOOP_flag = "Y";
                            else
                                NewOOP_flag = "N";
                            var Newpsl = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_psl"));
                            var Newpsl_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "psl_flag")) == true)
                                Newpsl_flag = "Y";
                            else
                                Newpsl_flag = "N";
                            var Newlife_max = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_lmax"));
                            var Newvendor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "vendor"));
                            var Newnotes = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "notes"));
                        }

                        //Ded_flag
                        if (args.get_columnUniqueName() == "Ded_flag") {
                            var NewDed_flag;
                            if (args.get_editorValue() == true)
                                NewDed_flag = "Y";
                            else
                                NewDed_flag = "N";
                            var Newgrp_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                            var Newplan_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "plan_num"));
                            var NewDeductable = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_ded"));
                            var NewOOP = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_oop"));
                            var NewOOP_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "OOP_flag")) == true)
                                NewOOP_flag = "Y";
                            else
                                NewOOP_flag = "N";
                            var Newpsl = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_psl"));
                            var Newpsl_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "psl_flag")) == true)
                                Newpsl_flag = "Y";
                            else
                                Newpsl_flag = "N";
                            var Newlife_max = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_lmax"));
                            var Newvendor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "vendor"));
                            var Newnotes = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "notes"));
                        }

                        //OOP
                        if (args.get_columnUniqueName() == "acc_id_oop") {
                            var NewOOP = args.get_editorValue();
                            var Newgrp_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                            var Newplan_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "plan_num"));
                            var NewDeductable = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_ded"));
                            var NewDed_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Ded_flag")) == true)
                                NewDed_flag = "Y";
                            else
                                NewDed_flag = "N";
                            var NewOOP_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "OOP_flag")) == true)
                                NewOOP_flag = "Y";
                            else
                                NewOOP_flag = "N";
                            var Newpsl = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_psl"));
                            var Newpsl_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "psl_flag")) == true)
                                Newpsl_flag = "Y";
                            else
                                Newpsl_flag = "N";
                            var Newlife_max = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_lmax"));
                            var Newvendor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "vendor"));
                            var Newnotes = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "notes"));
                        }

                        //OOP_flag
                        if (args.get_columnUniqueName() == "OOP_flag") {
                            var NewOOP_flag;
                            if (args.get_editorValue() == true)
                                NewOOP_flag = "Y";
                            else
                                NewOOP_flag = "N";
                            var Newgrp_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                            var Newplan_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "plan_num"));
                            var NewDeductable = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_ded"));
                            var NewDed_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Ded_flag")) == true)
                                NewDed_flag = "Y";
                            else
                                NewDed_flag = "N";
                            var NewOOP = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_oop"));
                            var Newpsl = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_psl"));
                            var Newpsl_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "psl_flag")) == true)
                                Newpsl_flag = "Y";
                            else
                                Newpsl_flag = "N";
                            var Newlife_max = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_lmax"));
                            var Newvendor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "vendor"));
                            var Newnotes = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "notes"));
                        }

                        //psl
                        if (args.get_columnUniqueName() == "acc_id_psl") {
                            var Newpsl = args.get_editorValue();
                            var Newgrp_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                            var Newplan_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "plan_num"));
                            var NewDeductable = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_ded"));
                            var NewDed_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Ded_flag")) == true)
                                NewDed_flag = "Y";
                            else
                                NewDed_flag = "N";
                            var NewOOP = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_oop"));
                            var NewOOP_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "OOP_flag")) == true)
                                NewOOP_flag = "Y";
                            else
                                NewOOP_flag = "N";
                            var Newpsl_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "psl_flag")) == true)
                                Newpsl_flag = "Y";
                            else
                                Newpsl_flag = "N";
                            var Newlife_max = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_lmax"));
                            var Newvendor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "vendor"));
                            var Newnotes = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "notes"));
                        }

                        //psl_flag
                        if (args.get_columnUniqueName() == "psl_flag") {
                            var Newpsl_flag;
                            if (args.get_editorValue() == true)
                                Newpsl_flag = "Y";
                            else
                                Newpsl_flag = "N";
                            var Newgrp_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                            var Newplan_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "plan_num"));
                            var NewDeductable = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_ded"));
                            var NewDed_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Ded_flag")) == true)
                                NewDed_flag = "Y";
                            else
                                NewDed_flag = "N";
                            var NewOOP = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_oop"));
                            var NewOOP_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "OOP_flag")) == true)
                                NewOOP_flag = "Y";
                            else
                                NewOOP_flag = "N";
                            var Newpsl = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_psl"));
                            var Newlife_max = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_lmax"));
                            var Newvendor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "vendor"));
                            var Newnotes = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "notes"));
                        }

                        //life_max
                        if (args.get_columnUniqueName() == "acc_id_lmax") {
                            var Newlife_max = args.get_editorValue();
                            var Newgrp_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                            var Newplan_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "plan_num"));
                            var NewDeductable = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_ded"));
                            var NewDed_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Ded_flag")) == true)
                                NewDed_flag = "Y";
                            else
                                NewDed_flag = "N";
                            var NewOOP = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_oop"));
                            var NewOOP_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "OOP_flag")) == true)
                                NewOOP_flag = "Y";
                            else
                                NewOOP_flag = "N";
                            var Newpsl = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_psl"));
                            var Newpsl_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "psl_flag")) == true)
                                Newpsl_flag = "Y";
                            else
                                Newpsl_flag = "N";
                            var Newvendor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "vendor"));
                            var Newnotes = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "notes"));
                        }

                        //vendor
                        if (args.get_columnUniqueName() == "vendor") {
                            var Newvendor = args.get_editorValue();
                            var Newgrp_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                            var Newplan_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "plan_num"));
                            var NewDeductable = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_ded"));
                            var NewDed_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Ded_flag")) == true)
                                NewDed_flag = "Y";
                            else
                                NewDed_flag = "N";
                            var NewOOP = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_oop"));
                            var NewOOP_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "OOP_flag")) == true)
                                NewOOP_flag = "Y";
                            else
                                NewOOP_flag = "N";
                            var Newpsl = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_psl"));
                            var Newpsl_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "psl_flag")) == true)
                                Newpsl_flag = "Y";
                            else
                                Newpsl_flag = "N";
                            var Newlife_max = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_lmax"));
                            var Newnotes = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "notes"));
                        }

                        //notes
                        if (args.get_columnUniqueName() == "notes") {
                            var Newnotes = args.get_editorValue(); 
                            var Newgrp_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "grp_id"));
                            var Newplan_num = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "plan_num"));
                            var NewDeductable = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_ded"));
                            var NewDed_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Ded_flag")) == true)
                                NewDed_flag = "Y";
                            else
                                NewDed_flag = "N";
                            var NewOOP = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_oop"));
                            var NewOOP_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "OOP_flag")) == true)
                                NewOOP_flag = "Y";
                            else
                                NewOOP_flag = "N";
                            var Newpsl = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_psl"));
                            var Newpsl_flag;
                            if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "psl_flag")) == true)
                                Newpsl_flag = "Y";
                            else
                                Newpsl_flag = "N";
                            var Newlife_max = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "acc_id_lmax"));
                            var Newvendor = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "vendor"));
                        }

                        var rlHDHPAccumulators = $find("<%= rlHDHPAccumulators.ClientID %>");
                        var matchItem = rlHDHPAccumulators.findItemByValue(hdhp_acc_id);
                        if (Newpsl != "null") {
                            Newpsl = Newpsl;
                        }
                        else
                            Newpsl = "";
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(Newgrp_num + "|" + Newplan_num + "|" + NewDeductable + "|" + NewDed_flag + "|" + NewOOP + "|" + NewOOP_flag + "|" + Newpsl + "|" + Newpsl_flag + "|" + Newlife_max + "|" + Newvendor + "|" + Newnotes);
                            item.set_value(hdhp_acc_id);
                            rlHDHPAccumulators.trackChanges();
                            rlHDHPAccumulators.get_items().add(item);
                            rlHDHPAccumulators.commitChanges();
                        }
                        else {
                            if (Newgrp_num != Oldgrp_num || Newplan_num != Oldplan_num || NewDeductable != OldDeductable || NewDed_flag != OldDed_flag || NewOOP != OldOOP || NewOOP_flag != OldOOP_flag || Newpsl != Oldpsl || Newpsl_flag != Oldpsl_flag || Newlife_max != Oldlife_max || Newvendor != Oldvendor || Newnotes != Oldnotes) {
                                matchItem.set_text(Newgrp_num + "|" + Newplan_num + "|" + NewDeductable + "|" + NewDed_flag + "|" + NewOOP + "|" + NewOOP_flag + "|" + Newpsl + "|" + Newpsl_flag + "|" + Newlife_max + "|" + Newvendor + "|" + Newnotes);
                            }
                            else {
                                rlHDHPAccumulators.trackchanges();
                                rlHDHPAccumulators.get_items().remove(matchItem);
                                rlHDHPAccumulators.commitchanges();
                            }
                        }
                    }
                }
            }

            function BindHDHPAccumulators() {
                $find("<%= ralpHDHPAccumulators.ClientID %>").show("<%= tblHDHPAccumulators.ClientID %>");
                var rgHDHPAccumulators = $find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView();
                var GridHasChanges = $find("<%= rgHDHPAccumulators.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView());
                if (GridHasChanges == true)
                    ClearBatchEditingChanges($find("<%= rgHDHPAccumulators.ClientID %>"));
                DeleteNegativeIndexItem($find("<%= rgHDHPAccumulators.ClientID %>"));
                PageMethods.GetHDHPAccumulators(rgHDHPAccumulators.get_currentPageIndex(), rgHDHPAccumulators.get_pageSize(), rgHDHPAccumulators.get_sortExpressions().toString(), rgHDHPAccumulators.get_filterExpressions().toList(), GetHDHPAccumulatorsSuccess, GetHDHPAccumulatorsFailure);
                return false;
            }

            function GetHDHPAccumulatorsSuccess(result) {
                var rgHDHPAccumulators = $find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgHDHPAccumulators.set_virtualItemCount(result[0].RowCount);
                        rgHDHPAccumulators.set_dataSource(result);
                        rgHDHPAccumulators.clearSelectedItems();
                        rgHDHPAccumulators.dataBind();
                        rgHDHPAccumulators_OnGridCreated($find("<%= rgHDHPAccumulators.ClientID %>"), '');
                        if (rgHDHPAccumulators.get_selectedItems().length == 0)
                            rgHDHPAccumulators.selectItem(rgHDHPAccumulators.get_dataItems()[0].get_element());
                    }
                    else
                        alert(result[0].ErrMsg);
                }
                else {
                    BindEmptyHDHPAccumulators();
                    $find("<%= ralpHDHPAccumulators.ClientID %>").hide("<%= tblHDHPAccumulators.ClientID %>");
                    return false;
                }
                $find("<%= ralpHDHPAccumulators.ClientID %>").hide("<%= tblHDHPAccumulators.ClientID %>");
            }

            function GetHDHPAccumulatorsFailure(result) {
                $find("<%= ralpHDHPAccumulators.ClientID %>").hide("<%= tblHDHPAccumulators.ClientID %>");
                alert(result.get_message());
            }

            function BindEmptyHDHPAccumulators() {
                var rgHDHPAccumulators = $find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView();
                rgHDHPAccumulators.clearSelectedItems();
                rgHDHPAccumulators.set_virtualItemCount(0);
                rgHDHPAccumulators.set_dataSource(new Array());
                rgHDHPAccumulators.dataBind();
                rgHDHPAccumulators_OnGridCreated($find("<%= rgHDHPAccumulators.ClientID %>"), '');
            }

            function ClearFilterHDHPAccumulators() {
                var rgHDHPAccumulators = $find("<%= rgHDHPAccumulators.ClientID %>");
                var filterRow = $telerik.$(rgHDHPAccumulators.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "grp_num").value = "";
                $telerik.findElement(filterRow[0], "plan_num").value = "";
                $telerik.findElement(filterRow[0], "Deductable").value = "";
                $telerik.findControl(filterRow[0], "rcbApplyDedFamFlag").value = "";
                $telerik.findControl(document, "rcbApplyDedFamFlag").set_text("All");
                $telerik.findElement(filterRow[0], "OOP").value = "";
                $telerik.findControl(filterRow[0], "rcbApplyOopFamFlag").value = "";
                $telerik.findControl(document, "rcbApplyOopFamFlag").set_text("All");
                $telerik.findElement(filterRow[0], "psl").value = "";
                $telerik.findControl(filterRow[0], "rcbApplyPslFamFlag").value = "";
                $telerik.findControl(document, "rcbApplyPslFamFlag").set_text("All");
                $telerik.findElement(filterRow[0], "life_max").value = "";
                $telerik.findElement(filterRow[0], "vendor").value = "";
                $telerik.findElement(filterRow[0], "notes").value = "";
                $telerik.findElement(filterRow[0], "grpname").value = "";
                rgHDHPAccumulators.get_masterTableView().get_filterExpressions().clear();
                BindHDHPAccumulators();
            }

            function lnkHDHPAccumulatorsShowFilter_OnClientClick(sender, args) {
                if ($find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if ($find("<%= rgHDHPAccumulators.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes.");
                        return false;
                    }
                }
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgHDHPAccumulators.ClientID %>").get_element(), "lnkHDHPAccumulatorsClearFilter").style.display = "";
                    rgHDHPAccumulators_OnGridCreated($find("<%= rgHDHPAccumulators.ClientID %>"), '');
                }
                else {
                    $find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgHDHPAccumulators.ClientID %>").get_element(), "lnkHDHPAccumulatorsClearFilter").style.display = "none";
                    ClearFilterHDHPAccumulators();
                }
                return false;
            }

            function lnkHDHPAccumulatorsClearFilter_OnClientClick(sender, args) {
                if ($find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if ($find("<%= rgHDHPAccumulators.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView()) == true)
                        alert("Please save or cancel changes.");
                    else
                        ClearFilterHDHPAccumulators();
                }
                else
                    ClearFilterHDHPAccumulators();
                return false;
            }

            function imgRefresh_OnClientClick(sender, args) {
                if ($find("<%= rgHDHPAccumulators.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView()) == true)
                    alert("Please save or cancel changes.");
                else
                    BindHDHPAccumulators();
                return false;
            }

            function ClearBatchEditingChanges(sender) {
                $find("<%= rlHDHPAccumulators.ClientID %>").get_items().clear();
                HDHPAccumulatorsXML = "";
                sender.get_batchEditingManager()._changes = {};
                $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                sender.repaint();
                return false;
            }

            function rcbgroup_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["grpUniversity"] = "N";
                args.get_context()["Corporate"] = "N";
                args.get_context()["additionalWhere"] = "";
            }

            function rcbgroup_OnClientDropDownOpening(sender, args) {
                if (sender.get_text() != "") {
                    sender.get_items().clear();
                    sender.requestItems(sender.get_text());
                }
            }

            function rcbgroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "" || sender.get_text() == "") {
                    sender.set_text("");
                    $find(sender.get_id().replace("grp_num_rcbgroup", "grp_id_rtbgrpid")).set_value("");
                    document.getElementById(sender.get_id().replace("grp_num_rcbgroup", "grpname_lblGroupName")).innerHTML = "";
                    $find(sender.get_id().replace("grp_num_rcbgroup", "acc_id_ded_rtbDeductable")).set_value("");
                    $find(sender.get_id().replace("grp_num_rcbgroup", "Deductable_rcbDeductible")).set_text("");
                    $find(sender.get_id().replace("grp_num_rcbgroup", "Deductable_rcbDeductible")).clearSelection();
                    $find(sender.get_id().replace("grp_num_rcbgroup", "Deductable_rcbDeductible")).get_items().clear();
                    $find(sender.get_id().replace("grp_num_rcbgroup", "acc_id_oop_rtbOOP")).set_value("");
                    $find(sender.get_id().replace("grp_num_rcbgroup", "OOP_rcbOOP")).set_text("");
                    $find(sender.get_id().replace("grp_num_rcbgroup", "OOP_rcbOOP")).clearSelection();
                    $find(sender.get_id().replace("grp_num_rcbgroup", "OOP_rcbOOP")).get_items().clear();
                    $find(sender.get_id().replace("grp_num_rcbgroup", "acc_id_psl_rtbpsl")).set_value("");
                    $find(sender.get_id().replace("grp_num_rcbgroup", "psl_rcbPSL")).set_text("");
                    $find(sender.get_id().replace("grp_num_rcbgroup", "psl_rcbPSL")).clearSelection();
                    $find(sender.get_id().replace("grp_num_rcbgroup", "psl_rcbPSL")).get_items().clear();
                    $find(sender.get_id().replace("grp_num_rcbgroup", "acc_id_lmax_rtblmax")).set_value("");
                    $find(sender.get_id().replace("grp_num_rcbgroup", "life_max_rcbLifeMax")).set_text("");
                    $find(sender.get_id().replace("grp_num_rcbgroup", "life_max_rcbLifeMax")).clearSelection();
                    $find(sender.get_id().replace("grp_num_rcbgroup", "life_max_rcbLifeMax")).get_items().clear();
                }
                else {
                    if (sender.get_value() != null) {
                        if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                            if (sender.get_value() != $find(sender.get_id().replace("grp_num_rcbgroup", "grp_id_rtbgrpid")).get_value()) {
                                $find(sender.get_id().replace("grp_num_rcbgroup", "grp_id_rtbgrpid")).set_value(sender.get_value());
                                document.getElementById(sender.get_id().replace("grp_num_rcbgroup", "grpname_lblGroupName")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("name");
                                $find(sender.get_id().replace("grp_num_rcbgroup", "acc_id_ded_rtbDeductable")).set_value("");
                                $find(sender.get_id().replace("grp_num_rcbgroup", "Deductable_rcbDeductible")).set_text("");
                                $find(sender.get_id().replace("grp_num_rcbgroup", "Deductable_rcbDeductible")).clearSelection();
                                $find(sender.get_id().replace("grp_num_rcbgroup", "Deductable_rcbDeductible")).get_items().clear();
                                $find(sender.get_id().replace("grp_num_rcbgroup", "acc_id_oop_rtbOOP")).set_value("");
                                $find(sender.get_id().replace("grp_num_rcbgroup", "OOP_rcbOOP")).set_text("");
                                $find(sender.get_id().replace("grp_num_rcbgroup", "OOP_rcbOOP")).clearSelection();
                                $find(sender.get_id().replace("grp_num_rcbgroup", "OOP_rcbOOP")).get_items().clear();
                                $find(sender.get_id().replace("grp_num_rcbgroup", "acc_id_psl_rtbpsl")).set_value("");
                                $find(sender.get_id().replace("grp_num_rcbgroup", "psl_rcbPSL")).set_text("");
                                $find(sender.get_id().replace("grp_num_rcbgroup", "psl_rcbPSL")).clearSelection();
                                $find(sender.get_id().replace("grp_num_rcbgroup", "psl_rcbPSL")).get_items().clear();
                                $find(sender.get_id().replace("grp_num_rcbgroup", "acc_id_lmax_rtblmax")).set_value("");
                                $find(sender.get_id().replace("grp_num_rcbgroup", "life_max_rcbLifeMax")).set_text("");
                                $find(sender.get_id().replace("grp_num_rcbgroup", "life_max_rcbLifeMax")).clearSelection();
                                $find(sender.get_id().replace("grp_num_rcbgroup", "life_max_rcbLifeMax")).get_items().clear();
                            }
                        }
                    }
                }
            }

            function rgHDHPAccumulators_OnClientDropDownOpening(sender, args) {
                if ($telerik.findControl(document, "rtbgrpid").get_value() == "") {
                    alert("Please select Group");
                    args.set_cancel(true);
                }
            }

            function rcbDeductible_OnClientItemsRequesting(sender, args) {
                if ($find(sender.get_id().replace("Deductable_rcbDeductible", "grp_id_rtbgrpid")).get_value() != "") {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["GrpID"] = $find(sender.get_id().replace("Deductable_rcbDeductible", "grp_id_rtbgrpid")).get_value();
                    args.get_context()["AccTypCode"] = "'DED'";
                }
                else {
                    alert("Please select Group");
                    args.set_cancel(true);
                }
            }

            function rcbDeductible_OnClientDropDownOpened(sender, args) {
                sender.requestItems(sender.get_text());
            }

            function rcbDeductible_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "" || sender.get_highlightedItem().get_value() == "") {
                    $find(sender.get_id().replace("Deductable_rcbDeductible", "acc_id_ded_rtbDeductable")).set_value("");
                }
                else {
                    if (sender.get_value() != null) {
                        if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                            if (sender.get_value() != $find(sender.get_id().replace("Deductable_rcbDeductible", "acc_id_ded_rtbDeductable")).get_value()) {
                                $find(sender.get_id().replace("Deductable_rcbDeductible", "acc_id_ded_rtbDeductable")).set_value(sender.get_value());
                            }
                        }
                    }
                }
            }

            function rcbOOP_OnClientItemsRequesting(sender, args) {
                if ($find(sender.get_id().replace("OOP_rcbOOP", "grp_id_rtbgrpid")).get_value() != "") {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["GrpID"] = $find(sender.get_id().replace("OOP_rcbOOP", "grp_id_rtbgrpid")).get_value();
                    args.get_context()["AccTypCode"] = "'OOP'";
                }
                else {
                    alert("Please select Group");
                    args.set_cancel(true);
                }
            }

            function rcbOOP_OnClientDropDownOpened(sender, args) {
                sender.requestItems(sender.get_text());
            }

            function rcbOOP_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "" || sender.get_highlightedItem().get_value() == "") {
                    $find(sender.get_id().replace("OOP_rcbOOP", "acc_id_oop_rtbOOP")).set_value("");
                }
                else {
                    if (sender.get_value() != null) {
                        if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                            if (sender.get_value() != $find(sender.get_id().replace("OOP_rcbOOP", "acc_id_oop_rtbOOP")).get_value()) {
                                $find(sender.get_id().replace("OOP_rcbOOP", "acc_id_oop_rtbOOP")).set_value(sender.get_value());
                            }
                        }
                    }
                }
            }

            function rcbPSL_OnClientItemsRequesting(sender, args) {
                if ($find(sender.get_id().replace("psl_rcbPSL", "grp_id_rtbgrpid")).get_value() != "") {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["GrpID"] = $find(sender.get_id().replace("psl_rcbPSL", "grp_id_rtbgrpid")).get_value();
                    args.get_context()["AccTypCode"] = "'MAX'";
                    args.get_context()["AccrTypCode"] = " IN ( 'ANNUAL',  'LIFETIME' ) "
                }
                else {
                    alert("Please select Group");
                    args.set_cancel(true);
                }
            }

            function rgHDHPAccumulators_OnClientDropDownOpened(sender, args) {
                sender.requestItems(sender.get_text());
            }

            function rcbPSL_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "" || sender.get_highlightedItem().get_value() == "") {
                    $find(sender.get_id().replace("psl_rcbPSL", "acc_id_psl_rtbpsl")).set_value("");
                }
                else {
                    if (sender.get_value() != null) {
                        if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                            if (sender.get_value() != $find(sender.get_id().replace("psl_rcbPSL", "acc_id_psl_rtbpsl")).get_value()) {
                                $find(sender.get_id().replace("psl_rcbPSL", "acc_id_psl_rtbpsl")).set_value(sender.get_value());
                            }
                        }
                    }
                }
            }

            function rcbLifeMax_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["GrpID"] = $find(sender.get_id().replace("life_max_rcbLifeMax", "grp_id_rtbgrpid")).get_value();
                args.get_context()["AccTypCode"] = "'MAX'";
                args.get_context()["AccrTypCode"] = " = 'LIFETIME'";
            }

            function rcbLifeMax_OnClientDropDownOpened(sender, args) {
                sender.requestItems(sender.get_text());
            }

            function rcbLifeMax_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "" || sender.get_highlightedItem().get_value() == "") {
                    $find(sender.get_id().replace("life_max_rcbLifeMax", "acc_id_lmax_rtblmax")).set_value("");
                }
                else {
                    if (sender.get_value() != null) {
                        if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                            if (sender.get_value() != $find(sender.get_id().replace("life_max_rcbLifeMax", "acc_id_lmax_rtblmax")).get_value()) {
                                $find(sender.get_id().replace("life_max_rcbLifeMax", "acc_id_lmax_rtblmax")).set_value(sender.get_value());
                            }
                        }
                    }
                }
            }

            function AddNewRecord_OnClientClick(sender) {
                var rgHDHPAccumulators = $find("<%= rgHDHPAccumulators.ClientID %>");
                var lnkHDHPAccumulatorsShowFilter = $telerik.findElement($find("<%= rgHDHPAccumulators.ClientID %>").get_element(), "lnkHDHPAccumulatorsShowFilter");
                if (lnkHDHPAccumulatorsShowFilter.innerHTML == "Hide Filter")
                    alert("Please hide filter");
                else
                    rgHDHPAccumulators.get_batchEditingManager().addNewRecord(rgHDHPAccumulators.get_masterTableView());
                return false;
            }

            function ibSaveChanges_OnClientClick(sender, args) {
                var rgHDHPAccumulators = $find("<%= rgHDHPAccumulators.ClientID %>");
                if (!rgHDHPAccumulators.get_batchEditingManager().hasChanges(rgHDHPAccumulators.get_masterTableView())) {
                    alert("No changes to save");
                    return false;
                }
                if (!Page_ClientValidate("valHDHPAccumulators"))
                    args.set_cancel(true);
                else {
                    var result;
                    if (rgHDHPAccumulators.get_batchEditingManager().hasChanges(rgHDHPAccumulators.get_masterTableView()) == true) {
                        result = FormHDHPAccumulatorsXML();
                        PageMethods.InsUpdHDHPAccumulators("<hdhp_recs>" + HDHPAccumulatorsXML + "</hdhp_recs>", HDHPAccumulatorsSuccess, HDHPAccumulatorsFailure);
                        return false;
                    }
                }
            }

            function HDHPAccumulatorsSuccess(result) {
                if (result == "SUCCESS") {
                    BindHDHPAccumulators();
                }
                else {
                    alert(result);
                }
            }

            function HDHPAccumulatorsFailure(result) {
                alert(result.get_message());
            }

            function ibCanCelChanges_OnClientClick() {
                var rgHDHPAccumulators = $find("<%= rgHDHPAccumulators.ClientID %>");
                if (rgHDHPAccumulators.get_batchEditingManager().hasChanges(rgHDHPAccumulators.get_masterTableView()) == true) {
                    if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                        return false;
                    }
                }
                ClearBatchEditingChanges(rgHDHPAccumulators);
                DeleteNegativeIndexItem(rgHDHPAccumulators);
                BindHDHPAccumulators();
                return false;
            }

            function FormHDHPAccumulatorsXML() {
                HDHPAccumulatorsXML = "";
                var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                //Update Items
                var rlHDHPAccumulators = $find("<%= rlHDHPAccumulators.ClientID %>");
                var listBoxItemCount = rlHDHPAccumulators.get_items().get_count();
                for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                    var item = rlHDHPAccumulators.getItem(listItemIndex);
                    AppendHDHPAccumulatorsXML(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3], item.get_text().split("|")[4], item.get_text().split("|")[5], item.get_text().split("|")[6], item.get_text().split("|")[7], item.get_text().split("|")[8], item.get_text().split("|")[9], item.get_text().split("|")[10].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] }), 'UPDATE');
                }
                //Insert Items
                var masterTableView = $find("<%= rgHDHPAccumulators.ClientID %>").get_masterTableView();
                var rgHDHPAccumulators = $find("<%= rgHDHPAccumulators.ClientID %>");
                var dataItemCount = masterTableView.get_dataItems().length;
                for (var ItemIndex = 0; ItemIndex < dataItemCount; ItemIndex++) {
                    var dataItem = masterTableView.get_dataItems()[ItemIndex];
                    if (dataItem.get_itemIndexHierarchical() < 0) {
                        var grp_id, plan_num, acc_id_ded, Ded_flag, acc_id_oop, OOP_flag, acc_id_psl, psl_flag, acc_id_lmax, vendor, notes;
                        var grp_id_cell, plan_num_cell, acc_id_ded_cell, Ded_flag_cell, acc_id_oop_cell, OOP_flag_cell, acc_id_psl_cell, psl_flag_cell, acc_id_lmax_cell, vendor_cell, notes_cell;
                        grp_id_cell = dataItem.get_cell("grp_id");
                        grp_id = rgHDHPAccumulators.get_batchEditingManager().getCellValue(grp_id_cell);
                        plan_num_cell = dataItem.get_cell("plan_num");
                        plan_num = rgHDHPAccumulators.get_batchEditingManager().getCellValue(plan_num_cell);
                        acc_id_ded_cell = dataItem.get_cell("acc_id_ded");
                        acc_id_ded = rgHDHPAccumulators.get_batchEditingManager().getCellValue(acc_id_ded_cell);
                        Ded_flag_cell = dataItem.get_cell("Ded_flag");
                        Ded_flag = rgHDHPAccumulators.get_batchEditingManager().getCellValue(Ded_flag_cell);
                        if (Ded_flag == false)
                            Ded_flag = "N";
                        else
                            Ded_flag = "Y";
                        acc_id_oop_cell = dataItem.get_cell("acc_id_oop");
                        acc_id_oop = rgHDHPAccumulators.get_batchEditingManager().getCellValue(acc_id_oop_cell);
                        OOP_flag_cell = dataItem.get_cell("OOP_flag");
                        OOP_flag = rgHDHPAccumulators.get_batchEditingManager().getCellValue(OOP_flag_cell);
                        if (OOP_flag == false)
                            OOP_flag = "N";
                        else
                            OOP_flag = "Y";
                        acc_id_psl_cell = dataItem.get_cell("acc_id_psl");
                        acc_id_psl = rgHDHPAccumulators.get_batchEditingManager().getCellValue(acc_id_psl_cell);
                        if (acc_id_psl != null) {
                            acc_id_psl = acc_id_psl;
                        }
                        else
                            acc_id_psl;
                        psl_flag_cell = dataItem.get_cell("psl_flag");
                        psl_flag = rgHDHPAccumulators.get_batchEditingManager().getCellValue(psl_flag_cell);
                        if (psl_flag == false)
                            psl_flag = "N";
                        else
                            psl_flag = "Y";
                        acc_id_lmax_cell = dataItem.get_cell("acc_id_lmax");
                        acc_id_lmax = rgHDHPAccumulators.get_batchEditingManager().getCellValue(acc_id_lmax_cell);
                        vendor_cell = dataItem.get_cell("vendor");
                        vendor = rgHDHPAccumulators.get_batchEditingManager().getCellValue(vendor_cell);
                        notes_cell = dataItem.get_cell("notes");
                        notes = rgHDHPAccumulators.get_batchEditingManager().getCellValue(notes_cell);
                        if (notes != null)
                            notes = notes.replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                        else
                            notes = "";
                        AppendHDHPAccumulatorsXML("", grp_id, plan_num, acc_id_ded, Ded_flag, acc_id_oop, OOP_flag, acc_id_psl, psl_flag, acc_id_lmax, vendor, notes, 'INSERT');
                    }
                    else
                        break;
                }
            }

            function AppendHDHPAccumulatorsXML(hdhp_acc_id, grp_id, plan_num, acc_id_ded, Ded_flag, acc_id_oop, OOP_flag, acc_id_psl, psl_flag, acc_id_lmax, vendor, notes, mode) {
                HDHPAccumulatorsXML = HDHPAccumulatorsXML + "<hdhp_rec><mode>" + mode + "</mode>";
                HDHPAccumulatorsXML = HDHPAccumulatorsXML + "<hdhp_acc_id>" + hdhp_acc_id + "</hdhp_acc_id>";
                HDHPAccumulatorsXML = HDHPAccumulatorsXML + "<grp_id>" + grp_id + "</grp_id>";
                HDHPAccumulatorsXML = HDHPAccumulatorsXML + "<pln_num>" + plan_num + "</pln_num>";
                HDHPAccumulatorsXML = HDHPAccumulatorsXML + "<acc_id_ded>" + acc_id_ded + "</acc_id_ded>";
                HDHPAccumulatorsXML = HDHPAccumulatorsXML + "<apply_ded_fam_flag>" + Ded_flag + "</apply_ded_fam_flag>";
                HDHPAccumulatorsXML = HDHPAccumulatorsXML + "<acc_id_oop>" + acc_id_oop + "</acc_id_oop>";
                HDHPAccumulatorsXML = HDHPAccumulatorsXML + "<apply_oop_fam_flag>" + OOP_flag + "</apply_oop_fam_flag>";
                HDHPAccumulatorsXML = HDHPAccumulatorsXML + "<acc_id_psl>" + acc_id_psl + "</acc_id_psl>";
                HDHPAccumulatorsXML = HDHPAccumulatorsXML + "<apply_psl_fam_flag>" + psl_flag + "</apply_psl_fam_flag>";
                HDHPAccumulatorsXML = HDHPAccumulatorsXML + "<acc_id_lmax>" + acc_id_lmax + "</acc_id_lmax>";
                HDHPAccumulatorsXML = HDHPAccumulatorsXML + "<vendor>" + vendor + "</vendor>";
                HDHPAccumulatorsXML = HDHPAccumulatorsXML + "<notes>" + notes + "</notes></hdhp_rec>";
            }

            function DeleteNegativeIndexItem(sender) {
                var masterTableView = sender.get_masterTableView();
                var itemCount = masterTableView.get_dataItems().length;
                if (itemCount > 0) {
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                        }
                        else
                            break;
                    }
                }
            }

            function DeleteHDHPAccumulators(sender) {
                var hdhp_acc_id = sender.getAttribute("hdhp_acc_id");
                var grp_num = sender.getAttribute("grp_num");
                var rgHDHPAccumulators = $find("<%= rgHDHPAccumulators.ClientID %>");
                if (confirm("Are you sure you want to delete this Group - " + grp_num + "?")) {
                    if (rgHDHPAccumulators.get_batchEditingManager().hasChanges(rgHDHPAccumulators.get_masterTableView()) == false) {
                        HDHPAccumulatorsXML = "";
                        AppendHDHPAccumulatorsXML(hdhp_acc_id, '', '', '', '', '', '', '', '', '', '', '', 'DELETE');
                        PageMethods.InsUpdHDHPAccumulators("<hdhp_recs>" + HDHPAccumulatorsXML + "</hdhp_recs>", HDHPAccumulatorsSuccess, HDHPAccumulatorsFailure);
                    }
                    else
                        alert("Please save or cancel changes");
                }
                return false;
            }

        </script>
    </telerik:RadScriptBlock>
    <table id="tblHDHPAccumulators" runat="server" width="100%" cellpadding="0" cellspacing="0"
        style="table-layout: fixed;">
        <tr>
            <td>
                <table id="tblAccumulators" runat="server" width="100%" cellpadding="0" cellspacing="0"
                    style="table-layout: fixed;">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgHDHPAccumulators" runat="server" TableLayout="Fixed" AllowPaging="true"
                                CellSpacing="-1" PagerStyle-AlwaysVisible="true" AutoGenerateColumns="false"
                                AllowCustomPaging="true" AllowSorting="true" AllowFilteringByColumn="true" PageSize="100"
                                GroupPanelPosition="Top">
                                <ValidationSettings ValidationGroup="valHDHPAccumulators" />
                                <ClientSettings>
                                    <ClientEvents OnCommand="rgHDHPAccumulators_OnCommand" OnGridCreated="rgHDHPAccumulators_OnGridCreated"
                                        OnBatchEditOpening="rgHDHPAccumulators_OnBatchEditOpening" OnRowDataBound="rgHDHPAccumulators_OnRowDataBound"
                                        OnBatchEditOpened="rgHDHPAccumulators_OnBatchEditOpened" OnBatchEditCellValueChanged="rgHDHPAccumulators_OnBatchEditCellValueChanged" />
                                    <Selecting AllowRowSelect="True" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="True" FrozenColumnsCount="2" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" InsertItemPageIndexAction="ShowItemOnCurrentPage"
                                    ClientDataKeyNames="hdhp_acc_id,grp_id,grp_num,plan_num,acc_id_ded,Deductable,Ded_flag,acc_id_oop,OOP,OOP_flag,acc_id_psl,psl,psl_flag,acc_id_lmax,life_max,vendor,notes,grpname"
                                    EditMode="Batch" CommandItemDisplay="Top" AllowMultiColumnSorting="True">
                                    <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                    <CommandItemSettings AddNewRecordText="Add HDHP Accumulator" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="white-space: nowrap; width: 20px">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Add HDHP Accumulator" CommandName="InitInsert" OnClientClick="return AddNewRecord_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add HDHP Accumulator"
                                                        OnClientClick="return AddNewRecord_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                                <td style="white-space: nowrap; width: 100px;" align="left">
                                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                        ToolTip="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap; width: 120px" align="left">
                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                                <td style="white-space: nowrap; width: 150px;" align="left">
                                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                        ToolTip="Cancel changes" OnClientClick="return ibCanCelChanges_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap; width: 150000px;" align="left">
                                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCanCelChanges_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 60px">
                                                    <asp:LinkButton ID="lnkHDHPAccumulatorsClearFilter" runat="server" Text="Clear Filter"
                                                        CommandName="ClearFilter" OnClientClick="return lnkHDHPAccumulatorsClearFilter_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px">
                                                    <asp:LinkButton ID="lnkHDHPAccumulatorsShowFilter" runat="server" Text="Hide Filter"
                                                        CommandName="ShowFilter" OnClientClick="return lnkHDHPAccumulatorsShowFilter_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridTemplateColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                            FilterControlWidth="75%" AutoPostBackOnFilter="true" DataType="System.String"
                                            HeaderText="Group" SortExpression="grp_num" UniqueName="grp_num" CurrentFilterFunction="StartsWith">
                                            <%--<EditItemTemplate>
                                                <asp:Label SkinID="NoBold" ID="lblgrpid" runat="server">
                                                </asp:Label>
                                            </EditItemTemplate>--%>
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbgroup" runat="server" AppendDataBoundItems="true" TabIndex="1"
                                                    Width="95px" DropDownWidth="400px" HighlightTemplatedItems="true" DataTextField="grp_num"
                                                    DataValueField="grp_id" AutoPostBack="false" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                    OnClientItemsRequesting="rcbgroup_OnClientItemsRequesting" OnClientItemsRequested="rcbgroup_OnClientItemsRequested"
                                                    OnClientKeyPressing="rgHDHPAccumulators_OnClientKeyPressing" OnClientDropDownOpening="rcbgroup_OnClientDropDownOpening"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbgroup_OnClientDropDownClosed">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 110px; vertical-align: top">
                                                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                                                </td>
                                                                <td align="left" valign="top">
                                                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate> 
                                                       <table>
                                                          <tr>
                                                            <td align="left" style="width: 110px; vertical-align: top">
                                                                #= Text #  
                                                            </td>
                                                            <td align="left" valign="top">
                                                            #= Attributes.name #   
                                                            </td>
                                                          </tr>
                                                    </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblrfvGrpNum" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvgroup" runat="server" ControlToValidate="rcbGroup"
                                                    Display="Dynamic" ValidateEmptyText="true" ErrorMessage="<br/>Please select<br/>a Group"
                                                    ValidationGroup="valHDHPAccumulators" ForeColor="Red"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= grp_num #
                                            </ClientItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="125px"
                                                Wrap="False" />
                                            <ItemStyle Wrap="False" Width="125px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="plan_num" FilterControlAltText="Filter plan_num column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Plan Num"
                                            DataType="System.String" FilterControlWidth="70%" SortExpression="plan_num" UniqueName="plan_num">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbPlnNum" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MaxLength="10" TabIndex="2" Width="85px" onkeydown="PreventBackSpaceTemp(this,event);">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvPlnNum" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvPlnNum" runat="server" ControlToValidate="rtbPlnNum"
                                                    ErrorMessage="Please enter<br/>Plan Num" ForeColor="Red" ValidationGroup="valHDHPAccumulators"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                             #= plan_num #
                                            </ClientItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                Wrap="False" />
                                            <ItemStyle Wrap="False" Width="120px" VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Deductable" FilterControlAltText="Filter Deductable column"
                                            FilterControlWidth="80%" AutoPostBackOnFilter="true" DataType="System.String"
                                            CurrentFilterFunction="StartsWith" HeaderText="Deductible" SortExpression="Deductable"
                                            UniqueName="Deductable">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbDeductible" Filter="StartsWith" runat="server" AppendDataBoundItems="true"
                                                    DataTextField="acc_code" TabIndex="3" Width="95px" DropDownWidth="400px" HighlightTemplatedItems="true"
                                                    AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbDeductible_OnClientItemsRequesting"
                                                    OnClientItemsRequested="rgHDHPAccumulators_OnClientItemsRequested" OnClientDropDownOpening="rgHDHPAccumulators_OnClientDropDownOpening"
                                                    OnClientDropDownOpenend="rcbDeductible_OnClientDropDownOpened" OnClientDropDownClosed="rcbDeductible_OnClientDropDownClosed"
                                                    MarkFirstMatch="true" OnClientKeyPressing="rgHDHPAccumulators_OnClientKeyPressing"
                                                    ChangeTextOnKeyBoardNavigation="true">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 110px; vertical-align: top">
                                                                    <asp:Label ID="lblAccum" runat="server" Text="Accumulator">
                                                                    </asp:Label>
                                                                </td>
                                                                <td align="left" valign="top">
                                                                    <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                                    </asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                           <td align="left" style="width: 110px; vertical-align: top">
                                                              #= Text #
                                                            </td>
                                                            <td align="left" valign="top">
                                                             #= Attributes.description #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbDedAndOoP">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblrfvDeductible" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvDeductible" runat="server" ControlToValidate="rcbDeductible"
                                                    ErrorMessage="Please select<br/>Deductible" ForeColor="Red" ValidationGroup="valHDHPAccumulators"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= Deductable #
                                            </ClientItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="125px"
                                                Wrap="False" />
                                            <ItemStyle Wrap="False" Width="125px" VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Ded_flag" FilterControlAltText="Filter Ded_flag column"
                                            HeaderText="Apply DED to Family?" SortExpression="Ded_flag" UniqueName="Ded_flag"
                                            FilterControlWidth="60%" DataType="System.String" CurrentFilterFunction="StartsWith"
                                            AutoPostBackOnFilter="true">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbApplyDedFamFlag" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rgHDHPAccumulators_OnClientKeyPressing"
                                                    Width="50px" OnClientSelectedIndexChanged="rcbApplyDedFamFlag_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbApplyDedFamFlag" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbApplyDedFamFlag_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("Ded_flag", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("Ded_flag", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbApplyDedFamFlag" runat="server" TabIndex="4" CssClass="SmallCheckbox" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbApplyDedFamFlag" runat="server" Enabled="False" CssClass="SmallCheckbox" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                            <ItemStyle Wrap="False" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="OOP" FilterControlAltText="Filter OOP column"
                                            FilterControlWidth="80%" AutoPostBackOnFilter="true" DataType="System.String"
                                            CurrentFilterFunction="StartsWith" HeaderText="OOP" SortExpression="OOP" UniqueName="OOP">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbOOP" Filter="StartsWith" runat="server" AppendDataBoundItems="true"
                                                    DataTextField="acc_code" TabIndex="5" Width="95px" DropDownWidth="400px" HighlightTemplatedItems="true"
                                                    EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientItemsRequesting="rcbOOP_OnClientItemsRequesting"
                                                    OnClientItemsRequested="rgHDHPAccumulators_OnClientItemsRequested" OnClientDropDownOpening="rgHDHPAccumulators_OnClientDropDownOpening"
                                                    OnClientDropDownOpenend="rcbOOP_OnClientDropDownOpened" OnClientDropDownClosed="rcbOOP_OnClientDropDownClosed"
                                                    OnClientKeyPressing="rgHDHPAccumulators_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 110px; vertical-align: top">
                                                                    <asp:Label ID="lblAccum" runat="server" Text="Accumulator">
                                                                    </asp:Label>
                                                                </td>
                                                                <td align="left" valign="top">
                                                                    <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                                    </asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                      <table>
                                                        <tr>
                                                           <td align="left" style="width: 110px;" valign="top">
                                                              #= Text #
                                                            </td>
                                                            <td align="left" valign="top">
                                                             #= Attributes.description #     
                                                            </td>
                                                        </tr>
                                                      </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbDedAndOoP">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblrfvOOP" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvOOP" runat="server" ControlToValidate="rcbOOP"
                                                    ErrorMessage="Please select OOP" ForeColor="Red" ValidationGroup="valHDHPAccumulators"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                             #= OOP #
                                            </ClientItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="125px"
                                                Wrap="False" />
                                            <ItemStyle Wrap="False" Width="125px" VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="OOP_flag" FilterControlAltText="Filter OOP_flag column"
                                            HeaderText="Apply OOP to Family?" SortExpression="OOP_flag" UniqueName="OOP_flag"
                                            FilterControlWidth="60%" DataType="System.String" CurrentFilterFunction="StartsWith"
                                            AutoPostBackOnFilter="true">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbApplyOopFamFlag" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rgHDHPAccumulators_OnClientKeyPressing"
                                                    Width="50px" OnClientSelectedIndexChanged="rcbApplyOopFamFlag_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbApplyOopFamFlag" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbApplyOopFamFlag_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("OOP_flag", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("OOP_flag", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbApplyOopFamFlag" runat="server" TabIndex="6" CssClass="SmallCheckbox" />
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbApplyOopFamFlag" runat="server" Enabled="False" CssClass="SmallCheckbox" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                            <ItemStyle Wrap="False" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="psl" FilterControlAltText="Filter psl column"
                                            FilterControlWidth="80%" AutoPostBackOnFilter="true" DataType="System.String"
                                            CurrentFilterFunction="StartsWith" HeaderText="PSL" SortExpression="psl" UniqueName="psl">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbPSL" Filter="StartsWith" runat="server" AppendDataBoundItems="true"
                                                    Width="95px" DataTextField="acc_code" TabIndex="7" DropDownWidth="400px" HighlightTemplatedItems="true"
                                                    AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPSL_OnClientItemsRequesting"
                                                    OnClientItemsRequested="rgHDHPAccumulators_OnClientItemsRequested" OnClientDropDownOpening="rgHDHPAccumulators_OnClientDropDownOpening"
                                                    OnClientDropDownOpened="rgHDHPAccumulators_OnClientDropDownOpened" OnClientDropDownClosed="rcbPSL_OnClientDropDownClosed"
                                                    MarkFirstMatch="true" OnClientKeyPressing="rgHDHPAccumulators_OnClientKeyPressing"
                                                    ChangeTextOnKeyBoardNavigation="true">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 110px; vertical-align: top">
                                                                    <asp:Label ID="lblAccum" runat="server" Text="Accumulator">
                                                                    </asp:Label>
                                                                </td>
                                                                <td align="left" valign="top">
                                                                    <asp:Label ID="lblDescription" runat="server" Text="Description">
                                                                    </asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 110px;" valign="top">
                                                              #= Text #
                                                            </td>
                                                            <td align="left" valign="top">
                                                             #= Attributes.description #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbPSLAndLifeMax">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                             #= psl #
                                            </ClientItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="125px"
                                                Wrap="False" />
                                            <ItemStyle Wrap="False" Width="125px" VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="psl_flag" FilterControlAltText="Filter psl_flag column"
                                            HeaderText="Apply PSL to Family?" SortExpression="psl_flag" UniqueName="psl_flag"
                                            AutoPostBackOnFilter="true" FilterControlWidth="60%" DataType="System.String"
                                            CurrentFilterFunction="StartsWith">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbApplyPslFamFlag" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rgHDHPAccumulators_OnClientKeyPressing"
                                                    Width="50px" OnClientSelectedIndexChanged="rcbApplyPslFamFlag_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbApplyPslFamFlag" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbApplyPslFamFlag_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("psl_flag", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("psl_flag", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbApplyPslFamFlag" runat="server" TabIndex="8" CssClass="SmallCheckbox" />
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbApplyPslFamFlag" runat="server" Enabled="False" CssClass="SmallCheckbox" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                            <ItemStyle Wrap="False" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="life_max" FilterControlAltText="Filter life_max column"
                                            FilterControlWidth="80%" AutoPostBackOnFilter="true" DataType="System.String"
                                            CurrentFilterFunction="StartsWith" HeaderText="Life Max" SortExpression="life_max"
                                            UniqueName="life_max">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbLifeMax" Filter="StartsWith" runat="server" AppendDataBoundItems="true"
                                                    Width="95px" DataTextField="acc_code" TabIndex="9" EmptyMessage="" DropDownWidth="400px"
                                                    HighlightTemplatedItems="true" AutoPostBack="false" EnableLoadOnDemand="true"
                                                    OnClientItemsRequesting="rcbLifeMax_OnClientItemsRequesting" OnClientItemsRequested="rgHDHPAccumulators_OnClientItemsRequested"
                                                    MarkFirstMatch="true" OnClientDropDownOpening="rgHDHPAccumulators_OnClientDropDownOpening"
                                                    OnClientDropDownOpened="rcbLifeMax_OnClientDropDownOpened" OnClientDropDownClosed="rcbLifeMax_OnClientDropDownClosed"
                                                    OnClientKeyPressing="rgHDHPAccumulators_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true">
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 110px; vertical-align: top">
                                                                    <asp:Label ID="lblAccum" runat="server" Text="Accumulator">
                                                                    </asp:Label>
                                                                </td>
                                                                <td align="left" valign="top">
                                                                    <asp:Label ID="lblDescription" runat="server" Text="Description">
                                                                    </asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                          <td align="left" style="width: 110px;" valign="top">
                                                            #= Text #
                                                         </td>
                                                         <td align="left" valign="top">
                                                            #= Attributes.description #     
                                                         </td>
                                                     </tr>
                                                    </table>
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbPSLAndLifeMax">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblrfvLifeMax" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvLifeMax" runat="server" ControlToValidate="rcbLifeMax"
                                                    ErrorMessage="Please select<br/>Life Max" ForeColor="Red" ValidationGroup="valHDHPAccumulators"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= life_max #
                                            </ClientItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="125px"
                                                Wrap="False" />
                                            <ItemStyle Wrap="False" Width="125px" VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="vendor" FilterControlAltText="Filter vendor column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Vendor"
                                            DataType="System.String" FilterControlWidth="60%" SortExpression="vendor" UniqueName="vendor">
                                            <EditItemTemplate>
                                                <telerik:RadComboBox ID="rcbVendor" runat="server" Filter="StartsWith" 
                                                 Width="73px" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rgHDHPAccumulators_OnClientKeyPressing">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="CERPASS" Value="cerpass"/>
                                                        <telerik:RadComboBoxItem Text="CIGNA" Value="cigna"/>
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                             #= vendor #
                                            </ClientItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px"
                                                Wrap="False" />
                                            <ItemStyle Wrap="False" Width="80px" VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="notes" FilterControlAltText="Filter notes column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Notes"
                                            DataType="System.String" FilterControlWidth="80%" SortExpression="notes" UniqueName="notes">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbNotes" Style="text-transform: uppercase" runat="server" 
                                                    TextMode="MultiLine" MaxLength="255" TabIndex="10" Width="280px" onkeydown="PreventBackSpaceTemp(this,event);">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #= notes #
                                            </ClientItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"
                                                Wrap="true" />
                                            <ItemStyle Wrap="true" Width="300px" VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="grpname" FilterControlAltText="Filter grpname column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Name"
                                            FilterControlWidth="90%" SortExpression="grpname" UniqueName="grpname" DataType="System.String">
                                            <InsertItemTemplate>
                                                <asp:Label ID="lblGroupName" SkinID="NoBold" runat="server"></asp:Label>
                                            </InsertItemTemplate>
                                            <ClientItemTemplate>
                                            #= grpname #
                                            </ClientItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="300px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="300px" VerticalAlign="Top" HorizontalAlign="Left" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="grp_id" HeaderText="" SortExpression="grp_id"
                                            UniqueName="grp_id">
                                            <InsertItemTemplate>
                                                <telerik:RadTextBox ID="rtbgrpid" runat="server" Width="50px">
                                                </telerik:RadTextBox>
                                            </InsertItemTemplate>
                                            <ClientItemTemplate>
                                             #= grp_id #
                                            </ClientItemTemplate>
                                            <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="acc_id_ded" HeaderText="" SortExpression="acc_id_ded"
                                            UniqueName="acc_id_ded">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbDeductable" runat="server" Width="50px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                             #= acc_id_ded #
                                            </ClientItemTemplate>
                                            <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="acc_id_oop" HeaderText="" SortExpression="acc_id_oop"
                                            UniqueName="acc_id_oop">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbOOP" runat="server" Width="50px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                             #= acc_id_oop #
                                            </ClientItemTemplate>
                                            <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="acc_id_psl" HeaderText="" SortExpression="acc_id_psl"
                                            UniqueName="acc_id_psl">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbpsl" runat="server" Width="50px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                             #= acc_id_psl #
                                            </ClientItemTemplate>
                                            <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="acc_id_lmax" HeaderText="" SortExpression="acc_id_lmax"
                                            UniqueName="acc_id_lmax">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtblmax" runat="server" Width="50px">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                             #= acc_id_lmax #
                                            </ClientItemTemplate>
                                            <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommand">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False"
                                                Font-Bold="false" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False"
                                                Font-Bold="true" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <telerik:RadListBox ID="rlHDHPAccumulators" runat="server" Style="display: none">
                            </telerik:RadListBox>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
