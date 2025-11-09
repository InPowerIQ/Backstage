<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AccumulatorAdjustment.aspx.vb"
    Inherits="Claims_AccumulatorAdjustment" %>

<%@ Register Src="~/Tools/ucSearchEmployee.ascx" TagName="ucSearchEmployee" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucClaimsAccumsearch.ascx" TagName="ucClaimsAccumsearch"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAccumulatorAudjust" runat="server">
    <telerik:RadScriptManager ID="rsmAccumulatorAudjust" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpAccumulatorAudjust" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramAccumulatorAudjust" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAccumulatorAudjust">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAccumulatorAudjust" LoadingPanelID="ralpAccumulatorAudjust" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbAccumulatorAudjust" runat="server">
        <script language="javascript" type="text/javascript">
            var AllowRowSelect = "Y";
            var SelectedIndex = "";

            function AccumAdj_OnGridCreated(sender, args) {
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
                var otherCtrlHt = 200;
                var usableHt = browserWinHeight - otherCtrlHt;
                if ($find("<%= rgAccumBucket.ClientID %>") != null) {
                    var rgAccumBucket = $find("<%= rgAccumBucket.ClientID %>").GridDataDiv;
                    var dhAccumBucket = $find("<%= rgAccumBucket.ClientID %>").get_masterTableView().get_element().clientHeight;
                    var AccumBucketDecidedHt = usableHt * 0.5;

                    if (AccumBucketDecidedHt > dhAccumBucket) {
                        rgAccumBucket.style.height = dhAccumBucket + "px";
                        $find("<%= rgAccumBucket.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgAccumBucket.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        rgAccumBucket.style.height = AccumBucketDecidedHt + "px";
                        $find("<%= rgAccumBucket.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgAccumBucket.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("<%=rgAccumBucket.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        rgAccumBucket.scrollTop = $find("<%=rgAccumBucket.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                if ($find("<%= rgAccTranscations.ClientID %>") != null) {
                    var rgAccTranscations = $find("<%= rgAccTranscations.ClientID %>").GridDataDiv;
                    var dhAccTranscations = $find("<%= rgAccTranscations.ClientID %>").get_masterTableView().get_element().clientHeight;
                    var AccTranscationsDecidedHt = usableHt * 0.24;

                    if (AccTranscationsDecidedHt > dhAccTranscations) {
                        $find("<%= rgAccTranscations.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgAccTranscations.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        rgAccTranscations.style.height = dhAccTranscations + "px";
                    }
                    else {
                        rgAccTranscations.style.height = AccTranscationsDecidedHt + "px";
                        $find("<%= rgAccTranscations.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgAccTranscations.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("<%=rgAccTranscations.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        rgAccTranscations.scrollTop = $find("<%=rgAccTranscations.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }
            function MenuShowing(sender, args) {
                if (column == null) return;
                var menu = sender;
                var items = menu.get_items();
                if (column.get_dataType() == "System.String") {
                    var i = 0;
                    while (i < items.get_count()) {
                        if (!(items.getItem(i).get_value() in { 'Custom': '' })) {
                            var item = items.getItem(i);
                            if (item != null)
                                item.set_visible(true);
                        }
                        else {
                            var item = items.getItem(i);
                            if (item != null)
                                item.set_visible(false);
                        }
                        i++;
                    }
                }
                if (column.get_dataType() == "System.DateTime") {
                    var j = 0;
                    if (column.get_uniqueName() == "TimeStamp") {
                        if (column.get_uniqueName() == "TimeStamp") {
                            while (j < items.get_count()) {
                                if (!(items.getItem(j).get_value() in { 'NoFilter': '', 'GreaterThanOrEqualTo': 'GreaterThanOrEqualTo', 'LessThanOrEqualTo': 'LessThanOrEqualTo' })) {
                                    var item = items.getItem(j); if (item != null)
                                        item.set_visible(false);
                                }
                                else {
                                    var item = items.getItem(j);
                                    if (item != null)
                                        item.set_visible(true);
                                }

                                j++;
                            }
                        }
                    }

                }

                column = null;
                menu.repaint();
            }

            function rgAccTranscations_filterMenuShowing(sender, eventArgs) {
                column = eventArgs.get_column();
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
                if ((args.get_keyCode() == 13) || (args.get_keyCode == 10)) {
                    args.set_cancel(true);
                }
            }

            function rtbSearch_OnClientClicked(sender, args) {
                document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfUcName").value = "Search Patient for Accum Adjust";
                document.getElementById("<%= ucSearchEmployee.clientID %>" + "_hfPagevalidator").value = "Accum_Adjust";
                ucSearchEmployee();
            }

            //            function rbFind_OnClientClicked(sender, args) {
            //                ucClaimsAccumSearch();
            //            }

            function imgFind_OnClientClick(sender) {
                ucClaimsAccumSearch();
                return false;
            }

            function ucClaimsAccumSearchReturn(pty_id, first_name, name, gender, fid_ssn, member_id, marital_status, birth_date) {
                $find("<%= rtbFirstName.ClientID %>").set_value(first_name);
                $find("<%= rtbLastName.ClientID %>").set_value(name);
                if (gender == "F")
                    $find("<%= rtbGender.ClientID %>").set_value("FEMALE");
                else if (gender == "M")
                    $find("<%= rtbGender.ClientID %>").set_value("MALE");
                $find("<%= rtbDOB.ClientID %>").set_value(birth_date);
                $find("<%= rtbMarital.ClientID %>").set_value(marital_status);
                $find("<%= rtbSsn.ClientID %>").set_value(fid_ssn);
                $find("<%= rtbMemberId.ClientID %>").set_value(member_id);
                document.getElementById("<%=hfAccumPtyID.ClientID%>").value = pty_id;
                document.getElementById("<%=btnFind.ClientID%>").click();
            }

            function ReturnSearchEmployee(pty_id, FirstName, Name, gender, SSN, Member_Id, MaritalStatus, DOB) {
                $find("<%= rtbFirstName.ClientID %>").set_value(FirstName);
                $find("<%= rtbLastName.ClientID %>").set_value(Name);
                if (gender == "F")
                    $find("<%= rtbGender.ClientID %>").set_value("FEMALE");
                else if (gender == "M")
                    $find("<%= rtbGender.ClientID %>").set_value("MALE");
                $find("<%= rtbDOB.ClientID %>").set_value(DOB);
                $find("<%= rtbMarital.ClientID %>").set_value(MaritalStatus);
                $find("<%= rtbSsn.ClientID %>").set_value(SSN);
                $find("<%= rtbMemberId.ClientID %>").set_value(Member_Id);
                document.getElementById("<%=hfAccumPtyID.ClientID%>").value = pty_id;
                document.getElementById("<%=btnFind.ClientID%>").click();
            }
            function rgAccumBucket_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("valAccumBucket")) {
                        Page_BlockSubmit = false;
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }

                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("valAccumBucket")) {
                        args.set_cancel(true);
                    }
                    else {
                        var rgAccumBucket = $find("<%=rgAccumBucket.ClientID %>").get_masterTableView();
                        if (rgAccumBucket.get_insertItem() != null) {
                            var rdpEffectiveDate = $telerik.findElement(rgAccumBucket.get_insertItem(), "rdpEffectiveDate").value;
                            var rdpTerminationDate = $telerik.findElement(rgAccumBucket.get_insertItem(), "rdpTerminationDate").value;
                            if ($telerik.findElement(rgAccumBucket.get_insertItem(), "rcbAccrTypCode").value == 'LIFETIME') {
                                if (rdpEffectiveDate != "" || rdpTerminationDate != "") {
                                    alert("For LIFETIME accumulators the Eff date and Term date must be blank");
                                    args.set_cancel(true);
                                }
                            }
                            else {
                                if (rdpEffectiveDate == "" || rdpTerminationDate == "") {
                                    alert("Eff date and Term date must be entered");
                                    args.set_cancel(true);
                                }
                            }
                        }
                    }
                }
            }


            function rgAccTranscations_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("valAccTranscations")) {
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }

            function AddNewRecordButton_OnClientClick(sender) {
                if (document.getElementById("<%=hfAccumPtyID.ClientID%>").value == "") {
                    alert("Please select a Party");
                    return false;
                }
                else if (document.getElementById("<%= hfRowSelect.ClientID%>").value == "YES") {
                    alert("Please save or cancel the Changes");
                    return false;
                }
            }
            function TransAddNewRecordButton_OnClientClick(sender) {
                if (document.getElementById("<%=hfAccumPtyID.ClientID%>").value == "") {
                    alert("Please select a Party");
                    return false;
                }
                else if (document.getElementById("<%= hfRowSelect.ClientID%>").value == "YES") {
                    alert("Please save or cancel the Changes");
                    return false;
                }
                else if ($find('<%= rgAccumBucket.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                    alert("Please select Accumulator buckets before adding Accrual Transacions");
                    return false;
                }
            }
            function AccumAdj_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }
            function rgAccumBucket_OnRowClick(sender, args) {
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                }
            }

            function rgAccumBucket_OnRowSelecting(sender, args) {
                if (AllowRowSelect == "Y") {
                    if (document.getElementById("<%= hfRowSelect.ClientID%>").value == "YES") {
                        alert("Please save or cancel the Changes");
                        sender.ClientSettings.EnablePostBackOnRowClick = false;
                        args.set_cancel(true);
                        AllowRowSelect = "N";
                        sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                        AllowRowSelect = "Y";
                    }
                }
            }
            function rcbAccCode_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById(sender.get_id().replace("rcbAccCode", "lbldescription")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblItemDescription").innerHTML;
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <table width="100%" runat="server" id="tblAccumulatorAudjust" style="table-layout: fixed">
        <tr>
            <td>
                <table width="60%">
                    <tr>
                        <td>
                            <%--  <telerik:RadButton ID="rbFind" runat="server" Text="Find" Style="text-align: center"
                                OnClientClicked="rbFind_OnClientClicked" Width="80px" AutoPostBack="false">
                            </telerik:RadButton>--%>
                            <asp:ImageButton ID="imgFind" runat="server" ImageUrl="~/Picture/FindImage.jpg" OnClientClick="return imgFind_OnClientClick(this);"
                                ToolTip="Find" TabIndex="0" Style="cursor: pointer" Width="20px" Height="20px" />
                        </td>
                        <td style="white-space: nowrap">
                            <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="200px" MaxLength="40"
                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                        <td style="white-space: nowrap">
                            <asp:Label ID="lblLastName" runat="server" Text="Last Name"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbLastName" runat="server" Width="200px" MaxLength="40"
                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                        <td style="white-space: nowrap">
                            <asp:Label ID="lblGender" runat="server" Text="Gender"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbGender" runat="server" ReadOnly="true" Width="100px" onkeydown="PreventBackSpaceTemp(this, event);"
                                ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <telerik:RadButton ID="rtbSearch" runat="server" Width="80px" OnClientClicked="rtbSearch_OnClientClicked"
                                Text="Search" AutoPostBack="false">
                            </telerik:RadButton>
                        </td>
                        <td style="white-space: nowrap">
                            <asp:Label ID="lblSsn" runat="server" Text="SSN"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbSsn" runat="server" Width="200px" MaxLength="12" ReadOnly="true"
                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                        <td style="white-space: nowrap">
                            <asp:Label ID="lblMarital" runat="server" Text="Marital Status"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbMarital" ReadOnly="true" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                ClientEvents-OnKeyPress="RestrictEnterKey" Width="200px">
                            </telerik:RadTextBox>
                        </td>
                        <td style="white-space: nowrap">
                            <asp:Label ID="lblDOB" runat="server" Text="DOB"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbDOB" runat="server" Width="100px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                EnabledStyle-HorizontalAlign="Center" onkeydown="PreventBackSpaceTemp(this, event);">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="2" style="white-space: nowrap;padding-left:115px;">
                            <asp:Label ID="lblMemberId" runat="server" Text="Member ID"></asp:Label>
                        </td>
                        <td colspan="5">
                            <telerik:RadTextBox ID="rtbMemberId" ReadOnly="true" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                ClientEvents-OnKeyPress="RestrictEnterKey" Width="200px">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <table id="tblAccumBuckets" runat="server" width="100%" style="vertical-align: top;
                    table-layout: fixed">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgAccumBucket" runat="server" Width="100%" AllowFilteringByColumn="false"
                                AllowSorting="true" DataSourceID="sdsAccumBucket" AutoGenerateColumns="false"
                                GridLines="None" GroupPanelPosition="Top">
                                <ValidationSettings ValidationGroup="valAccumBucket" />
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings EnablePostBackOnRowClick="true">
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="true" FrozenColumnsCount="3" SaveScrollPosition="true" />
                                    <ClientEvents OnGridCreated="AccumAdj_OnGridCreated" OnCommand="rgAccumBucket_OnCommand"
                                        OnRowClick="rgAccumBucket_OnRowClick" OnRowSelecting="rgAccumBucket_OnRowSelecting" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="false" EditMode="InPlace" AllowMultiColumnSorting="true"
                                    DataKeyNames="acc_buc_id" CommandItemDisplay="Top">
                                    <CommandItemSettings AddNewRecordText="Add Accumulator Buckets" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Add Accumulator Buckets" CommandName="InitInsert" OnClientClick="return AddNewRecordButton_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Accumulator Buckets"
                                                        OnClientClick="return AddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                                <td align="right" width="70px">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="width: 63px">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                            <HeaderStyle HorizontalAlign="Center" Wrap="false" VerticalAlign="Top" Width="60px" />
                                            <ItemStyle HorizontalAlign="Center" Wrap="false" VerticalAlign="Top" Width="60px" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="acc_typ_desc" FilterControlAltText="Filter acc_typ_desc column"
                                            AutoPostBackOnFilter="true" HeaderText="Type" DataType="System.String" FilterControlWidth="70%"
                                            SortExpression="acc_typ_desc" UniqueName="acc_typ_desc">
                                            <ItemTemplate>
                                                <asp:Label ID="lblacc_typ_desc" SkinID="NoBold" runat="server" Text='<%# Eval("acc_typ_desc") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="acc_code" FilterControlAltText="Filter acc_code column"
                                            AutoPostBackOnFilter="true" HeaderText="Accumulator" DataType="System.String"
                                            FilterControlWidth="70%" SortExpression="acc_code" UniqueName="acc_code">
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox ID="rcbAccCode" runat="server" Height="200px" Width="90%" DataTextField="acc_code"
                                                    TabIndex="11" DataValueField="acc_id" DropDownWidth="550px" EmptyMessage="Select"
                                                    HighlightTemplatedItems="true" EnableLoadOnDemand="true" Filter="StartsWith"
                                                    ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true" MarkFirstMatch="true"
                                                    OnClientKeyPressing="AccumAdj_OnClientKeyPressing" DataSourceID="sdsAccCode"
                                                    OnClientSelectedIndexChanged="rcbAccCode_OnClientSelectedIndexChanged">
                                                    <HeaderTemplate>
                                                        <table style="width: 505px">
                                                            <tr>
                                                                <td style="width: 155px; white-space: nowrap" align="left" valign="top">
                                                                    <asp:Label ID="lblAccumulator" runat="server" Text="Accumulator"></asp:Label>
                                                                </td>
                                                                <td style="width: 275px; white-space: nowrap" align="left" valign="top">
                                                                    <asp:Label ID="lblDes" runat="server" Text="Description"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <table style="width: 505px">
                                                            <tr>
                                                                <td style="width: 155px;" align="left" valign="top">
                                                                    <asp:Label ID="lblItemAccum" runat="server" SkinID="NoBold" Text='<%#Eval("acc_code")%>'></asp:Label>
                                                                </td>
                                                                <td style="width: 275px;" align="left" valign="top">
                                                                    <asp:Label ID="lblItemDescription" runat="server" SkinID="NoBold" Text='<%#Eval("description")%>'></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblrfvAccCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvAccCode" runat="server" ControlToValidate="rcbAccCode"
                                                    InitialValue="" ErrorMessage="Please select Accumulator" ForeColor="Red" ValidationGroup="valAccumBucket"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblacc_code" SkinID="NoBold" runat="server" Text='<%# Eval("acc_code") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="170px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="170px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="accr_typ_code" FilterControlAltText="Filter accr_typ_code column"
                                            AutoPostBackOnFilter="true" HeaderText="Accrual Type" DataType="System.String"
                                            FilterControlWidth="70%" SortExpression="accr_typ_code" UniqueName="accr_typ_code">
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox ID="rcbAccrTypCode" runat="server" Height="200px" Width="90%"
                                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                                    DataTextField="accr_typ_code" DataValueField="accr_typ_id" DropDownWidth="550px"
                                                    EmptyMessage="Select" TabIndex="12" EnableLoadOnDemand="true" Filter="StartsWith"
                                                    OnClientKeyPressing="AccumAdj_OnClientKeyPressing" AppendDataBoundItems="true"
                                                    DataSourceID="sdsAccrTypCode">
                                                    <HeaderTemplate>
                                                        <table style="width: 505px">
                                                            <tr>
                                                                <td align="left" style="width: 155px; white-space: nowrap" valign="top">
                                                                    <asp:Label ID="lbAccrTypeCode" runat="server" Text="Accrual Type"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 275px;" valign="top">
                                                                    <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ItemTemplate>
                                                        <table style="width: 505px">
                                                            <tr>
                                                                <td style="width: 155px;" valign="top" align="left">
                                                                    <asp:Label ID="lblItemAccTypCode" runat="server" SkinID="NoBold" Text='<%#Eval("accr_typ_code")%>'></asp:Label>
                                                                </td>
                                                                <td style="width: 275px;" valign="top" align="left">
                                                                    <asp:Label ID="lblItemDescription" runat="server" SkinID="NoBold" Text='<%#Eval("description")%>'></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ItemTemplate>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblrfvAccrTypCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvAccrTypCode" runat="server" ControlToValidate="rcbAccrTypCode"
                                                    InitialValue="" ErrorMessage="Please select Accrual Type" ForeColor="Red" ValidationGroup="valAccumBucket"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblaccr_typ_code" SkinID="NoBold" runat="server" Text='<%# Eval("accr_typ_code") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="170px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="170px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="effective_date" FilterControlAltText="Filter effective_date column"
                                            AutoPostBackOnFilter="true" HeaderText="Eff Date" DataType="System.DateTime"
                                            FilterControlWidth="80%" SortExpression="effective_date" UniqueName="effective_date">
                                            <InsertItemTemplate>
                                                <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" Width="100px" MinDate="01/01/1800"
                                                    MaxDate="01/01/3000">
                                                    <DateInput ID="diAccumEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="13"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblEffectiveDate" SkinID="NoBold" runat="server" Text='<%# Eval("effective_date", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="termination_date" FilterControlAltText="Filter termination_date column"
                                            AutoPostBackOnFilter="true" HeaderText="Term Date" DataType="System.DateTime"
                                            FilterControlWidth="80%" SortExpression="termination_date" UniqueName="termination_date">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpTerminationDate" runat="server" Width="100px" MinDate="01/01/1800"
                                                    MaxDate="01/01/3000">
                                                    <DateInput ID="diAccumTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="14"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblTerminationDate" SkinID="NoBold" runat="server" Text='<%# Eval("termination_date", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="120px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="120px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ind_accr_amt" FilterControlAltText="Filter ind_accr_amt column"
                                            AutoPostBackOnFilter="true" HeaderText="Indiv Amt" DataType="System.Decimal"
                                            FilterControlWidth="80%" SortExpression="ind_accr_amt" UniqueName="ind_accr_amt">
                                            <InsertItemTemplate>
                                                <asp:Label ID="lblIndAccrAmt" SkinID="NoBold" runat="server" Text="0.00"></asp:Label>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblIndAccrAmt" SkinID="NoBold" runat="server" Text='<%# String.Format("{0:n2}",Eval("ind_accr_amt")) %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ind_accr_unit" FilterControlAltText="Filter ind_accr_unit column"
                                            AutoPostBackOnFilter="true" HeaderText="Indiv Unit" DataType="System.Decimal"
                                            FilterControlWidth="80%" SortExpression="ind_accr_unit" UniqueName="ind_accr_unit">
                                            <InsertItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbIndAccrUnit" NumberFormat-DecimalDigits="0" runat="server"
                                                    TabIndex="15" Value="0" EnabledStyle-HorizontalAlign="Right" Width="120px" MaxLength="4"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblIndAccrUnit" SkinID="NoBold" runat="server" Text='<%# Eval("ind_accr_unit") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="fam_accr_amt" FilterControlAltText="Filter fam_accr_amt column"
                                            AutoPostBackOnFilter="true" HeaderText="Family Amt" DataType="System.Decimal"
                                            FilterControlWidth="80%" SortExpression="fam_accr_amt" UniqueName="fam_accr_amt">
                                            <InsertItemTemplate>
                                                <asp:Label ID="lblFamAccrAmt" SkinID="NoBold" runat="server" Text="0.00"></asp:Label>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblFamAccrAmt" SkinID="NoBold" runat="server" Text='<%# String.Format("{0:n2}",Eval("fam_accr_amt")) %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="fam_accr_unit" FilterControlAltText="Filter fam_accr_unit column"
                                            AutoPostBackOnFilter="true" HeaderText="Family Unit" DataType="System.Decimal"
                                            FilterControlWidth="80%" SortExpression="fam_accr_unit" UniqueName="fam_accr_unit">
                                            <InsertItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbFamAccrUnit" NumberFormat-DecimalDigits="0" runat="server"
                                                    TabIndex="16" Value="0" EnabledStyle-HorizontalAlign="Right" Width="120px" MaxLength="4"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblFamAccrUnit" SkinID="NoBold" runat="server" Text='<%# Eval("fam_accr_unit") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="description" FilterControlAltText="Filter description column"
                                            AutoPostBackOnFilter="true" HeaderText="Description" DataType="System.String"
                                            FilterControlWidth="70%" SortExpression="description" UniqueName="description">
                                            <EditItemTemplate>
                                                <asp:Label ID="lbldescription" SkinID="NoBold" runat="server"></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lbldescription" SkinID="NoBold" runat="server" Text='<%# Eval("description") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="200px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="200px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="BucketFor" FilterControlAltText="Filter BucketFor column"
                                            AutoPostBackOnFilter="true" HeaderText="Bucket For" DataType="System.String"
                                            FilterControlWidth="70%" SortExpression="BucketFor" UniqueName="BucketFor">
                                            <InsertItemTemplate>
                                                <asp:Label ID="lblBucketFor" SkinID="NoBold" runat="server" Text="FOR ?????"></asp:Label>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblBucketFor" SkinID="NoBold" runat="server" Text='<%# Eval("BucketFor") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="lastUpdatedBy" FilterControlAltText="Filter lastUpdatedBy column"
                                            AutoPostBackOnFilter="true" HeaderText="Last Updated By" DataType="System.String"
                                            FilterControlWidth="70%" SortExpression="lastUpdatedBy" UniqueName="lastUpdatedBy">
                                            <ItemTemplate>
                                                <asp:Label ID="lbllastUpdatedBy" SkinID="NoBold" runat="server" Text='<%# Eval("lastUpdatedBy") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="lastUpdateDate" FilterControlAltText="Filter lastUpdateDate column"
                                            AutoPostBackOnFilter="true" HeaderText="Last Update Date" DataType="System.DateTime"
                                            FilterControlWidth="70%" SortExpression="lastUpdateDate" UniqueName="lastUpdateDate">
                                            <ItemTemplate>
                                                <asp:Label ID="lbllastUpdateDate" SkinID="NoBold" runat="server" Text='<%# Eval("lastUpdateDate", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="createdBy" FilterControlAltText="Filter createdBy column"
                                            AutoPostBackOnFilter="true" HeaderText="Created By" DataType="System.String"
                                            FilterControlWidth="70%" SortExpression="createdBy" UniqueName="createdBy">
                                            <ItemTemplate>
                                                <asp:Label ID="lblcreatedBy" SkinID="NoBold" runat="server" Text='<%# Eval("createdBy") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="createdDate" FilterControlAltText="Filter createdDate column"
                                            AutoPostBackOnFilter="true" HeaderText="Creattion Date" FilterControlWidth="70%"
                                            DataType="System.DateTime" SortExpression="createdDate" UniqueName="createdDate">
                                            <ItemTemplate>
                                                <asp:Label ID="lblcreatedDate" SkinID="NoBold" runat="server" Text='<%# Eval("createdDate", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure want to delete the Type - {0} ?"
                                            FilterControlAltText="Filter column column" UniqueName="DeleteCommandColumn"
                                            ConfirmTextFields="acc_typ_desc">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="False" />
                                            <ItemStyle HorizontalAlign="Center" Width="40px" Wrap="False" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsAccumBucket" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT 
                                                        ab.ind_accr_amt
                                                        , ab.fam_accr_amt
                                                        , ab.ind_accr_unit
                                                        , ab.fam_accr_unit
                                                        , ab.acc_buc_id
                                                        , ab.acc_id
                                                        , ab.ref_id
                                                        , ab.pty_id
                                                        , ab.effective_date                                                                     effective_date 
                                                        , ab.termination_date                                                                   termination_date     
                                                        , ab.last_updated_by                                                                    lastUpdatedBy
                                                        , TRUNC(ab.last_update_date)                                                                   lastupdateDate 
                                                        , ab.created_by                                                                         createdBy
                                                        , TRUNC(ab.creation_date)                                                                      createdDate 
                                                        , aat.accr_typ_code
                                                        , a.acc_code
                                                        , a.description
                                                        , (SELECT description FROM accumulator_types at  where at.acc_typ_id = a.acc_typ_id)      acc_typ_desc
                                                        , acm_pkg.get_accr_bucket_for (ab.acc_buc_id)                                             BucketFor
                                                FROM 
                                                        accum_buckets               ab 
                                                        JOIN accum_accrual_types    aat    ON (aat.accr_typ_id = ab.accr_typ_id)
                                                        JOIN accumulators           a      ON (a.acc_id = ab.acc_id)
                                               WHERE 
                                                        ab.pty_id = :P_PTY_ID 
                                               ORDER BY 
                                                        acm_pkg.get_accum_typ_desc(ab.acc_buc_id), ab.effective_date DESC, ab.termination_date DESC">
                                <SelectParameters>
                                    <asp:ControlParameter ControlID="hfAccumPtyID" Name="P_PTY_ID" PropertyName="Value"
                                        DefaultValue="0" DbType="Int32" />
                                </SelectParameters>
                            </asp:SqlDataSource>
                            <asp:SqlDataSource ID="sdsAccCode" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT 
                                                                              a.acc_id
                                                                            , a.acc_code
                                                                            , a.description
                                                                        FROM 
                                                                            accumulators a 
                                                                        ORDER BY            
	                                                                        a.acc_code"></asp:SqlDataSource>
                            <asp:SqlDataSource ID="sdsAccrTypCode" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT 
                                                                              aat.accr_typ_id
                                                                            , aat.accr_typ_code
                                                                            , aat.description
                                                                       FROM 
                                                                            accum_accrual_types aat 
                                                                      ORDER BY            
	                                                                        aat.accr_typ_code"></asp:SqlDataSource>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <table id="tblAccLvl" runat="server" width="100%" style="vertical-align: top; table-layout: fixed">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgAccTranscations" runat="server" Width="100%" AllowFilteringByColumn="false"
                                AllowSorting="true" DataSourceID="sdsAccTranscations" GridLines="None" GroupPanelPosition="Top"
                                AutoGenerateColumns="false">
                                <ValidationSettings ValidationGroup="valAccTranscations" />
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings>
                                    <Scrolling AllowScroll="true" SaveScrollPosition="true" UseStaticHeaders="true" />
                                    <ClientEvents OnCommand="rgAccTranscations_OnCommand" OnGridCreated="AccumAdj_OnGridCreated"
                                        OnFilterMenuShowing="rgAccTranscations_filterMenuShowing" />
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling FrozenColumnsCount="2" />
                                </ClientSettings>
                                <FilterMenu OnClientShown="MenuShowing" />
                                <MasterTableView AutoGenerateColumns="false" EditMode="InPlace" AllowMultiColumnSorting="true"
                                    DataKeyNames="acc_trn_id" DataSourceID="sdsAccTranscations" CommandItemDisplay="Top">
                                    <CommandItemSettings AddNewRecordText="Add Accrual Transactions" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                        ToolTip="Add Accrual Transactions" CommandName="InitInsert" OnClientClick="return TransAddNewRecordButton_OnClientClick(this);" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Accrual Transactions"
                                                        OnClientClick="return TransAddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                                <td align="right" width="70px">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="width: 63px">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                            <HeaderStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                            <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn DataField="TransType" FilterControlAltText="Filter TransType column"
                                            AutoPostBackOnFilter="true" HeaderText="Trans Type" DataType="System.String"
                                            FilterControlWidth="80%" SortExpression="TransType" UniqueName="TransType">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbTransType" MaxLength="10" runat="server" Width="150px"
                                                    OnClientKeyPressing="AccumAdj_OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                    SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("TransType").CurrentFilterValue %>'
                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="TitleIndexChanged"
                                                    ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" runat="server" Value="All" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Opening Balance" Value="O" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Refer to Claims Line" Value="S" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Manual Adjustment" Value="A" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbClaimAllocationCodes" runat="server">
                                                    <script type="text/javascript">
                                                        function TitleIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() != "All")
                                                                tableView.filter("TransType", args.get_item().get_value(), "EqualTo");
                                                            else
                                                                tableView.filter("TransType", args.get_item().get_value(), "NoFilter");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <InsertItemTemplate>
                                                <telerik:RadComboBox ID="rcbTransType" Width="150px" runat="server" TabIndex="21"
                                                    OnClientKeyPressing="AccumAdj_OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="Opening Balance" Value="O" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Refer to Claims Line" Value="S" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Manual Adjustment" Value="A" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblTransType" SkinID="NoBold" runat="server" Text='<%# IIf(Eval("TransType")="O","Opening Balance",IIf(Eval("TransType")="S","Refer to Claims Line","Manual Adjustment")) %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="160px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="160px" HorizontalAlign="left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="TransAmt" FilterControlAltText="Filter TransAmt column"
                                            AutoPostBackOnFilter="true" HeaderText="Trans Amt" DataType="System.String" FilterControlWidth="80%"
                                            SortExpression="TransAmt" UniqueName="TransAmt">
                                            <InsertItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbTransAmt" MaxLength="9" runat="server" NumberFormat-DecimalDigits="2"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right"
                                                    TabIndex="22" Width="130px">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvTransAmt" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvTransAmt" runat="server" ControlToValidate="rntbTransAmt"
                                                    ErrorMessage="Please enter Trans Amt" ForeColor="Red" ValidationGroup="valAccTranscations"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblTransAmt" SkinID="NoBold" runat="server" Text='<%# String.Format("{0:n2}",Eval("TransAmt")) %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="TransUnit" FilterControlAltText="Filter TransUnit column"
                                            AutoPostBackOnFilter="true" HeaderText="Trans Unit" DataType="System.String"
                                            FilterControlWidth="80%" SortExpression="TransUnit" UniqueName="TransUnit">
                                            <InsertItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbTransUnit" runat="server" TabIndex="23" MaxLength="4"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-DecimalDigits="0" EnabledStyle-HorizontalAlign="Right"
                                                    Width="130px">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblrfvTransUnit" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvTransUnit" runat="server" ControlToValidate="rntbTransUnit"
                                                    ErrorMessage="Please enter Trans Unit" ForeColor="Red" ValidationGroup="valAccTranscations"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="rtbTransUnit" SkinID="NoBold" runat="server" Text='<%# Eval("TransUnit") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="reason" FilterControlAltText="Filter reason column"
                                            AutoPostBackOnFilter="true" HeaderText="Reason" DataType="System.String" FilterControlWidth="80%"
                                            SortExpression="reason" UniqueName="reason">
                                            <InsertItemTemplate>
                                                <telerik:RadTextBox ID="rtbReason" runat="server" TabIndex="24" MaxLength="60" Width="280px"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblrfvReason" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvTReason" runat="server" ControlToValidate="rtbReason"
                                                    ErrorMessage="Please enter Reason" ForeColor="Red" ValidationGroup="valAccTranscations"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblReason" SkinID="NoBold" runat="server" Text='<%# Eval("reason") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="300px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="300px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="OpenBalanceIndiv" FilterControlAltText="Filter OpenBalanceIndiv column"
                                            AutoPostBackOnFilter="true" HeaderText="Open Balance Indiv" DataType="System.String"
                                            FilterControlWidth="80%" SortExpression="OpenBalanceIndiv" UniqueName="OpenBalanceIndiv">
                                            <InsertItemTemplate>
                                                <asp:Label ID="lblOpenBalanceIndiv" SkinID="NoBold" runat="server" Text="0.00"></asp:Label></InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblOpenBalanceIndiv" SkinID="NoBold" runat="server" Text='<%# String.Format("{0:n2}",Eval("OpenBalanceIndiv")) %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="OpenBalanceFamily" FilterControlAltText="Filter OpenBalanceFamily column"
                                            AutoPostBackOnFilter="true" HeaderText="Open Balance Family" DataType="System.String"
                                            FilterControlWidth="80%" SortExpression="OpenBalanceFamily" UniqueName="OpenBalanceFamily">
                                            <InsertItemTemplate>
                                                <asp:Label ID="lblOpenBalanceFamily" SkinID="NoBold" runat="server" Text="0.00"></asp:Label>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblOpenBalanceFamily" SkinID="NoBold" runat="server" Text='<%# String.Format("{0:n2}",Eval("OpenBalanceFamily")) %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="grp" FilterControlAltText="Filter grp column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Group" SortExpression="grp"
                                            UniqueName="grp">
                                            <ItemTemplate>
                                                <asp:Label ID="lblGrp" runat="server" SkinID="NoBold" Text='<%# Eval("grp") %>'>  ></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="100px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="plan" FilterControlAltText="Filter plan column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Plan" SortExpression="plan"
                                            UniqueName="plan">
                                            <ItemTemplate>
                                                <asp:Label ID="lblplan" runat="server" SkinID="NoBold" Text='<%# Eval("plan") %>'>  ></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="100px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="benefitCode" FilterControlAltText="Filter benefitCode column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Benefit Code"
                                            SortExpression="benefitCode" UniqueName="benefitCode">
                                            <ItemTemplate>
                                                <asp:Label ID="lblBenefitCode" runat="server" SkinID="NoBold" Text='<%# Eval("benefitCode") %>'>  ></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="100px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="claimRef" FilterControlAltText="Filter claimRef column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Claim Ref" SortExpression="claimRef"
                                            UniqueName="claimRef">
                                            <ItemTemplate>
                                                <asp:Label ID="lblclaimRef" runat="server" SkinID="NoBold" Text='<%# Eval("claimRef") %>'>  ></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="120px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="DosFrom" FilterControlAltText="Filter DosFrom column"
                                            DataType="System.DateTime" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                            HeaderText="DOS From" SortExpression="DosFrom" UniqueName="DosFrom">
                                            <ItemTemplate>
                                                <asp:Label ID="lblDosFrom" runat="server" SkinID="NoBold" Text='<%# Eval("DosFrom", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="100px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="DosTo" FilterControlAltText="Filter DosTo column"
                                            DataType="System.DateTime" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                            HeaderText="DOS To" SortExpression="DosTo" UniqueName="DosTo">
                                            <ItemTemplate>
                                                <asp:Label ID="lblDosTo" runat="server" SkinID="NoBold" Text='<%# Eval("DosTo", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="100px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ProcCode" FilterControlAltText="Filter ProcCode column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Proc Code" SortExpression="ProcCode"
                                            UniqueName="ProcCode">
                                            <ItemTemplate>
                                                <asp:Label ID="lblProcCode" runat="server" SkinID="NoBold" Text='<%# Eval("ProcCode") %>'>  ></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="100px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ProviderName" FilterControlAltText="Filter ProviderName column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Provider Name"
                                            SortExpression="ProviderName" UniqueName="ProviderName">
                                            <ItemTemplate>
                                                <asp:Label ID="lblProviderName" runat="server" SkinID="NoBold" Text='<%# Eval("ProviderName") %>'>  ></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="200px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="InsuredSSN" FilterControlAltText="Filter InsuredSSN column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Insured SSN"
                                            SortExpression="InsuredSSN" UniqueName="InsuredSSN">
                                            <ItemTemplate>
                                                <asp:Label ID="lblInsuredSSN" runat="server" SkinID="NoBold" Text='<%# Eval("InsuredSSN") %>'>  ></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="100px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Member_Id" FilterControlAltText="Filter Member_Id column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Member ID"
                                            SortExpression="Member_Id" UniqueName="Member_Id">
                                            <ItemTemplate>
                                                <asp:Label ID="lblMemberId" runat="server" SkinID="NoBold" Text='<%# Eval("Member_Id") %>'>  ></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="100px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="InsuredName" FilterControlAltText="Filter InsuredName column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Insured Name"
                                            SortExpression="InsuredName" UniqueName="InsuredName">
                                            <ItemTemplate>
                                                <asp:Label ID="lblInsuredName" runat="server" SkinID="NoBold" Text='<%# Eval("InsuredName") %>'>  ></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="200px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="NoOfMembers" FilterControlAltText="Filter NoOfMembers column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="No. of Members"
                                            SortExpression="NoOfMembers" UniqueName="NoOfMembers">
                                            <ItemTemplate>
                                                <asp:Label ID="lblNoOfMembers" runat="server" SkinID="NoBold" Text='<%# Eval("NoOfMembers") %>'>  ></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="150px" />
                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="IndivMaxAmt" FilterControlAltText="Filter IndivMaxAmt column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Indiv Max Amt"
                                            SortExpression="IndivMaxAmt" UniqueName="IndivMaxAmt">
                                            <ItemTemplate>
                                                <asp:Label ID="lblIndivMaxAmt" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("IndivMaxAmt")) %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="100px" />
                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="FamilyMaxAmt" FilterControlAltText="Filter FamilyMaxAmt column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Family Max Amt"
                                            SortExpression="FamilyMaxAmt" UniqueName="FamilyMaxAmt">
                                            <ItemTemplate>
                                                <asp:Label ID="lblFamilyMaxAmt" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("FamilyMaxAmt")) %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="200px" />
                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="200px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="IndivMaxUnit" FilterControlAltText="Filter IndivMaxUnit column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Indiv Max Unit"
                                            SortExpression="IndivMaxUnit" UniqueName="IndivMaxUnit">
                                            <ItemTemplate>
                                                <asp:Label ID="lblIndivMaxUnit" runat="server" SkinID="NoBold" Text='<%# Eval("IndivMaxUnit") %>'>  ></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="100px" />
                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="FamilyMaxUnit" FilterControlAltText="Filter FamilyMaxUnit column"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Family Max Unit"
                                            SortExpression="FamilyMaxUnit" UniqueName="FamilyMaxUnit">
                                            <ItemTemplate>
                                                <asp:Label ID="lblFamilyMaxUnit" runat="server" SkinID="NoBold" Text='<%# Eval("FamilyMaxUnit") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="150px" />
                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="lastUpdatedBy" FilterControlAltText="Filter lastUpdatedBy column"
                                            AutoPostBackOnFilter="true" HeaderText="Last Updated By" DataType="System.String"
                                            FilterControlWidth="70%" SortExpression="lastUpdatedBy" UniqueName="lastUpdatedBy">
                                            <ItemTemplate>
                                                <asp:Label ID="lbllastUpdatedBy" SkinID="NoBold" runat="server" Text='<%# Eval("lastUpdatedBy") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="lastUpdateDate" FilterControlAltText="Filter lastUpdateDate column"
                                            AutoPostBackOnFilter="true" HeaderText="Last Update Date" FilterControlWidth="70%"
                                            DataType="System.DateTime" SortExpression="lastUpdateDate" UniqueName="lastUpdateDate">
                                            <ItemTemplate>
                                                <asp:Label ID="lbllastUpdateDate" SkinID="NoBold" runat="server" Text='<%# Eval("lastUpdateDate", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="createdBy" FilterControlAltText="Filter createdBy column"
                                            AutoPostBackOnFilter="true" HeaderText="Created By" DataType="System.String"
                                            FilterControlWidth="70%" SortExpression="createdBy" UniqueName="createdBy">
                                            <ItemTemplate>
                                                <asp:Label ID="lblcreatedBy" SkinID="NoBold" runat="server" Text='<%# Eval("createdBy") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="createdDate" FilterControlAltText="Filter createdDate column"
                                            AutoPostBackOnFilter="true" HeaderText="Creation Date" FilterControlWidth="70%"
                                            DataType="System.DateTime" SortExpression="createdDate" UniqueName="createdDate">
                                            <ItemTemplate>
                                                <asp:Label ID="lblcreatedDate" SkinID="NoBold" runat="server" Text='<%# Eval("createdDate", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="active" FilterControlAltText="Filter active column"
                                            AutoPostBackOnFilter="true" HeaderText="Active?" SortExpression="active" UniqueName="active"
                                            FilterControlWidth="60%" DataType="System.String">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbActive" Width="100%" runat="server" MarkFirstMatch="true"
                                                    OnClientKeyPressing="AccumAdj_OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("active").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbActive_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbActive" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbActive_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("active", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("active", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <InsertItemTemplate>
                                                <asp:CheckBox ID="cbactive" runat="server" Enabled="false" Checked="true" />
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbactive" runat="server" Checked='<%# IIF(Eval("active")="Y","True","False") %>'
                                                    Enabled="False" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" Wrap="False"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" HorizontalAlign="Center" Width="80px" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="TimeStamp" FilterControlAltText="Filter TimeStamp column"
                                            HeaderText="Time Stamp" FilterControlWidth="70%" DataType="System.DateTime" SortExpression="TimeStamp"
                                            UniqueName="TimeStamp">
                                            <InsertItemTemplate>
                                                <asp:Label ID="lblTimeStamp" SkinID="NoBold" runat="server"></asp:Label>
                                            </InsertItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblTimeStamp" SkinID="NoBold" runat="server" Text='<%# Eval("TimeStamp", "{0:MM-dd-yyyy hh:mm:ss tt}")%>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Wrap="False" Font-Bold="True" Width="150px" HorizontalAlign="Center"
                                                VerticalAlign="Top" />
                                            <ItemStyle Wrap="False" Width="150px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsAccTranscations" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT
	                                                        at.acc_trn_id
	                                                        , at.transaction_type		TransType
	                                                        , at.transaction_amount		TransAmt
	                                                        , at.transaction_unit		TransUnit
	                                                        , at.reason		        	reason
	                                                        , at.open_balance_indiv		OpenBalanceIndiv
	                                                        , at.open_balance_family	OpenBalanceFamily
	                                                        , at.last_updated_by		lastUpdatedBy
	                                                        , TRUNC(at.last_update_date)		lastupdateDate 
	                                                        , at.created_by			    createdBy
	                                                        , TRUNC(at.creation_date)			createdDate 
	                                                        , at.active		        	active
	                                                        , at.time_stamp		    	TimeStamp 
	                                                        , cd.dos_from		    	DosFrom
	                                                        , cd.dos_to		        	DosTo
	                                                        , cd.entered_prc_code		ProcCode
	                                                        , pp.name || NVL2(pp.first_name, ', ' || pp.first_name, NULL)	ProviderName 
	                                                        , ch.claim_ref			    claimRef 
	                                                        , p.pty_num		        	InsuredSSN
                                                            , p.member_id               Member_Id
	                                                        , p.name || NVL2(p.first_name, ', ' || p.first_name, NULL)		InsuredName 
	                                                        , bc.ben_code			    benefitCode
	                                                        , pa.no_of_family_members	NoOfMembers
	                                                        , pa.individual_amt			IndivMaxAmt
	                                                        , pa.family_amt			    FamilyMaxAmt
	                                                        , pa.individual_unit		IndivMaxUnit
	                                                        , pa.family_unit			FamilyMaxUnit
	                                                        , pln.pln_num			    plan
	                                                        , grp.grp_num			    grp
                                                        FROM
	                                                        accrual_transactions		    at    
	                                                        LEFT JOIN 
	                                                            (
	                                                                claim_details	cd	
	                                                                JOIN parties	p	ON (p.pty_id = cd.insured_pty_id) 
	                                                                JOIN claim_hdrs ch	ON (ch.clm_hdr_id = cd.clm_hdr_id)
                                                                    JOIN parties	pp	ON (pp.pty_id = ch.provider_pty_id) 
	                                                            ) ON (cd.clm_det_id = at.clm_det_id)   
	                                                        LEFT JOIN 
	                                                            (
	                                                                plan_benefit_codes	pbc	
	                                                                JOIN benefit_codes	bc	ON (bc.ben_id = pbc.ben_id)
	                                                            ) ON (pbc.pln_ben_id = at.pln_ben_id)   
	                                                        LEFT JOIN plan_accumulators pa	ON (pa.pln_acc_id = at.pln_acc_id) 
	                                                        LEFT JOIN 
	                                                            (
	                                                                plan_participants   pp	
	                                                                JOIN plans			pln	ON (pln.pln_id = pp.pln_id) 
	                                                                JOIN groups			grp	ON (grp.grp_id = pln.grp_id) 
                                                                ) ON (pp.pln_prt_id = at.pln_prt_id)
                                                        WHERE 
	                                                        at.acc_buc_id = :P_ACC_BUC_ID
	                                                        AND at.process_flag = 'A'
                                                        ORDER BY 
	                                                        at.time_stamp DESC 
	                                                        , at.open_balance_indiv DESC">
                                <SelectParameters>
                                    <asp:ControlParameter ControlID="rgAccumBucket" Name="P_ACC_BUC_ID" PropertyName="SelectedValue"
                                        DefaultValue="0" DbType="Int32" />
                                </SelectParameters>
                            </asp:SqlDataSource>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <asp:HiddenField ID="hfRowSelect" runat="server" />
                <asp:HiddenField ID="hfAccumPtyID" runat="server" />
                <asp:Button ID="btnFind" runat="server" Style="display: none" />
            </td>
        </tr>
    </table>
    <div>
        <uc:ucClaimsAccumsearch ID="ucClaimsAccumsearch" runat="server" />
        <uc:ucSearchEmployee ID="ucSearchEmployee" runat="server"></uc:ucSearchEmployee>
    </div>
    </form>
</body>
</html>
