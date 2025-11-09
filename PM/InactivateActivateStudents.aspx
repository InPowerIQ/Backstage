<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InactivateActivateStudents.aspx.vb"
    Inherits="PM_InactivateActivateStudents" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmInactActivateStudents" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpInactActStudents" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramInactActStudents" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="divInactivateStudent">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="divInactivateStudent" LoadingPanelID="ralpInactActStudents" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblrwInactivate">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblrwInactivate" LoadingPanelID="ralpInactActStudents" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbInactActivateStudents" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                // Redirect to WelcomeScreen.aspx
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

                function rcbGrp_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbGrp_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    }
                }

                function rcbGrp_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    }
                }

                function rgInactActivateStu_OnGridCreated(sender, args) {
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

                    var scrollarea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    var otherCtrlHt = 200;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    if (decideHt > dataHeight) {
                        scrollarea.style.height = dataHeight + 0 + "px";
                    }
                    else {
                        scrollarea.style.height = decideHt + "px";
                    }
                    if ($find("<%= rgInactActivateStu.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollarea.scrollTop = $find("<%= rgInactActivateStu.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rbInactivate_OnClientClicking(sender, args) {
                    if ($find("rgInactActivateStu").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select atleast one Banner file");
                        args.set_cancel(true);
                    }
                }

                function rbActivate_OnClientClicking(sender, args) {
                    if ($find("rgInactActivateStu").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select atleast one Banner file");
                        args.set_cancel(true);
                    }
                    else if (confirm("This operation is not reversible. Are you sure you want to continue ?") == true) {

                    }
                    else {
                        args.set_cancel(true);
                    }
                }

                function rbCopyCancel_OnClientClicked(sender, args) {
                    $find("<%= rdpInactivateDate.ClientID %>").set_selectedDate("");
                    $find("<%= rwInactivationDate.ClientID %>").close();
                }

                function rwInactivationDate_OnClientClose(sender, args) {
                    $find("<%= rdpInactivateDate.ClientID %>").set_selectedDate("");
                }

                function rbCopyOK_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valDetails")) {
                        args.set_cancel(true);
                    }
                    else if (confirm("This operation is not reversible. Are you sure you want to continue ?") == true) {

                    }
                    else {
                        args.set_cancel(true);
                    }
                }                

            </script>
        </telerik:RadScriptBlock>
        <div id="divInactivateStudent" runat="server">
            <table id="tblInActivate" runat="server" width="100%">
                <tr>
                    <td>
                        <table id="tblGroups" runat="server">
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblGrp" runat="server" Text="Group : "></asp:Label>
                                </td>
                                <td valign="top" style="width: 200px">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblname" runat="server" Text="Name :"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td align="center" width="800px">
                                    <asp:Label ID="lbl" runat="server" Text="Inactivate/Activate Students will apply only to Non Athletic Students"
                                        ForeColor="Red"></asp:Label>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgInactActivateStu" runat="server" AutoGenerateColumns="false"
                            AllowMultiRowSelection="true" Width="90%" DataSourceID="sdsDetails">
                            <ClientSettings ClientEvents-OnGridCreated="rgInactActivateStu_OnGridCreated">
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" DataSourceID="sdsDetails" DataKeyNames="stu_bch_id,file_name">
                                <NoRecordsTemplate>
                                    <div style="text-align: center">
                                        There are No Records to display
                                    </div>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridClientSelectColumn UniqueName="SelectColumn">
                                        <HeaderStyle Width="5%" HorizontalAlign="Center" VerticalAlign="Top" />
                                        <ItemStyle Width="5%" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridBoundColumn HeaderText="Batch Date" UniqueName="bch_date" DataField="bch_date">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="File Name" UniqueName="file_name" DataField="file_name">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Description" UniqueName="description" DataField="description">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Status" UniqueName="status" DataField="status">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:SqlDataSource ID="sdsDetails" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT
	                                    stu_bch_id
	                                    , description
	                                    , file_name
	                                    , status
                                        , TO_CHAR(stu_bch_date,'mm-dd-yyyy')  bch_date	                                    
                                    FROM
	                                    student_batches
                                    WHERE
	                                    grp_id = :P_GRP_ID
                                        AND file_error_exists_flag = 'N'
                                        AND status = 'COMPLETED'
                                    ORDER BY
                                        stu_bch_date desc">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="hfGrpID" DbType="Int32" Name="P_GRP_ID" PropertyName="Value"
                                    DefaultValue="0" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                    </td>
                </tr>
                <tr>
                    <td>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfGrpID" runat="server" />
                    </td>
                    <td>
                        <telerik:RadWindow ID="rwInactivationDate" runat="server" Modal="true" VisibleStatusbar="false"
                            KeepInScreenBounds="true" Behaviors="Move, Close" Width="400px" Height="125px"
                            OnClientClose="rwInactivationDate_OnClientClose">
                            <ContentTemplate>
                                <table id="tblrwInactivate" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td valign="top" width="110px">
                                                        <asp:Label ID="lblInactivateDate" runat="server" Text="Inactivation Date "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpInactivateDate" runat="server" Width="100px" MaxDate="01-01-3000"
                                                            MinDate="01-01-1800">
                                                            <DateInput ID="diDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblrfvDedEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvInactDate" runat="server" ControlToValidate="rdpInactivateDate"
                                                            ErrorMessage="Please select Inactivation Date" Display="Dynamic" ForeColor="Red"
                                                            ValidationGroup="valDetails"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="center" valign="top">
                                            <table>
                                                <tr>
                                                    <td align="center" valign="top">
                                                        <telerik:RadButton ID="rbCopyOK" runat="server" Text="Ok" ValidationGroup="valDetails"
                                                            OnClientClicking="rbCopyOK_OnClientClicking" ToolTip="Ok" TabIndex="2">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td>
                                                        <telerik:RadButton ID="rbCopyCancel" runat="server" Text="Cancel" OnClientClicked="rbCopyCancel_OnClientClicked"
                                                            AutoPostBack="false" ToolTip="Cancel" TabIndex="3">
                                                        </telerik:RadButton>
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
            </table>
            <table id="tblActivate" runat="server" width="80%">
                <tr>
                    <td align="center">
                        <telerik:RadButton ID="rbInactivate" runat="server" Text="Inactivate Students" AutoPostBack="true"
                            ToolTip="Inactivate Students" OnClientClicking="rbInactivate_OnClientClicking">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbActivate" runat="server" Text="Activate Students" AutoPostBack="true"
                            ToolTip="Activate Students" OnClientClicking="rbActivate_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
    </div>
    </form>
</body>
</html>
