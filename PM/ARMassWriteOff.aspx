<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ARMassWriteOff.aspx.vb"
    Inherits="PM_ARMassWriteOff" EnableEventValidation="false" %>

<%@ Register Src="~/Tools/ucInsuranceInfo.ascx" TagName="ucInsuranceInfo" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucARQueue.ascx" TagName="ucARQueue" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .rlbText
        {
            padding-left: 3px !important;
            color: Black !important;
            white-space: nowrap !important;
        }
        
        .rlbGroup
        {
            border: none !important;
        }
        .rlbItem, .rlbActive, .rlbSelected, .rlbHovered
        {
            background-color: transparent !important;
            border: none !important;
            padding-left: 0px !important;
            float: left !important;
        }
        .horizontalListbox .rlbGroup, .RadListBox
        {
            width: auto !important;
        }
        .horizontalListbox span.rlbText
        {
            font-family: segoe ui;
            font-size: 8pt;
            font-weight: bold;
            vertical-align: middle;
        }
        
        .clsBorderTd
        {
            border-right: #cbdff2 1px solid;
            border-top: #cbdff2 1px solid;
            border-left: #cbdff2 1px solid;
            border-bottom: #cbdff2 1px solid;
        }
        
        .radHeadTxt
        {
            font-weight: bold;
            font-size: 8pt;
            color: White;
            font-family: "segoe ui" , Verdana, Arial, Helvetica, sans-serif;
            background-color: #17375D;
        }
        div.RadGrid .rgBatchChanged
        {
            background-color: Yellow;
            background-image: none;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmARQueue" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpARQueue" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramARQueue" runat="server">
        <ClientEvents OnRequestStart="onRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divARQueue">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divARQueue" LoadingPanelID="ralpARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="hfRefreshClose" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rbSave">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblARQueue" LoadingPanelID="ralpARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="divARQueue" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rbPreviewMR">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblARQueue" LoadingPanelID="ralpARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="rwPreviewDoc" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="btnCloseRefresh">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblARQueue" LoadingPanelID="ralpARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="divARQueue" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rbSepClaims">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblARQueue" LoadingPanelID="ralpARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="rwSepClaims" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rbCreatAR">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblSepClaims" LoadingPanelID="ralpARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="rwSepClaims" />
                    <telerik:AjaxUpdatedControl ControlID="tblARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="divARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="hfTxnID" />
                    <telerik:AjaxUpdatedControl ControlID="hfRefreshClose" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="btnCloseExist">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblARQueue" LoadingPanelID="ralpARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="divARQueue" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblARQueue">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblARQueue" LoadingPanelID="ralpARQueue" />                    
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="BtnRefresh">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblARQueue" LoadingPanelID="ralpARQueue" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="btnAttClose">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblARQueue" LoadingPanelID="ralpARQueue" />                    
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>      
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divInsurance">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divInsurance" LoadingPanelID="ralpARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="divARQueue" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divAttach">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divAttach" LoadingPanelID="ralpARQueue" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="btnBilCode">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblARQueue" LoadingPanelID="ralpARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="dvBillCode" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divARQueueAttach">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divARQueueAttach" LoadingPanelID="ralpARQueue" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblBillingCodes">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblBillingCodes" LoadingPanelID="ralpARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="tblARQueue" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgStuOpenARTxns">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgStuOpenARTxns" LoadingPanelID="ralpARQueue" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
         <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbARQueue" runat="server">
        <script type="text/javascript">

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                GridCreated();

                ClearAttOutBound();
            }

            window.onresize = function () {
                GridCreated();

                rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance"), '');
            }

            function GridCreated() {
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

                if ($find("<%=rgARQueue.ClientID %>") != null) {
                    var GridControlHt = (browserWinHeight - 240);
                    var GridScrollArea = $find("<%=rgARQueue.ClientID %>").GridDataDiv;
                    var GriddataHeight = $find("<%=rgARQueue.ClientID %>").get_masterTableView().get_element().clientHeight;

                    if (GridControlHt > GriddataHeight) {
                        GridScrollArea.style.height = GriddataHeight + 17 + "px";
                    }
                    else {
                        GridScrollArea.style.height = GridControlHt + "px";
                    }
                }

                if ($find("<%= rwInsurance.ClientID%>") != null) {
                    $find("<%= rwInsurance.ClientID%>").set_width(browserWinWidth - 75);
                    $find("<%= rwInsurance.ClientID%>").set_height(browserWinHeight - 50);
                }
                if ($find("<%= ucARQueue.ClientID %>" + "_rwARQueueTxns") != null) {
                    $find("<%= ucARQueue.ClientID %>" + "_rwARQueueTxns").set_width(browserWinWidth - 5);
                    $find("<%= ucARQueue.ClientID %>" + "_rwARQueueTxns").set_height(browserWinHeight - 5);
                }
            }

            // Resize the grid while resizing the window.

            function rwInsurance_OnClientShow(sender, args) {
                rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance"), '');
            }

            function rwInsurance_OnClientClose(sender, args) {
                document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfStudentid").value = "";
            }

            function lnkCategory_OnClientClick(item_index) {
                var rgARQueue = $find("<%= rgARQueue.ClientID %>").get_masterTableView();
                rgARQueue.clearSelectedItems();
                rgARQueue.get_dataItems()[item_index].set_selected(true);
                document.getElementById("<%=hfSelARTxnID.ClientID %>").value = item_index;
                if (rgARQueue.get_selectedItems().length > 0) {
                    var pm_ar_queue_txn_id = rgARQueue.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
                    var stu_ins_info_id = rgARQueue.get_selectedItems()[0].getDataKeyValue("stu_ins_info_id");
                    var stu_id = rgARQueue.get_selectedItems()[0].getDataKeyValue("stu_id");
                    var Owner = rgARQueue.get_selectedItems()[0].getDataKeyValue("Owner");
                    var application = rgARQueue.get_selectedItems()[0].getDataKeyValue("application_name");
                    var Category = rgARQueue.get_selectedItems()[0].getDataKeyValue("Category");
                    var ar_age = rgARQueue.get_selectedItems()[0].getDataKeyValue("AR_Age");
                    var Followup_date = rgARQueue.get_selectedItems()[0].getDataKeyValue("Followup_date");
                    var ClaimSource = rgARQueue.get_selectedItems()[0].getDataKeyValue("claimsource");
                    var grp_id = rgARQueue.get_selectedItems()[0].getDataKeyValue("grp_id");
                    var att_count = rgARQueue.get_selectedItems()[0].getDataKeyValue("att_count");
                    var Category_code = rgARQueue.get_selectedItems()[0].getDataKeyValue("Category_code");
                }

                ucARQueue(pm_ar_queue_txn_id, stu_ins_info_id, stu_id, Owner, application, Category, ar_age, Followup_date, ClaimSource, grp_id, att_count, rgARQueue.get_selectedItems()[0].getDataKeyValue("studentname"), rgARQueue.get_selectedItems()[0].getDataKeyValue("schoolname"), rgARQueue.get_selectedItems()[0].getDataKeyValue("pricarriername"), Category_code);

                $find("<%= ucARQueue.ClientID %>" + "_rwARQueueTxns").set_width(browserWinWidth - 5);
                $find("<%= ucARQueue.ClientID %>" + "_rwARQueueTxns").set_height(browserWinHeight - 5);
                return false;
            }

            var mailAddres;


            function imgAttment_OnClientClick(item_index) {
                var rgARQueue = $find("<%= rgARQueue.ClientID %>").get_masterTableView();
                rgARQueue.clearSelectedItems();
                rgARQueue.get_dataItems()[item_index].set_selected(true);
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_AR_QUEUE_TXN_ID";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = rgARQueue.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
                document.getElementById("<%= ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for Application: " + rgARQueue.get_selectedItems()[0].getDataKeyValue("claimsource") + " / Student: " + rgARQueue.get_selectedItems()[0].getDataKeyValue("studentname") + " / School: " + rgARQueue.get_selectedItems()[0].getDataKeyValue("schoolname") + " / Category: " + rgARQueue.get_selectedItems()[0].getDataKeyValue("Category") + " / AR Ref# " + rgARQueue.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id")
                $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                GetBindAttachments();
                return false;
            }

            function imgAttachment(ARTxnID, title, SesUsrname, Owner) {
                var grid_window = $find("<%= ucClientAttachments.ClientID %>_rwAttachment_C_rgAttachment");
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_AR_QUEUE_TXN_ID";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = ARTxnID;
                document.getElementById("<%= ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for " + title;
                if (SesUsrname == Owner) {
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfShowAccumulator").value = "";
                    $telerik.findElement(grid_window.get_element(), "AddNewRecordButton").style.display = "";
                    $telerik.findElement(grid_window.get_element(), "InitInsertButton").style.display = "";
                    grid_window.get_masterTableView().getColumnByUniqueName("EditAttachCommandColumn").Display = true;
                    grid_window.get_masterTableView().getColumnByUniqueName("AttachmtDeleteColumn").Display = true;
                }
                else {
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfShowAccumulator").value = "SHOW_ACCUM";
                    $telerik.findElement(grid_window.get_element(), "AddNewRecordButton").style.display = "none";
                    $telerik.findElement(grid_window.get_element(), "InitInsertButton").style.display = "none";
                    grid_window.get_masterTableView().getColumnByUniqueName("EditAttachCommandColumn").Display = false;
                    grid_window.get_masterTableView().getColumnByUniqueName("AttachmtDeleteColumn").Display = false;
                }
                $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                GetBindAttachments();
                return false;
            }

            function onRequestStart(sender, args) {
                if (args.get_eventTarget().indexOf("btnHCFA") >= 0) {
                    args.set_enableAjax(false);
                }

                if (args.get_eventTarget().indexOf("btnViewAtt") >= 0) {
                    args.set_enableAjax(false);
                }

                if ((args.get_eventTarget().indexOf("lnkFrontImg") >= 0)
                        || (args.get_eventTarget().indexOf("lnkBackImg") >= 0)
                        || (args.get_eventTarget().indexOf("lnkViewImage") >= 0)) {
                    args.set_enableAjax(false);
                }

                if ((args.get_eventTarget().indexOf("lnkAttachDoc") >= 0)
                        || (args.get_eventTarget().indexOf("lnkAttachDoc_2") >= 0)) {
                    args.set_enableAjax(false);
                }

                if ((args.get_eventTarget().indexOf("btnViewDoc") >= 0)) {
                    args.set_enableAjax(false);
                }

                if ((args.get_eventTarget().indexOf("lnkPreviewDoc") >= 0)) {
                    args.set_enableAjax(false);
                }

                if ((args.get_eventTarget().indexOf("lnkPosted") >= 0)) {
                    args.set_enableAjax(false);
                }
                if ((args.get_eventTarget().indexOf("btnVwAttach") >= 0)) {
                    args.set_enableAjax(false);
                }
            }

            function imgbtnInsurance_OnClientClick(item_index) {
                var rgARQueue = $find("<%= rgARQueue.ClientID %>").get_masterTableView();
                rgARQueue.clearSelectedItems();
                rgARQueue.get_dataItems()[item_index].set_selected(true);
                document.getElementById("<%=hfSelARTxnID.ClientID %>").value = item_index;
            }

            function ucShowInsuranceInfo() {
                $telerik.findElement($find("<%= rgARQueue.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element(), "imgbtnInsurance").click();
            }

            function RefreshRgQueue() {
                $find("<%= rgARQueue.ClientID %>").get_masterTableView().rebind();
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }


            function rbMassWriftOFf_OnClientClicking(sender, args) {
                var selectcount = $find("<%= rgARQueue.ClientID %>").get_masterTableView().get_selectedItems().length;


                if (!Page_ClientValidate("valARMW")) {
                    return false;
                }

                else if (selectcount == 0) {
                    alert('Please select atleast one record');
                    args.set_cancel(true);
                }
            }
                     
        </script>
    </telerik:RadScriptBlock>
    <div id="divARQueue" runat="server">
        <table id="tbARQueue" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblWriteOffReason" runat="server" Text="WriteOff Reason:"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbReason" runat="server" Width="335px" DropDownWidth="500px"
                                    EmptyMessage="Select" TabIndex="11" Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="29 - TIME LIMIT" Value="29 - TIME LIMIT" />
                                        <telerik:RadComboBoxItem Text="27 - EXP INCURRED AFT COV TERM" Value="27 - EXP INCURRED AFT COV TERM" />
                                        <telerik:RadComboBoxItem Text="96 - NON-COVERED CHARGE(S)" Value="96 - NON-COVERED CHARGE(S)" />
                                        <telerik:RadComboBoxItem Text="97 - ALREADY ADJUDICATED" Value="97 - ALREADY ADJUDICATED" />
                                        <telerik:RadComboBoxItem Text="119 - REACHED MAXIMUM TIME PERIOD" Value="119 - REACHED MAXIMUM TIME PERIOD" />
                                        <telerik:RadComboBoxItem Text="138 - APPEAL PROC/TIME LIMIT NOT MET" Value="138 - APPEAL PROC/TIME LIMIT NOT MET" />
                                        <telerik:RadComboBoxItem Text="164 - ATTACHMENT NOT RECEIVED IN TIME" Value="164 - ATTACHMENT NOT RECEIVED IN TIME" />
                                        <telerik:RadComboBoxItem Text="226 - BILL/RENDER PROVIDER NOT PROVIDED" Value="226 - BILL/RENDER PROVIDER NOT PROVIDED" />
                                        <telerik:RadComboBoxItem Text="UNCOL - UNCOLLECTABLE" Value="UNCOL - UNCOLLECTABLE" />
                                        <telerik:RadComboBoxItem Text="38 - SERVICES NOT PROVIDED OR AUTHORIZED BY DESIGNATED (NETWORK/PRIMARY CARE) PROVIDERS"
                                            Value="38 - SERVICES NOT PROVIDED OR AUTHORIZED" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblManReason" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvReason" runat="server" ControlToValidate="rcbReason"
                                    Display="Dynamic" ErrorMessage="Please select WriteOff Reason" ForeColor="Red"
                                    ValidationGroup="valARMW">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblNotes" runat="server" Text="Notes:"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbNotes" runat="server" MaxLength="4000" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    TextMode="MultiLine" onkeydown="PreventBackSpaceTemp(this, event);" Width="400px"
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblMandNotes" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvNotes" runat="server" ControlToValidate="rtbNotes"
                                    Display="Dynamic" ErrorMessage="Please enter Notes" ForeColor="Red" ValidationGroup="valARMW">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbMassWriftOFf" runat="server" Text="Mass Write Off" OnClientClicking="rbMassWriftOFf_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr id="trShowItem" runat="server">
                <td align="left">
                    <table>
                        <tr>
                            <td align="left" style="width: 200px; white-space: nowrap;">
                                <asp:CheckBox ID="cbShowFollowUp" runat="server" Text="Show Future Follow Up" AutoPostBack="true" />
                            </td>
                            <td style="width: 50px; display: none;">
                                <asp:ImageButton ID="imgExpWReminderIcon" runat="server" ImageUrl="~/Picture/ExpExcelrem.png"
                                    ToolTip="Export to Excel with Reminder" Width="42px" Height="25px" />
                            </td>
                            <td style="display: none;">
                                <asp:ImageButton ID="imgExpExcel" runat="server" ImageUrl="~/Picture/ExpExcel.png"
                                    ToolTip="Export to Excel" Width="32px" Height="25px" />
                            </td>
                            <td>
                                <asp:Label ID="lblSchool" runat="server" Text="School:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbGroup" runat="server" DataSourceID="sdsGroups" DataValueField="grp_id"
                                    MarkFirstMatch="true" Filter="StartsWith" DataTextField="grp_name" AppendDataBoundItems="true"
                                    OnClientKeyPressing="OnClientKeyPressing" Width="300px" AutoPostBack="true">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="All Schools" runat="server" Value="0" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <asp:Label ID="lblUser" runat="server" Text="User:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbUsers" runat="server" DataSourceID="sdsUserFilter" DataValueField="org_usr_id"
                                    DataTextField="User_Name" Width="300px" AutoPostBack="true" AppendDataBoundItems="true"
                                    OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" Filter="StartsWith">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="ALL USERS" Value="0" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <%--   <td style="white-space: nowrap;">
                                <asp:Label ID="lblClaimCount" runat="server" Text="Total Claim Count : "></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblClaimCountDisp" runat="server"></asp:Label>
                            </td>--%>
                            <td style="padding-left: 15px">
                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                    ToolTip="Refresh" Width="20px" Height="22px" />
                            </td>
                            <td style="padding-right: 15px" align="right">
                                <telerik:RadButton ID="rbClearFilter" runat="server" Text="Clear Filter">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgARQueue" runat="server" GridLines="None" AllowFilteringByColumn="true"
                                    ShowFooter="true" AllowSorting="true" DataSourceID="sdsARQueue" AllowPaging="true"
                                    AllowMultiRowSelection="true" PagerStyle-AlwaysVisible="true" PagerStyle-PageButtonCount="10">
                                    <ClientSettings Selecting-AllowRowSelect="true">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="none" CommandItemSettings-AddNewRecordText=""
                                        AllowMultiColumnSorting="true" EditMode="InPlace" DataKeyNames="stu_id, pm_ar_queue_txn_id, stu_ins_info_id, schoolname, studentname, Owner, claimsource, grp_id, application_name, Followup_date, att_count,DOS,ClaimNo,pm_ar_queue_clm_id"
                                        AllowFilteringByColumn="true" ClientDataKeyNames="stu_id,pricarriername, att_count, application_name, Followup_date, schoolname, studentname, Owner, AR_Age, claimsource, Category, pm_ar_queue_txn_id, stu_ins_info_id,Category_code,DOS,ClaimNo">
                                        <Columns>
                                            <telerik:GridClientSelectColumn UniqueName="Sel?" HeaderText="Sel?">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" UniqueName="imgAttmentColumn">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgAttment" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                        ToolTip="Correspondence" Width="18px" Height="18px" />
                                                </ItemTemplate>
                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="30px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                AllowFiltering="false" AllowSorting="false">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgbtnInsurance" runat="server" ToolTip="Insurance" ImageUrl="~/Picture/InsuranceIcon.png"
                                                        Width="20px" Height="20px" OnClick="imgbtnInsurance_OnClick" />
                                                </ItemTemplate>
                                                <HeaderStyle Width="30px"></HeaderStyle>
                                                <ItemStyle Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="ClaimNo" FilterControlAltText="Filter ClaimNo column"
                                                HeaderText="Claim #" SortExpression="ClaimNo" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                                UniqueName="ClaimNo" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="8%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="application_name" FilterControlAltText="Filter application_name column"
                                                HeaderText="Application" SortExpression="application_name" AutoPostBackOnFilter="true"
                                                FilterControlWidth="60%" UniqueName="application_name" AllowFiltering="true"
                                                CurrentFilterFunction="StartsWith">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="8%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="Category" FilterControlAltText="Filter Category column"
                                                HeaderText="Category" SortExpression="Category" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                UniqueName="Category" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                <ItemTemplate>
                                                    <asp:LinkButton ID="lnkCategory" runat="server" Text='<%# Eval("Category") %>' ForeColor="blue"></asp:LinkButton>
                                                </ItemTemplate>
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="center" Width="13%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="13%" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <%--  <telerik:GridBoundColumn DataField="AR_Age" FilterControlAltText="Filter AR_Age column"
                                                HeaderText="AR Age" SortExpression="AR_Age" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                                FooterStyle-BackColor="Yellow" FooterStyle-VerticalAlign="Top" Aggregate="Custom"
                                                FooterAggregateFormatString="Total:" UniqueName="AR_Age" AllowFiltering="true"
                                                FooterStyle-Font-Bold="true" FooterStyle-HorizontalAlign="Right" CurrentFilterFunction="StartsWith">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="right" Width="6%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Wrap="true" Font-Bold="true" Width="6%" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>--%>
                                            <telerik:GridBoundColumn DataField="ar_amount" FilterControlAltText="Filter ar_amount  column"
                                                HeaderText="Claim Amount " SortExpression="ar_amount" AutoPostBackOnFilter="true"
                                                DataType="System.Decimal" Aggregate="Sum" FooterAggregateFormatString="{0:n2}"
                                                FooterStyle-HorizontalAlign="Right" FooterStyle-BackColor="Yellow" FooterStyle-VerticalAlign="Top"
                                                FilterControlWidth="60%" UniqueName="ar_amount" AllowFiltering="true" CurrentFilterFunction="StartsWith"
                                                DataFormatString="{0:n2}">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="right" Width="6%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Wrap="true" Font-Bold="true" Width="6%" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <%-- <telerik:GridBoundColumn HeaderText="Claim Count" DataField="ClaimCount" AutoPostBackOnFilter="true"
                                                Aggregate="Sum" SortExpression="ClaimCount" FilterControlAltText="Filter ClaimCount column"
                                                FooterStyle-VerticalAlign="Top" FooterAggregateFormatString="{0}" CurrentFilterFunction="EqualTo"
                                                FilterControlWidth="60%" FooterStyle-HorizontalAlign="Right" UniqueName="ClaimCount"
                                                FooterStyle-BackColor="Yellow" AllowFiltering="true">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Right" Width="6%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="6%" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>--%>
                                            <telerik:GridBoundColumn DataField="studentname" FilterControlAltText="Filter studentname column"
                                                HeaderText="Student Name" SortExpression="studentname" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" UniqueName="studentname" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="14%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="14%" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="pricarriername" FilterControlAltText="Filter pricarriername column"
                                                HeaderText="Carrier Name" SortExpression="pricarriername" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" UniqueName="pricarriername" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="14%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="14%" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="schoolname" FilterControlAltText="Filter schoolname column"
                                                HeaderText="School Name" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                SortExpression="schoolname" UniqueName="schoolname" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="14%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="14%" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <%--<telerik:GridBoundColumn DataField="Followup_date" DataType="System.DateTime" FilterControlAltText="Filter Followup_date column"
                                                HeaderText="Followup Date" UniqueName="Followup_date" AutoPostBackOnFilter="true"
                                                SortExpression="Followup_date" FilterControlWidth="60%" AllowFiltering="true"
                                                CurrentFilterFunction="EqualTo">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="8%"
                                                    Wrap="false" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>--%>
                                            <telerik:GridBoundColumn DataField="DOS" DataType="System.DateTime" FilterControlAltText="Filter DOS column"
                                                HeaderText="DOS" UniqueName="DOS" AutoPostBackOnFilter="true" SortExpression="DOS"
                                                FilterControlWidth="60%" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="8%"
                                                    Wrap="false" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Owner" DataField="Owner" AutoPostBackOnFilter="true"
                                                SortExpression="Owner" DataType="System.String" FilterControlAltText="Filter Owner column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="60%" UniqueName="Owner"
                                                AllowFiltering="true">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="9%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="9%" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <%--<telerik:GridTemplateColumn HeaderText="User Completed?" DataField="usercompleteFlag"
                                                AutoPostBackOnFilter="true" SortExpression="usercompleteFlag" FilterControlAltText="Filter usercompleteFlag column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="60%" UniqueName="usercompleteFlag"
                                                AllowFiltering="true">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbUserComplte" runat="server" Enabled="false" Checked='<%# IIF(Eval("usercompleteFlag")="Y","True","False") %>' />
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbUserComplte" runat="server" Enabled="false" Checked='<%# IIF(Eval("usercompleteFlag")="Y","True","False") %>' />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbUserComplte" runat="server" />
                                                </InsertItemTemplate>
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="8"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>--%>
                                            <telerik:GridBoundColumn HeaderText="AR Ref#" DataField="pm_ar_queue_txn_id" AutoPostBackOnFilter="true"
                                                SortExpression="pm_ar_queue_txn_id" FilterControlAltText="Filter pm_ar_queue_txn_id column"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="60%" UniqueName="pm_ar_queue_txn_id"
                                                AllowFiltering="true">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Right" Width="6%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="6%" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>                                        
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                    <asp:SqlDataSource ID="sdsARQueue" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="  
SELECT
        ROUND(TRUNC(SYSDATE) - paqt.followup_date)                                      ar_age
      , paqt.ar_balance
      , paqt.open_claims                                                                ClaimCount
      , pty.name || ' ' || pty.suffix || ', ' || pty.first_name || ' ' || pty.middle_initial                                           studentname
      , sii.stu_id      
      , g.name                                                                          schoolname
      , NVL(pic.vivature_payer_desc, ic.carrier_name) 					                pricarriername
      , TO_CHAR(paqt.followup_date, 'MM-dd-yyyy')                                       Followup_date  
      , DECODE(paqt.application_name, 'PM', 'HEALTH','ADS', 'ATHLETIC', paqt.application_name )           application_name
      , pac.description                                                                 Category
      , pac.Category_code                                                               Category_code
      , paqt.stu_ins_info_id 
      , ou.username                                                                     Owner
      , stu.grp_id
      , paqt.org_usr_id
      , paqt.pm_ar_cat_id
      , paqt.application_name                                                           claimsource
      , (SELECT count(a.att_id) FROM attachments a where a.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id ) att_count
      , paqt.UTAB_completed_flag                                                        usercompleteFlag
      , paqt.pm_ar_queue_txn_id 
      , paqc.amd_clm_hdr_id                                                             ClaimNo
      , TO_CHAR(ach.DOS, 'MM-dd-yyyy')                                                  DOS         
      , paqc.ar_amount     
      , paqc.pm_ar_queue_clm_id                                                                 
FROM
      pm_ar_queue_txns                      paqt
      JOIN pm_ar_queue_claims               paqc        ON      ( paqc.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id )
      JOIN amd_claim_hdrs                   ach         ON      ( ach.amd_clm_hdr_id = paqc.amd_clm_hdr_id )
      JOIN student_insurance_info           sii         ON      ( sii.stu_ins_info_id = paqt.stu_ins_info_id )  
      JOIN students                         stu         ON      ( stu.stu_id = sii.stu_id)
      JOIN pm_ar_categories                 pac         ON      ( pac.pm_ar_cat_id = paqt.pm_ar_cat_id)
      JOIN groups                           g           ON      ( stu.grp_id = g.grp_id )
      JOIN organization_users               ou          ON      ( paqt.org_usr_id = ou.org_usr_id )
      JOIN parties                          pty         ON      ( stu.pty_id = pty.pty_id )
      LEFT JOIN insurance_carriers	        ic 		    ON	    ( sii.ins_car_id = ic.ins_car_id )
      LEFT JOIN pm_insurance_carriers	    pic 	    ON	    ( sii.pm_ins_car_id = pic.pm_ins_car_id )
WHERE
      --paqt.resolved_org_usr_id IS NULL  -- kksri commented on 02-27-2016
      paqt.ar_resp_id IS NULL                                          -- kksri added on 02-27-2016
      AND paqt.system_closed_flag = 'N'                   -- kksri added on 02-27-2016
      AND paqc.resolved_org_usr_id IS NULL              -- Sridevi added on 11-03-2016
      AND (paqt.org_usr_id = :P_USER_ID or 0 = :P_USER_ID)
      AND (stu.grp_id = :P_GRP_ID or 0 = :P_GRP_ID)
      AND 
      (
            (:P_SHOW_FUTURE_FOLLOWUPS = 'N' AND paqt.followup_date &lt;= TRUNC(SYSDATE))
            OR
            :P_SHOW_FUTURE_FOLLOWUPS = 'Y' 
      )
ORDER BY 
       ach.DOS
        ">
                        <SelectParameters>
                            <asp:ControlParameter Name="P_USER_ID" ControlID="rcbUsers" DbType="Int32" />
                            <asp:ControlParameter Name="P_GRP_ID" ControlID="rcbGroup" DefaultValue="0" DbType="Int32" />
                            <asp:Parameter Name="P_SHOW_FUTURE_FOLLOWUPS" DbType="String" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                    <asp:SqlDataSource ID="sdsUserFilter" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
	ou.username User_Name
	, ou.org_usr_id
FROM   
      organization_users ou
WHERE
	ou.org_usr_id IN (
		SELECT
			t.org_usr_id
		FROM
			pm_ar_queue_txns	t
		WHERE
			t.ar_resp_id IS NULL
			AND t.system_closed_flag = 'N'
		)
	OR ou.username IN user
ORDER BY
      ou.username ">
                        <%--<SelectParameters>
                            <asp:Parameter Name="P_USER_NAME" Type="String" />
                        </SelectParameters>--%>
                    </asp:SqlDataSource>
                    <asp:SqlDataSource ID="sdsGroups" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
     g.name grp_name
      , g.grp_id
FROM   
      groups g
WHERE
      g.school_flag = 'Y'
ORDER BY
      g.name "></asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <asp:Label ID="lblError" runat="server" Font-Bold="true" ForeColor="Red"></asp:Label>
                    <asp:HiddenField ID="hfReminderClose" runat="server" />
                    <asp:Button ID="rbExport" runat="server" Style="display: none;" />
                    <asp:HiddenField ID="hfSelARTxnID" runat="server" />
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwInsurance" runat="server" Modal="true" KeepInScreenBounds="true"
            Behaviors="Close, Move" VisibleStatusbar="false" OnClientShow="rwInsurance_OnClientShow"
            OnClientClose="rwInsurance_OnClientClose">
            <ContentTemplate>
                <div id="divInsurance" runat="server">
                    <UC:ucInsuranceInfo ID="ucInsuranceInfo" runat="server" />
                </div>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>    
    <div id="divAttach" runat="server">
        <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
    </div>
    <div id="divucARQueue" runat="server">
        <UC:ucARQueue ID="ucARQueue" runat="server" />
    </div>
    </form>
</body>
</html>
