<%@ Page Title="" Language="VB" AutoEventWireup="false" CodeFile="MovePayrollEmployee.aspx.vb" Inherits="Enroll_MovePayrollEmployee" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
    <head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style>
        #rfvFromLocation{
            padding-left: 166px;
        }

         #rfvFromPayrollLocation{
            padding-left: 166px;
        }

        #rfvTargetLocation{
             padding-left: 205px !important;
        }
    </style>
</head>
<body>
    <form id="fmActivityLogs" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmActivityLogs" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpActivityLogs" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbActivityLogs" runat="server">
                <script type="text/javascript">

                    function pageLoad() {
                        ValidatorEnable(document.getElementById("<%= rfvFromLocation.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvTargetLocation.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvFromPayrollLocation.ClientID %>"), false);
                    }

                    function rcbEmpGroup_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["grpUniversity"] = "N";
                        args.get_context()["Corporate"] = "N";
                    }

                    function rcbEmpGroup_OnClientItemsRequested(sender, args) {

                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                                var item = sender.findItemByValue(sender.get_value());
                                if (item != null) {
                                    // item.set_selected(true);                               
                                    item.select();
                                }
                                sender.commitChanges();
                            }
                            else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                    sender.get_items().clear();
                                    sender.hideDropDown();
                                    if (alertFlag == "YES") {
                                        alertFlag = "NO";
                                        alert("Problem in getting Groups. Please contact administrator");
                                        return false;
                                    }
                                }
                            }
                        }
                    }


                    function rcbEmpGroup_OnClientSelectedIndexChanging(sender, args) {
                        if (args.get_item().get_attributes().getAttribute("grpnum") != undefined)
                            args.get_item().set_text(args.get_item().get_attributes().getAttribute("grpnum"));
                    }

                    function rcbEmpGroup_OnClientSelectedIndexChanged(sender, eventArgs) {
                        if (sender.get_selectedItem() != null) {
                            document.getElementById("<%= hfGrpInsGroupName.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("name");

                            document.getElementById("<%= rtbGrpName.ClientID %>").value = document.getElementById("<%= hfGrpInsGroupName.ClientID %>").value;
                            document.getElementById("<%= hfGrpInsGrpId.ClientID %>").value = sender.get_selectedItem().get_value();
                            var repLocation = document.getElementById("<%= hfGrpInsGrpId.ClientID %>").value;
                            if (repLocation != "") {
                                PageMethods.GetPayReportingLocationFrom(repLocation, GetPayReportingLocationFromSuccess);
                                PageMethods.GetPayReportingLocation(repLocation, GetPayReportingLocationSuccess);
                                PageMethods.GetPayReportingpayrollLocation(repLocation, GetPayReportingpayrollLocationSuccess);

                            }

                        }
                    }

                    function rcbEmpGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find(sender.get_id().replace("rcbGroup", "rtbGrpName")).set_value("");
                            document.getElementById("<%= hfGrpInsGrpId.ClientID %>").value = "";
                        <%--$find("<%= rcbBenClass.ClientID %>").clearSelection();
                        $find("<%= rcbBenClass.ClientID %>").get_items().clear();
                        document.getElementById("<%= hfBenClassIDUpd.ClientID %>").value = "";--%>
                        }
                    }


                    function EnrollOnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rddtTargetLocation_OnClientEntryAdding(sender, args) {
                        ValidatorEnable(document.getElementById("<%= rfvTargetLocation.ClientID %>"), false);
                        var tree = $find("<%=rddtTargetLocation.ClientID %>");
                        var selectedNode = tree._manager._checkedNodes[0].get_value();
                        document.getElementById('<%=hfPayReportingLocation.ClientID %>').value = selectedNode;
                        PageMethods.ShowLocationEmpcount(selectedNode, ShowTreeLocEmpcountSuccess);
                        if (args.get_node()._children._array.length > 0) {
                            args.set_cancel(true);
                        }
                        else {
                            sender.get_entries().clear();
                            sender.closeDropDown();
                        }
                    }
                    function rddtFromLocation_OnClientEntryAdding(sender, args) {
                        var tree = $find("<%=rddtFromPayrollLocation.ClientID%>");
                        tree.get_entries().clear();

                        ValidatorEnable(document.getElementById("<%= rfvFromLocation.ClientID %>"), false);
                        
                        var tree = $find("<%=rddtFromLocation.ClientID %>");
                        var selectedNode = tree._manager._checkedNodes[0].get_value();
                        document.getElementById('<%=hfPayReportingLocationFrom.ClientID %>').value = selectedNode;
                        PageMethods.ShowLocationEmpcount(selectedNode, ShowTreeLocEmpcountFromSuccess);
                        sender.get_entries().clear();
                        sender.closeDropDown();
                    }


                    function rddtFromPayrollLocation_OnClientEntryAdding(sender, args) {
                   /*     debugger;*/
                        var tree = $find("<%=rddtFromLocation.ClientID%>");
                        tree.get_entries().clear();
                        ValidatorEnable(document.getElementById("<%= rfvFromPayrollLocation.ClientID %>"), false);
                        var tree = $find("<%=rddtFromPayrollLocation.ClientID %>");
                        var selectedNode = tree._manager._checkedNodes[0].get_value();
                        document.getElementById('<%=hfPayReportingLocationFrom.ClientID %>').value = selectedNode;
                        PageMethods.ShowLocationEmpcount(selectedNode, ShowTreeLocEmpcountFromSuccess);
                        sender.get_entries().clear();
                        sender.closeDropDown();
                      /*  $("#rddtFromPayrollLocation").css("display", "visible");*/
                    }

                    function rddtTargetLocation_OnClientDropDownOpened(sender, args) {
                        setInterval(function () {
                            $("[id$='rddtTargetLocation_EmbeddedTree']").find(".rtPlus").closest("li").find(".rtChk:first").css("display", "none");
                            $("[id$='rddtTargetLocation_EmbeddedTree']").find('.rtMinus').closest('li').find('.rtChk:first').css('display', 'none');
                        }, 200);
                    }
                   

                    function GetPayReportingLocationFromSuccess(result) {

                        var tree = $find('<%= rddtFromLocation.ClientID %>').get_embeddedTree();
                        tree.get_nodes().clear();

                        var nodes = result;
                        if (nodes.length == 1) {
                            var node = new Telerik.Web.UI.RadTreeNode();
                            node.set_defaultMessage(nodes.description);
                            node.set_value(nodes.rep_loc_id);
                        }
                        else
                        {
                            for (var i = 0; i < nodes.length; i++) {

                                var node = new Telerik.Web.UI.RadTreeNode();
                                node.set_text(nodes[i].description);
                                node.set_value(nodes[i].rep_loc_id);

                                if (nodes[i].parent_rep_loc_id) {
                                    var parent = tree.findNodeByValue(nodes[i].parent_rep_loc_id);
                                    parent.get_nodes().add(node);
                                    parent.expand(); //any node with 1+ children will get expanded
                                } else {
                                    tree.get_nodes().add(node);
                                }
                            }
                            var allNodes = tree.get_allNodes();
                            for (var i = 0; i < allNodes.length; i++)
                            {
                                if (allNodes[i].get_value() == document.getElementById("<%= hfPayReportingLocationFrom.ClientID %>").value)
                                {
                                    allNodes[i].check();
                                    var selectedNode = allNodes[i].get_value();
                                    PageMethods.ShowLocationEmpcount(selectedNode, ShowTreeLocEmpcountFromSuccess);
                                }
                            }
                        }
                    }

                    function GetPayReportingpayrollLocationSuccess(result) {

                  

                        var tree = $find('<%= rddtFromPayrollLocation.ClientID %>').get_embeddedTree();
                        tree.get_nodes().clear();

                        var nodes = result;
                        if (nodes.length == 1) {
                            var node = new Telerik.Web.UI.RadTreeNode();
                            node.set_defaultMessage(nodes.description);
                            node.set_value(nodes.rep_loc_id);
                        }

                        else
                        {
                            for (var i = 0; i < nodes.length; i++)
                            {

                                var node = new Telerik.Web.UI.RadTreeNode();
                                node.set_text(nodes[i].description);
                                node.set_value(nodes[i].rep_loc_id);

                                if (nodes[i].parent_rep_loc_id) {
                                    var parent = tree.findNodeByValue(nodes[i].parent_rep_loc_id);
                                    parent.get_nodes().add(node);
                                    parent.expand(); //any node with 1+ children will get expanded
                                } else {
                                    tree.get_nodes().add(node);
                                }
                            }
                            var allNodes = tree.get_allNodes();
                            for (var i = 0; i < allNodes.length; i++) {
                                if (allNodes[i].get_value() == document.getElementById("<%= hfPayReportingLocationFrom.ClientID %>").value) {
                                    allNodes[i].check();
                                    var selectedNode = allNodes[i].get_value();
                                    PageMethods.ShowLocationEmpcount(selectedNode, ShowTreeLocEmpcountFromSuccess);
                                }
                            }
                        }


                    }

                    function GetPayReportingLocationSuccess(result) {
                        var tree = $find('<%= rddtTargetLocation.ClientID %>').get_embeddedTree();
                        tree.get_nodes().clear();

                        var nodes = result;
                        if (nodes.length == 1) {
                            var node = new Telerik.Web.UI.RadTreeNode();
                            node.set_defaultMessage(nodes.description);
                            node.set_value(nodes.rep_loc_id);
                        }
                        else {
                            for (var i = 0; i < nodes.length; i++) {

                                var node = new Telerik.Web.UI.RadTreeNode();
                                node.set_text(nodes[i].description);
                                node.set_value(nodes[i].rep_loc_id);

                                if (nodes[i].parent_rep_loc_id) {
                                    var parent = tree.findNodeByValue(nodes[i].parent_rep_loc_id);
                                    parent.get_nodes().add(node);
                                    parent.expand(); //any node with 1+ children will get expanded
                                } else {
                                    tree.get_nodes().add(node);
                                }
                            }
                            var allNodes = tree.get_allNodes();
                            for (var i = 0; i < allNodes.length; i++) {
                                if (allNodes[i].get_value() == document.getElementById("<%= hfPayReportingLocation.ClientID %>").value) {
                                    allNodes[i].check();
                                    var selectedNode = allNodes[i].get_value();
                                    PageMethods.ShowLocationEmpcount(selectedNode, ShowTreeLocEmpcountSuccess);
                                }
                            }
                        }
                    }

                 


                    <%--function ShowLocationEmpcountSuccess(result) {
                        result = result.split("|");
                        if (result[0] == "SUCCESS") {
                            document.getElementById('<%=lblFromCountVal.ClientID %>').innerHTML = result[1];
                        }

                    }--%>

                    function ShowTreeLocEmpcountSuccess(result) {

                      
                        result = result.split("|");
                        if (result[0] == "SUCCESS") {
                            document.getElementById('<%=lblTargetLocCountVal.ClientID %>').innerHTML = result[1];
                        }
                    }

                    function ShowTreeLocEmpcountFromSuccess(result) {

                     /*   debugger;*/

                        result = result.split("|");
                        if (result[0] == "SUCCESS") {
                            document.getElementById('<%=lblFromCountVal.ClientID %>').innerHTML = result[1];
                        }
                    }

                    function rbCancel_OnClientClicked(sender, args) {
                        if (confirm("Are you sure you want to Cancel?")) {
                             document.getElementById('<%=lblFromCountVal.ClientID %>').innerHTML = "0";
                            document.getElementById('<%=lblTargetLocCountVal.ClientID %>').innerHTML = "0";

                            var tree = $find("<%=rddtFromLocation.ClientID%>");
                            tree.get_entries().clear();

                            var tree = $find("<%=rddtFromPayrollLocation.ClientID%>");
                            tree.get_entries().clear();

                            tree = $find("<%=rddtTargetLocation.ClientID%>");
                            tree.get_entries().clear();


                            var rddtFromLocation = $find('<%= rddtFromLocation.ClientID %>').get_embeddedTree();
                            var nodes = rddtFromLocation.get_allNodes();
                            for (var i = 0; i < nodes.length; i++)
                            {
                            nodes[i].set_checked(false);
                            }
                            var rddtTargetLocation = $find('<%= rddtTargetLocation.ClientID %>').get_embeddedTree();
                            var nodes = rddtTargetLocation.get_allNodes();
                            for (var i = 0; i < nodes.length; i++) {
                            nodes[i].set_checked(false);
                            }
                            document.getElementById('<%=hfPayReportingLocationFrom.ClientID %>').value = "";
                            document.getElementById('<%=hfPayReportingLocation.ClientID %>').value = "";
                         <%--   document.getElementById('<%=hfpayreportingpayrolllocation.ClientID %>').value = "";--%>

                        }
                        
                    }

                    function rbUpdate_OnClientClicked(sender, args)
                    {
                        
                 
                     <%--  ValidatorEnable(document.getElementById("<%= rfvFromLocation.ClientID %>"), true);--%>
                        ValidatorEnable(document.getElementById("<%= rfvTargetLocation.ClientID %>"), true);
                     <%--  ValidatorEnable(document.getElementById("<%= rfvFromPayrollLocation.ClientID %>"), true);--%>
                        if (!Page_ClientValidate("vgEmployment"))
                        {
                            args.set_cancel(true);
                            return false;
                        }



                       
                        
                        if  (document.getElementById('<%=hfPayReportingLocationFrom.ClientID %>').value != "" || document.getElementById('<%=hfpayreportingpayrolllocation.ClientID %>').value != "")
                        {
                                
                                var TreeFrom = document.getElementById("<%= hfPayReportingLocationFrom.ClientID %>").value;
                                var TreeTo = document.getElementById('<%=hfPayReportingLocation.ClientID %>').value;
                               <%-- var TreePayrollLocation = document.getElementById("<%= hfpayreportingpayrolllocation.ClientID %>").value;--%>
                                if (TreeFrom != "" && TreeTo != "")
                                {
                                    if (TreeFrom != TreeTo)
                                    {
                                        if (confirm("Are you sure you want to Update Location?"))
                                        {
                                        var grpID = document.getElementById("<%= hfGrpInsGrpId.ClientID %>").value;
                                            PageMethods.MngPayreportingLocation(grpID, TreeFrom, TreeTo, MngPayreportingLocationSuccess);
                                        }
                                    }
                                    else
                                    {
                                     alert("From Location and Target Location cannot be the same. Please select different locations.");
                                    }
                                }
                                
                            }                        else
                        {
                                alert("Please select the Group Num,From Benefit Location or From Payroll Location and Target Location.")
                            }
                        
                           
                    }

                    function MngPayreportingLocationSuccess(result) {
                        if (result == "SUCCESS") {
                            alert("Updated Successfully..!");
                            var repLocation = document.getElementById("<%= hfGrpInsGrpId.ClientID %>").value;
                            //PageMethods.GetPayReportingLocation(repLocation, GetPayReportingLocationSuccess);
                            //PageMethods.GetPayReportingLocationFrom(repLocation, GetPayReportingLocationFromSuccess);
                            if (repLocation != "") {
                                PageMethods.GetPayReportingLocation(repLocation, GetPayReportingLocationSuccess);
                                PageMethods.GetPayReportingLocationFrom(repLocation, GetPayReportingLocationFromSuccess);

                                PageMethods.GetPayReportingpayrollLocation(repLocation, GetPayReportingpayrollLocationSuccess);
                                <%--var tree = $find("<%=rddtFromLocation.ClientID %>");
                                var selectedNode = tree._manager._checkedNodes[0].get_value();
                                document.getElementById('<%=hfPayReportingLocationFrom.ClientID %>').value = selectedNode;
                                PageMethods.ShowLocationEmpcount(selectedNode, ShowTreeLocEmpcountFromSuccess);
                                var tree = $find("<%=rddtTargetLocation.ClientID %>");
                                var selectedNode = tree._manager._checkedNodes[0].get_value();
                                document.getElementById('<%=hfPayReportingLocation.ClientID %>').value = selectedNode;
                                PageMethods.ShowLocationEmpcount(selectedNode, ShowTreeLocEmpcountSuccess);--%>
                            }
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

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                            args.set_cancel(true);
                        }
                    }

                </script>
            </telerik:RadScriptBlock>
        </div>
        <div style="border: 1px solid;">
            <table style="width: 25%; padding-left: 8px;">
                <tr>
                    <td valign="top" style="width: 150px;">
                        <asp:Label ID="lblGroupNum" runat="server" Text="Group Num :" Width="80px"></asp:Label>
                    </td>
                    <td valign="top" style="width: 150px;">
                        <telerik:RadComboBox ID="rcbGroup" runat="server" Filter="StartsWith" Width="150px"
                            DropDownWidth="400px" EnableLoadOnDemand="true" MarkFirstMatch="true" HighlightTemplatedItems="true"
                            OnClientItemsRequesting="rcbEmpGroup_OnClientItemsRequesting" OnClientItemsRequested="rcbEmpGroup_OnClientItemsRequested"
                            TabIndex="701" OnClientKeyPressing="EnrollOnClientKeyPressing" OnClientSelectedIndexChanged="rcbEmpGroup_OnClientSelectedIndexChanged"
                            OnClientSelectedIndexChanging="rcbEmpGroup_OnClientSelectedIndexChanging" OnClientDropDownClosed="rcbEmpGroup_OnClientDropDownClosed"
                            ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                            <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                            </WebServiceSettings>
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td style="width: 130px;">
                                            <asp:Label ID="lblHdrGrpNum" runat="server" Text="Group Num"></asp:Label>
                                        </td>
                                        <td style="width: 500px;">
                                            <asp:Label ID="lblHdrGrpName" runat="server" Text="Name"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                                                            <table >
                                                                         <tr>
                                                            <td align="left" style="width: 80px;">
                                                               #= Text #
                                                            </td> 
                                                            <td align="left" >
                                                                #= Attributes.name #     
                                                            </td>
                                                        </tr>
                                                    </table>
                            </ClientItemTemplate>
                        </telerik:RadComboBox>

                        <br />
                        <asp:RequiredFieldValidator ID="rfvGroupName" runat="server" ControlToValidate="rcbGroup"
                            InitialValue="" ErrorMessage="Please Select Group" ForeColor="Red" Display="Dynamic"
                            ValidationGroup="vgEmployment"></asp:RequiredFieldValidator>
                        <asp:HiddenField ID="hfGrpIDUpd" runat="server" />
                        <asp:HiddenField ID="hfGrpInsGroupName" runat="server" />
                    </td>
                    <td valign="top" width="43px" style="padding-left: 19px;">
                        <asp:Label ID="lblGrpName" runat="server" Text="Name :" Width="50px"></asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                        </telerik:RadTextBox>

                    </td>
                    <td valign="top">
                        <asp:Label ID="lblMandGrp" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    </td>
                </tr>
            </table>
            <table style="margin-top: -5px;">
                <tr>
                    <td style="padding-left: 10px; padding-top: 15px;" valign="top">
                        <asp:Label ID="lblfromLocCount" runat="server" Text="From Location Emp Count :" Width="160px"></asp:Label>
                        <asp:Label ID="lblFromCountVal" runat="server" Text="0" Width="50px"></asp:Label>


                    </td>
                    <td style="padding-left: 50px; padding-top: 15px;" valign="top">
                        <asp:Label ID="lblTargetLocCount" runat="server" Text="Target Payroll Location Count:" Width="200px"></asp:Label>
                        <asp:Label ID="lblTargetLocCountVal" runat="server" Text="0" Width="50px"> </asp:Label>

                    </td>
                </tr>

                <tr>
                    <td style="padding-left: 10px; padding-top: 15px;" valign="top">
                        <asp:Label ID="lblFromLoc" runat="server" Text="From  Benefit Location :" Width="160px"></asp:Label>
                        <telerik:RadDropDownTree ID="rddtFromLocation" runat="server" DataFieldID="rep_loc_id" Width="390px"
                            DataFieldParentID="parent_rep_loc_id"
                            DataTextField="rep_loc_code" DataValueField="rep_loc_id" TextMode="FullPath"
                            ExpandNodeOnSingleClick="true" CheckBoxes="SingleCheck" DropDownSettings-Width="50%" 
                            OnClientEntryAdding="rddtFromLocation_OnClientEntryAdding">
                        </telerik:RadDropDownTree>
                        <asp:Label ID="lblManFromLocation" runat="server" Text="*" ForeColor="Red"></asp:Label>
                         <br />

                        <asp:RequiredFieldValidator ID="rfvFromLocation" runat="server" ControlToValidate="rddtFromLocation"
                            InitialValue="" ErrorMessage="Please Select Benefit Location" ForeColor="Red" Display="Dynamic"
                            ValidationGroup="vgEmployment"></asp:RequiredFieldValidator>
                        
                        <asp:HiddenField ID="hfGrpInsGrpId" runat="server" />
                        <asp:HiddenField ID="hfPayReportingLocation" runat="server" />
                        <asp:HiddenField ID="hfPayReportingLocationFrom" runat="server" />
                           <asp:HiddenField ID="hfpayreportingpayrolllocation" runat="server" />
                      <%--  <asp:HiddenField ID="hfFromLoc" runat="server" />--%>

                    </td>
                    <td style="padding-left: 50px; padding-top: 15px;" valign="top">
                        <asp:Label ID="lblTargetLocation" runat="server" Text="Target Location :" Width="200px"></asp:Label>
                        <telerik:RadDropDownTree ID="rddtTargetLocation" runat="server" DataFieldID="rep_loc_id" Width="390px"
                            DataFieldParentID="parent_rep_loc_id"
                            DataTextField="rep_loc_code" DataValueField="rep_loc_id" TextMode="FullPath"
                            ExpandNodeOnSingleClick="true" CheckBoxes="SingleCheck" DropDownSettings-Width="50%" 
                            OnClientEntryAdding="rddtTargetLocation_OnClientEntryAdding" OnNodeDataBound="rddtTargetLocation_NodeDataBound" 
                            OnClientDropDownOpened="rddtTargetLocation_OnClientDropDownOpened">
                        </telerik:RadDropDownTree>
                        <asp:Label ID="lblManTargetLocation" runat="server" ForeColor="Red" Style="vertical-align: middle"
                            Text="*" Width="9px"></asp:Label>
                         <br />
                         <asp:RequiredFieldValidator ID="rfvTargetLocation" runat="server" ControlToValidate="rddtTargetLocation"
                            InitialValue="" ErrorMessage="Please Select Target Location" ForeColor="Red" Display="Dynamic" Style="padding-left:165px;"
                            ValidationGroup="vgEmployment"></asp:RequiredFieldValidator>

                    </td>
                </tr>

                  <td style="padding-left: 10px; padding-top: 15px;" valign="top">
                        <asp:Label ID="lblFromPayrollLoc" runat="server" Text="From  Payroll Location :" Width="160px"></asp:Label>
                        <telerik:RadDropDownTree ID="rddtFromPayrollLocation" runat="server" DataFieldID="rep_loc_id" Width="390px"
                            DataFieldParentID="parent_rep_loc_id"
                            DataTextField="rep_loc_code" DataValueField="rep_loc_id" TextMode="FullPath"
                            ExpandNodeOnSingleClick="true" CheckBoxes="SingleCheck" DropDownSettings-Width="50%" 
                            OnClientEntryAdding="rddtFromPayrollLocation_OnClientEntryAdding" >
                        </telerik:RadDropDownTree>
                        <asp:Label ID="lblManFromPayrollLocation" runat="server" Text="*" ForeColor="Red"></asp:Label>
                         <br />

                        <asp:RequiredFieldValidator ID="rfvFromPayrollLocation" runat="server" ControlToValidate="rddtFromPayrollLocation"
                            InitialValue="" ErrorMessage="Please Select Payroll Location" ForeColor="Red" Display="Dynamic"
                            ValidationGroup="vgEmployment"></asp:RequiredFieldValidator>
                        
                  
                    </td>

                <tr align="center">
                    <td valign="top" colspan="2" style="padding-left: 6px; padding-top: 20px;">
                        <telerik:RadButton ID="rbUpdate" runat="server" Text="Update" Width="100px" ValidationGroup="vgEmployment" OnClientClicked="rbUpdate_OnClientClicked" AutoPostBack="false">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" Width="100px" OnClientClicked="rbCancel_OnClientClicked" AutoPostBack="false">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>

