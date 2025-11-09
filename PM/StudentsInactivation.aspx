<%@ Page Language="VB" AutoEventWireup="false" CodeFile="StudentsInactivation.aspx.vb"
    Inherits="PM_StudentsInactivation" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPMStudentInactivation" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPMStntInactive" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramstuinactive" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPMStudentsActivatin">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPMStudentsActivatin" LoadingPanelID="ralpPMStntInactive" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rbupdate">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPMStudentsActivatin" LoadingPanelID="ralpPMStntInactive" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPMGroupLists" runat="server">
            <script type="text/javascript" language="javascript">
                function rcbGrp_SelectedIndexChanged(sender, args) {
                    var rtbName = $find("<%= rtbName.ClientID %>");
                    var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                    rtbName.set_value(grpname);
                    document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                }

                function DropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                        var rcbbatches = $find("<%= rcbbatches.ClientID %>");
                        rcbbatches.clearSelection();
                        $find("<%= rcbbatches.ClientID %>").AutoPostBack = false;
                        $find("<%= rtbdate.ClientID %>").set_value("");
                        $find("<%= rtbdesc.ClientID %>").set_value("");
                        var lblcount = document.getElementById("<%= lblcount.ClientID %>");
                        lblcount.innerHTML = "";
                        var inactivedate = $find("<%= rdptermdate.ClientID %>");
                        inactivedate.clear();
                        var rgclass = $find("<%= rgclassification.ClientID %>").get_masterTableView();
                        rgclass.rebind();
                    }
                }


                function rcbbatches_OnClientSelectedIndexChanged(sender, args) {
                    var setdate = sender.get_selectedItem().get_attributes().getAttribute("BatchDate");
                    $find(sender.get_id().replace("rcbbatches", "rtbdate")).set_value(setdate);
                    var rtbdesc = sender.get_selectedItem().get_attributes().getAttribute("Description");
                    $find(sender.get_id().replace("rcbbatches", "rtbdesc")).set_value(rtbdesc);
                    document.getElementById("<%= hfbatchID.ClientID %>").value = sender.get_selectedItem().get_value();
                    var batchid = document.getElementById("<%= hfbatchID.ClientID %>").value


                    var setdate = sender.get_selectedItem().get_attributes().getAttribute("termdate");
                    $find(sender.get_id().replace("rcbbatches", "rdptermdate")).set_selectedDate(new Date(setdate));
                    var SelectDate = new Date(setdate);
                    var CurrentDate = new Date(SelectDate.getFullYear(), SelectDate.getMonth(), SelectDate.getDate())
                    document.getElementById("<%= hfBatchDate.ClientID%>").value = CurrentDate.format("MM-dd-yyyy")
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rcbbatches_OnClientDropDownOpening(sender, args) {
                    var rcbGroup = $find(sender.get_id().replace("rcbbatches", "ucGroupForGrid1_rcbGroup"));
                    document.getElementById("<%= hfGroupId.ClientID %>").value = rcbGroup.get_value();

                }

                function rcbbatches_OnClientDropDownOpened(sender, args) {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a group")
                    }
                }

                function rcbbatches_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["grpid"] = document.getElementById("<%= hfGroupId.ClientID %>").value
                }
                function rgClassification_OnGridCreated(sender, args) {
                    var scrollarea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (350 > dataHeight) {
                        scrollarea.style.height = dataHeight + 0 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }

                    if ($find("rgclassification").get_masterTableView().get_selectedItems().length > 0) {
                        scrollarea.scrollTop = $find("rgclassification").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgClassification_OnGridCreated($find("<%= rgclassification.ClientID %>"), ' ');
                }

                function rbupdate_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= lblcount.ClientID%>").innerHTML == "0") {
                        alert("Students are not available.So,cannot Inactivate the students");
                        args.set_cancel(true);
                    }
                    else {
                        if (!confirm("This operation going to termination " + document.getElementById("lblcount").innerHTML + " students, it cannot be reverted. Do you want to Continue?"))
                            args.set_cancel(true);
                        else
                            args.set_cancel(false);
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
                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPMStudentsActivatin" runat="server" cellpadding="5" width="100%">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblGrpNum" runat="server" Text="Group : "></asp:Label>
                </td>
                <td valign="top" style="width: 15%;">
                    <UC:ucGroupForGrid ID="ucGroupForGrid1" runat="server" />
                </td>
                <td valign="top">
                    <asp:Label ID="lblname" runat="server" Text="Name :"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="290px" ClientEvents-OnKeyPress="RestrictEnterKey"
                        onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblbatches" runat="server" Text="Batch ID :"></asp:Label>
                </td>
                <td valign="top" style="width: 15%; padding-left: 5px;">
                    <telerik:RadComboBox ID="rcbbatches" runat="server" SkinID="NoBold" AutoPostBack="true"
                        TabIndex="2" EnableLoadOnDemand="true" Width="150px" OnClientSelectedIndexChanged="rcbbatches_OnClientSelectedIndexChanged"
                        OnClientItemsRequesting="rcbbatches_OnClientItemsRequesting" HighlightTemplatedItems="true"
                        OnClientDropDownOpening="rcbbatches_OnClientDropDownOpening" Filter="StartsWith"
                        OnClientDropDownOpened="rcbbatches_OnClientDropDownOpened" EmptyMessage="Select"
                        DropDownWidth="650px" MarkFirstMatch="true">
                        <WebServiceSettings Method="GetBatches" Path="StudentsInactivation.aspx">
                        </WebServiceSettings>
                        <HeaderTemplate>
                            <table width="650px">
                                <tr>
                                    <td align="center" style="width: 50px;">
                                        <asp:Label ID="lblbatchid" runat="server" Text="BatchId"></asp:Label>
                                    </td>
                                    <td align="center" style="width: 200px;">
                                        <asp:Label ID="lbldesc" runat="server" Text="BatchDate"></asp:Label>
                                    </td>
                                    <td align="center" style="width: 300px;">
                                        <asp:Label ID="lblbatchdate" runat="server" Text="Description"></asp:Label>
                                    </td>
                                    <td style="visibility: hidden; width: 100px;">
                                        <asp:Label ID="lbldate" runat="server" Text="termdate"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                            <table>
                                <tr>
                                    <td align="center" style="width: 50px;">
                                        #= Text #
                                    </td>
                                    <td align="center" style="width: 200px;">
                                     #= Attributes.BatchDate #
                                    </td>
                                    <td align="center" style="width: 300px;">
                                        #= Attributes.Description #
                                    </td>
                                    
                                     <td align="center" style="width: 100px; visibility: hidden ;">
                                        #= Attributes.termdate #
                                    </td>
                                </tr>
                            </table>
                        </ClientItemTemplate>
                    </telerik:RadComboBox>
                </td>
                <td valign="top" width="75px">
                    <asp:Label ID="lbldate" runat="server" Text="Batch Date :"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbdate" runat="server" Width="80px" ReadOnly="true" SkinID="NoBold"
                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top" width="80px">
                    <asp:Label ID="lbldesc" runat="server" Text="Description :"></asp:Label>
                </td>
                <td valign="top" colspan="4">
                    <telerik:RadTextBox ID="rtbdesc" runat="server" SkinID="NoBold" Width="573px" ReadOnly="true"
                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="5">
                    <table id="tblClass" width="40%" runat="server" style="table-layout: fixed" cellspacing="3">
                        <tr>
                            <td>
                                <asp:Label ID="lblinform" runat="server" Visible="false" Text="The following students will be inactivated based on the given batch."
                                    SkinID="NoBold"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgclassification" runat="server" Width="100%" DataSourceID="sdsClassification"
                                    AutoGenerateColumns="false">
                                    <ClientSettings ClientEvents-OnGridCreated="rgClassification_OnGridCreated">
                                        <Selecting AllowRowSelect="false" EnableDragToSelectRows="false" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <MasterTableView DataSourceID="sdsClassification" Width="100%" AutoGenerateColumns="false">
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                There are No Records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn HeaderText="Classification" UniqueName="classification"
                                                DataField="classification" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                HeaderStyle-Width="15%" ItemStyle-Width="15%" ItemStyle-HorizontalAlign="left">
                                                <ItemStyle Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Students Count" UniqueName="class_count" DataField="class_count"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="7%"
                                                ItemStyle-Width="7%" ItemStyle-HorizontalAlign="right">
                                                <ItemStyle Wrap="false" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsClassification" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
                                sc.description			classification
	                            , COUNT(*)				class_count
	                            , SUM(COUNT(*)) OVER () total_count
                            FROM
	                            students					 st
	                            JOIN group_insured			 gi	ON (gi.grp_id = st.grp_id AND gi.pty_id = st.pty_id)
	                            JOIN student_classifications sc ON (sc.stu_class_id = st.stu_class_id)
                            WHERE
	                            st.grp_id = :P_GRP_ID
	                            AND gi.termination_date IS NULL
	                            AND st.student_id NOT IN (SELECT student_id FROM student_interface si WHERE si.stu_bch_id = :P_STU_BATCH_ID) 
                            GROUP BY
	                            sc.description
	                            , sc.display_seq 
                            ORDER BY
	                            sc.display_seq">
                                    <SelectParameters>
                                        <asp:ControlParameter ControlID="hfGroupId" DbType="Int32" Name="P_GRP_ID" PropertyName="Value"
                                            DefaultValue="0" />
                                        <asp:ControlParameter ControlID="hfbatchID" DbType="Int32" Name="P_STU_BATCH_ID"
                                            DefaultValue="0" PropertyName="Value" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table cellspacing="4" width="80%" style="table-layout: fixed">
                                    <tr>
                                        <td valign="top" width="120px">
                                            <asp:Label ID="lblbtchcount" runat="server" Text="Inactivation Total :"></asp:Label>
                                        </td>
                                        <td width="150px" valign="top">
                                            <asp:Label ID="lblcount" runat="server" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td valign="top" width="100px">
                                            <asp:Label ID="lbltermdate" runat="server" Text="Inactive Date :"></asp:Label>
                                        </td>
                                        <td valign="top" width="200px">
                                            <telerik:RadDatePicker ID="rdptermdate" runat="server" MinDate="1800-01-01" Width="100px"
                                                MaxDate="3000-01-01">
                                                <DateInput ID="diInactDate" runat="server" TabIndex="3" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblrfInAcDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="4" style="padding-left: 155px">
                                            <telerik:RadButton ID="rbupdate" runat="server" Text="Inactivate" TabIndex="4" AutoPostBack="true"
                                                OnClientClicking="rbupdate_OnClientClicking" Width="90px" Style="text-align: center;">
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
                <td>
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                    <asp:HiddenField ID="hfbatchID" runat="server" />
                    <asp:Label ID="lblErrMsg" runat="server"></asp:Label>
                    <asp:HiddenField ID="hfBatchDate" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
