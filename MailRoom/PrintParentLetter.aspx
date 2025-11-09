<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PrintParentLetter.aspx.vb"
    Inherits="MailRoom_PrintParentLetter" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPrint" runat="server">
    <telerik:RadScriptManager ID="rsmPrintParent" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPrintparent" runat="server" Width="83%">
    </telerik:RadAjaxLoadingPanel>
    <div>
        <telerik:RadScriptBlock ID="rsbPrintParent" runat="server">
            <script language="javascript" type="text/javascript">

                var AllowRowSelect = "Y";
                var command;

                function pageLoad() {   
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        $telerik.findControl(document, "rdpDate").set_selectedDate(retDate);
                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });
                    BindrgPrintParent();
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

                function rgPrintParent_OnGridCreated(sender, args) {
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

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHt = browserWinHeight - 180;
                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                }

                function imgRefresh_OnClientClick(sender, args) {
                    $telerik.findElement($find("<%= rgPrintParent.ClientID %>").get_element(), "SelSelectCheckBox").checked = false;
                    BindrgPrintParent();
                    return false;
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

                function rgPrintParent_OnRowDataBound(sender, args) {
                    var masterTableView = sender.get_masterTableView();
                    if ($telerik.findElement($find("<%= rgPrintParent.ClientID %>").get_element(), "SelSelectCheckBox").checked) {
                        masterTableView.selectItem(args.get_item().get_element());
                    }
                }

                function BindrgPrintParent() {
                    $find("<%= ralpPrintparent.ClientID %>").show("<%= tblPrintParent.ClientID %>");
                    var masterTableView = $find("<%= rgPrintParent.ClientID %>").get_masterTableView();
                    if (masterTableView != null) {
                        PageMethods.GetPrintParent(masterTableView.get_sortExpressions().toString(), GetPrintParentSuccess, GetPrintParentFailure);
                    }
                    return false;
                }

                function GetPrintParentSuccess(GetPrintParent) {
                    var rgPrintParent = $find("<%= rgPrintParent.ClientID %>").get_masterTableView();

                    if (GetPrintParent.length > 0) {
                        if (GetPrintParent[0].ErrMsg == "SUCCESS") {
                            rgPrintParent.set_virtualItemCount(GetPrintParent[0].LetterRowCount);
                            rgPrintParent.set_dataSource(GetPrintParent);
                            $telerik.findElement($find("<%= rgPrintParent.ClientID %>").get_element(), "SelSelectCheckBox").checked = true;
                            rgPrintParent.dataBind();
                            rgPrintParent_OnGridCreated($find("<%= rgPrintParent.ClientID %>"), '');
                        }
                        else {
                            $find('<%= ralpPrintparent.ClientID %>').hide('<%= tblPrintParent.ClientID %>');
                            alert(GetPrintParent[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyrgPrintParent();
                    }
                    $find('<%= ralpPrintparent.ClientID %>').hide('<%= tblPrintParent.ClientID %>');
                }

                function GetPrintParentFailure(GetPrintParent) {
                    $find('<%= ralpPrintparent.ClientID %>').hide('<%= tblPrintParent.ClientID %>');
                    alert(GetPrintParent.get_message());
                }

                function BindEmptyrgPrintParent() {
                    var rgPrintParent = $find("<%= rgPrintParent.ClientID %>").get_masterTableView();
                    rgPrintParent.clearSelectedItems();
                    rgPrintParent.set_virtualItemCount(0);
                    rgPrintParent.set_dataSource(new Array());
                    rgPrintParent.dataBind();
                    rgPrintParent_OnGridCreated($find("<%= rgPrintParent.ClientID %>"), '');
                }


                function rgPrintParent_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort") {
                       
                        BindrgPrintParent();
                    }

                    return false;
                }


                function rbPrint_OnClientClicking(sender, args) {
                    if ($find("<%= rtbBatch.ClientID %>").get_value() == "") {
                        alert("Please enter the Description");                        
                        return false;
                    }
                    else if ($find("<%= rgPrintParent.ClientID  %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select atleast one record");
                        return false;
                    }
                    else {
                        $find("<%= ralpPrintparent.ClientID %>").show("<%= tblPrintParent.ClientID %>");
                        var ParGuarId = "";
                        var SelectCount = $find("<%= rgPrintParent.ClientID  %>").get_masterTableView().get_selectedItems().length;
                        if (SelectCount > 0) {
                            for (var Item = 0; Item < SelectCount; Item++) {
                                if (ParGuarId == "") {
                                    ParGuarId = $find("<%= rgPrintParent.ClientID  %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("par_guar_id");
                                }
                                else {
                                    ParGuarId = ParGuarId + "," + $find("<%= rgPrintParent.ClientID  %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("par_guar_id");
                                }
                            }
                         }

                        PageMethods.PrintLetters(ParGuarId, $find("<%= rtbBatch.ClientID %>").get_value(), PrintLettersSuccess, PrintLettersFailure);
                    }
                }

                function PrintLettersSuccess(result) {
                    if (result == "SUCCESS") {
                        GenerateReport();
                    }
                    else if (result.split("|")[0] == "ERROR") {
                        $find("<%= ralpPrintparent.ClientID %>").hide("<%= tblPrintParent.ClientID %>");
                        alert(result.split("|")[1]);
                    }
                    $find("<%= rtbBatch.ClientID %>").set_value("");
                    BindrgPrintParent();
                }


                function PrintLettersFailure(result) {
                    $find("<%= ralpPrintparent.ClientID %>").hide("<%= tblPrintParent.ClientID %>");
                    alert(result.get_message());
                }


                function GenerateReport() {
                    var par_guar_id_str = "";
                    var rgPrintParent = $find("<%=rgPrintParent.ClientID %>").get_masterTableView();

                    var index;
                    for (index = 0; index < rgPrintParent.get_selectedItems().length; index++) {
                        if (par_guar_id_str == "") {
                            par_guar_id_str = rgPrintParent.get_selectedItems()[index].getDataKeyValue("par_guar_id");
                        }
                        else {
                            par_guar_id_str = par_guar_id_str + "," + rgPrintParent.get_selectedItems()[index].getDataKeyValue("par_guar_id");
                        }
                    }

                    var ParamList = "+P_PAR_GUAR_ID=" + par_guar_id_str;
                    PageMethods.RunPrintLetter(ParamList, RunReportSuccess, RunReportFailure);
                    return false;
                }


                function rbPreview_OnClientClicking(sender) {
                    if ($find("<%= rgPrintParent.ClientID  %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select atleast one record");
                        return false;
                    }
                    else {
                        $find("<%= ralpPrintparent.ClientID %>").show("<%= tblPrintParent.ClientID %>");
                        var par_guar_id_str = "";
                        var rgPrintParent = $find("<%=rgPrintParent.ClientID %>").get_masterTableView();

                        var index;
                        for (index = 0; index < rgPrintParent.get_selectedItems().length; index++) {
                            if (par_guar_id_str == "") {
                                par_guar_id_str = rgPrintParent.get_selectedItems()[index].getDataKeyValue("par_guar_id");
                            }
                            else {
                                par_guar_id_str = par_guar_id_str + "," + rgPrintParent.get_selectedItems()[index].getDataKeyValue("par_guar_id");
                            }
                        }

                        var ParamList = "+P_PAR_GUAR_ID=" + par_guar_id_str;
                        PageMethods.RunPrintLetter(ParamList, RunReportSuccess, RunReportFailure);
                    }
                }


                function RunReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[0]);
                    }
                    $find("<%= ralpPrintparent.ClientID %>").hide("<%= tblPrintParent.ClientID %>");
                }


                function RunReportFailure(retVal) {
                    $find("<%= ralpPrintparent.ClientID %>").hide("<%= tblPrintParent.ClientID %>");
                    alert(retVal.get_message());
                } 

                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblBatch" runat="server" width="28%">
            <tr>
                <td>
                    <asp:Label ID="lblBatchDesc" runat="server" Text="Description:" Width="70px">
                    </asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbBatch" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                        onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
                <td>
                    <asp:Label ID="lblReqBatch" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
                <td style="white-space: nowrap; padding-left: 20px">
                    <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date:" Width="65px">
                    </asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                        DateInput-TabIndex="2" DateInput-DisplayDateFormat="MM-dd-yyyy" Width="100px"
                        Enabled="false">
                        <DateInput ID="diBatchDate" runat="server" DateFormat="MM-dd-yyyy" ReadOnly="true"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
        </table>
        <table id="tblPrintParent" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPrintParent" runat="server" AllowSorting="true" AutoGenerateColumns="false"
                        Width="100%" AllowMultiRowSelection="true">
                        <ClientSettings EnablePostBackOnRowClick="false">
                            <ClientEvents OnGridCreated="rgPrintParent_OnGridCreated" OnCommand="rgPrintParent_OnCommand"
                                OnRowDataBound="rgPrintParent_OnRowDataBound" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center"
                            ClientDataKeyNames="par_guar_id" CommandItemDisplay="Top" Width="100%" AllowMultiColumnSorting="true"
                            HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true">
                            <CommandItemSettings ShowAddNewRecordButton="false" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td align="right" style="white-space: nowrap;" width="20px">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.
                                </center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn UniqueName="Sel">
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="75px" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="75px" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="Group Num" DataField="GroupNum" UniqueName="GroupNum"
                                    SortExpression="GroupNum" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false">
                                    <HeaderStyle Width="175px" />
                                    <ItemStyle Width="175px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Group Name" DataField="GroupName" UniqueName="GroupName"
                                    SortExpression="GroupName" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false">
                                    <HeaderStyle Width="300px" />
                                    <ItemStyle Width="300px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Last Name" DataField="ParentLastName" SortExpression="ParentLastName"
                                    UniqueName="ParentLastName" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false">
                                    <HeaderStyle Width="170px" />
                                    <ItemStyle Width="170px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="First Name" DataField="ParentFirstName" SortExpression="ParentFirstName"
                                    UniqueName="ParentFirstName" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false">
                                    <HeaderStyle Width="170px" />
                                    <ItemStyle Width="170px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Status" DataField="PrintStatus" HeaderStyle-Font-Bold="true"
                                    SortExpression="PrintStatus" UniqueName="PrintStatus" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Wrap="false">
                                    <HeaderStyle Width="100px" />
                                    <ItemStyle Width="100px" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td align="center" colspan="6">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ToolTip="Print" Width="70px"
                        Font-Bold="true" OnClientClicking="rbPrint_OnClientClicking" AutoPostBack="false">
                    </telerik:RadButton>
                    &nbsp;
                    <telerik:RadButton ID="rbPreview" runat="server" Text="Preview" ToolTip="Preview" AutoPostBack="false"
                        Width="70px" Font-Bold="true" OnClientClicking="rbPreview_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <table id="tblReport" runat="server" width="100%">
            <tr>
                <td>
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
