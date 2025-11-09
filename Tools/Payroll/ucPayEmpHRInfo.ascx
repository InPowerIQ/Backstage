<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayEmpHRInfo.ascx.vb"
    Inherits="Tools_Payroll_ucPayEmpHRInfo" %>
<%@ Register Src="~/Tools/Payroll/ucPayPartySearch.ascx" TagName="ucPayPartySearch"
    TagPrefix="UC" %>

<div>
    <telerik:RadScriptBlock ID="rsbEMPHRInfo" runat="server">
        <script type="text/javascript">

            var EducationSelIndex;
            var AllowEmpEducationSelect = "Y";

            function imgbtnSearch_OnClientClick(sender, args) {
                ucPayPartySearch()
                return false;
            }

            function ucPayPartySearchReturn(PtyID) {                
                document.getElementById("<%=hfPartyID.ClientID %>").value = PtyID;
                $find("<%=rgEmpHRInfo.ClientID %>").get_masterTableView().rebind();
            }

            function rcbEducationLevels_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById(sender.get_id().replace("rcbEducationLevels", "lblEduDesc")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblEducationDesc").innerHTML;
                }
            }

            function rcbEducationLevels_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById(sender.get_id().replace("rcbEducationLevels", "lblEduDesc")).innerHTML = "";
                }
            }

            function rgEmployment_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgEmployment.ClientID %>").GridDataDiv;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgEmployment.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "120px";
                    }
                }
                if ($find("<%= rgEmployment.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgEmployment.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }


            function EmpEducation_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgEducations.ClientID %>").GridDataDiv;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgEducations.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "120px";
                    }
                }
                if ($find("<%= rgEducations.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgEducations.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            function Employee_OnRowClick(sender, args) {
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    EducationSelIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                }
            }

            function Employee_OnRowSelecting(sender, args) {
                var rgEducations = $find("<%= rgEducations.ClientID%>");
                var rgSkills = $find("<%= rgSkills.ClientID%>");
                var rgEmpTrainings = $find("<%= rgEmpTrainings.ClientID%>");
                var rgEmpReviews = $find("<%= rgEmpReviews.ClientID%>");
                var rgProperties = $find("<%= rgProperties.ClientID%>");
                var rgEmpevents = $find("<%= rgEmpevents.ClientID%>");
                var rgTests = $find("<%= rgTests.ClientID%>");

                if (AllowEmpEducationSelect == "Y") {
                    if (rgEducations != null) {
                        if ((rgEducations.get_editItems().length > 0) || (rgEducations.get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel Education changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowEmpEducationSelect = "N";
                            sender.get_masterTableView().get_dataItems()[EducationSelIndex].set_selected(true);
                            AllowEmpEducationSelect = "Y";
                        }
                    }
                    if (rgSkills != null) {
                        if ((rgSkills.get_editItems().length > 0) || (rgSkills.get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel Skill changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowEmpEducationSelect = "N";
                            sender.get_masterTableView().get_dataItems()[EducationSelIndex].set_selected(true);
                            AllowEmpEducationSelect = "Y";
                        }
                    }

                    if (rgEmpTrainings != null) {
                        if ((rgEmpTrainings.get_editItems().length > 0) || (rgEmpTrainings.get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel Employee Training changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowEmpEducationSelect = "N";
                            sender.get_masterTableView().get_dataItems()[EducationSelIndex].set_selected(true);
                            AllowEmpEducationSelect = "Y";
                        }
                    }

                    if (rgEmpReviews != null) {
                        if ((rgEmpReviews.get_editItems().length > 0) || (rgEmpReviews.get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel Employee Review changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowEmpEducationSelect = "N";
                            sender.get_masterTableView().get_dataItems()[EducationSelIndex].set_selected(true);
                            AllowEmpEducationSelect = "Y";
                        }
                    }

                    if (rgProperties != null) {
                        if ((rgProperties.get_editItems().length > 0) || (rgProperties.get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel Properties changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowEmpEducationSelect = "N";
                            sender.get_masterTableView().get_dataItems()[EducationSelIndex].set_selected(true);
                            AllowEmpEducationSelect = "Y";
                        }
                    }

                    if (rgEmpevents != null) {
                        if ((rgEmpevents.get_editItems().length > 0) || (rgEmpevents.get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel Event changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowEmpEducationSelect = "N";
                            sender.get_masterTableView().get_dataItems()[EducationSelIndex].set_selected(true);
                            AllowEmpEducationSelect = "Y";
                        }
                    }

                    if (rgTests != null) {
                        if ((rgTests.get_editItems().length > 0) || (rgTests.get_masterTableView().get_insertItem() != null)) {
                            alert("Please save or cancel Test changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowEmpEducationSelect = "N";
                            sender.get_masterTableView().get_dataItems()[EducationSelIndex].set_selected(true);
                            AllowEmpEducationSelect = "Y";
                        }
                    }
                }
            }

            function EducationAdd_OnClientClick(sender, args) {
                var rgEmployment = $find("<%= rgEmployment.ClientID %>");
                var rgEmpInfo = $find("<%= rgEmpInfo.ClientID %>");
                var rgEmpHRInfo = $find("<%= rgEmpHRInfo.ClientID %>");

                if ((rgEmpInfo.get_masterTableView().get_selectedItems().length == 0) || (rgEmployment.get_masterTableView().get_selectedItems().length == 0) || (rgEmpHRInfo.get_masterTableView().get_selectedItems().length == 0)) {
                    alert("Insert of Emp Education must be in context of Emp Payroll Info.");
                    return false;
                }
            }


            function rcbSkillSets_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById(sender.get_id().replace("rcbSkillSets", "lblSkillDesc")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblInsItemSkillDesc").innerHTML;
                }

            }

            function rcbSkillRating_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById(sender.get_id().replace("rcbSkillRating", "lblSkillRateDesc")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblSkillRatingDesc").innerHTML;
                }
            }

            function skillAddButton_OnClientClick(sender, args) {
                var rgEmployment = $find("<%= rgEmployment.ClientID %>");
                var rgEmpInfo = $find("<%= rgEmpInfo.ClientID %>");
                var rgEmpHRInfo = $find("<%= rgEmpHRInfo.ClientID %>");

                if ((rgEmpInfo.get_masterTableView().get_selectedItems().length == 0) || (rgEmployment.get_masterTableView().get_selectedItems().length == 0) || (rgEmpHRInfo.get_masterTableView().get_selectedItems().length == 0)) {
                    alert("Insert of Emp Skills must be in context of Emp Payroll Info.");
                    return false;
                }
            }

            function rcbMandatoryTraining_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById(sender.get_id().replace("rcbMandatoryTraining", "lblManTraDesc")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblManFreq").innerHTML;
                    document.getElementById(sender.get_id().replace("rcbMandatoryTraining", "lblJobDescription")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblJobDescrip").innerHTML;
                }
            }

            function rcbMandatoryTraining_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById(sender.get_id().replace("rcbMandatoryTraining", "lblManTraDesc")).innerHTML = "";
                    document.getElementById(sender.get_id().replace("rcbMandatoryTraining", "lblJobDescription")).innerHTML = "";
                }
            }

            function TrainingAddButton_OnClientClick(sender, args) {
                var rgEmployment = $find("<%= rgEmployment.ClientID %>");
                var rgEmpInfo = $find("<%= rgEmpInfo.ClientID %>");
                var rgEmpHRInfo = $find("<%= rgEmpHRInfo.ClientID %>");

                if ((rgEmpInfo.get_masterTableView().get_selectedItems().length == 0) || (rgEmployment.get_masterTableView().get_selectedItems().length == 0) || (rgEmpHRInfo.get_masterTableView().get_selectedItems().length == 0)) {
                    alert("Insert of Emp Training must be in context of Emp Payroll Info.");
                    return false;
                }
            }

            function rgEmpTrainings_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgEmpTrainings.ClientID %>").GridDataDiv;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgEmpTrainings.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "120px";
                    }
                }
                if ($find("<%= rgEmpTrainings.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgEmpTrainings.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }


            function rgEducations_OnCommand(sender, args) {
                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("vgEducation")) {
                        args.set_cancel(true);
                    }
                }

                else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                    Page_BlockSubmit = false;
                }
            }

            function EmpTraining_OnCommand(sender, args) {
                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("vgEmpTraining")) {
                        args.set_cancel(true);
                    }
                }
                else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                    Page_BlockSubmit = false;
                }
            }


            function rgSkills_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgSkills.ClientID %>").GridDataDiv;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgSkills.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "120px";
                    }
                }
                if ($find("<%= rgSkills.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgSkills.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }


            function rgSkills_OnCommand(sender, args) {
                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("vgEmpSkills")) {
                        args.set_cancel(true);
                    }
                }

                else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                    Page_BlockSubmit = false;
                }
            }

            function rcbEmpRevInfo_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById(sender.get_id().replace("rcbEmpRevInfo", "lblEmpRevFreq")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblItemRevFreq").innerHTML;
                }
            }

            function rcbEmpRevRating_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById(sender.get_id().replace("rcbEmpRevRating", "lblEmpRevDesc")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblItemRevRateDesc").innerHTML;
                }
            }

            function rgEmpReviews_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgEmpReviews.ClientID %>").GridDataDiv;
                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgEmpReviews.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "120px";
                    }
                }
                if ($find("<%= rgEmpReviews.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgEmpReviews.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }


            function rgEmpReviews_OnCommand(sender, args) {
                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("vgEmpReviews")) {
                        args.set_cancel(true);
                    }
                }

                else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                    Page_BlockSubmit = false;
                }
            }

            function ReviewAddButton_OnClientClick(sender, args) {
                var rgEmployment = $find("<%= rgEmployment.ClientID %>");
                var rgEmpInfo = $find("<%= rgEmpInfo.ClientID %>");
                var rgEmpHRInfo = $find("<%= rgEmpHRInfo.ClientID %>");

                if ((rgEmpInfo.get_masterTableView().get_selectedItems().length == 0) || (rgEmployment.get_masterTableView().get_selectedItems().length == 0) || (rgEmpHRInfo.get_masterTableView().get_selectedItems().length == 0)) {
                    alert("Insert of Employee Review must be in context of Emp Payroll Info.");
                    return false;
                }
            }

            function rgProperties_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgProperties.ClientID %>").GridDataDiv;
                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgProperties.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "120px";
                    }
                }
                if ($find("<%= rgProperties.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgProperties.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }


            function rgProperties_OnCommand(sender, args) {
                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("vgProperties")) {
                        args.set_cancel(true);
                    }
                }

                else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                    Page_BlockSubmit = false;
                }
            }

            function PropertiesAddButton_OnClientClick(sender, args) {
                var rgEmployment = $find("<%= rgEmployment.ClientID %>");
                var rgEmpInfo = $find("<%= rgEmpInfo.ClientID %>");
                var rgEmpHRInfo = $find("<%= rgEmpHRInfo.ClientID %>");

                if ((rgEmpInfo.get_masterTableView().get_selectedItems().length == 0) || (rgEmployment.get_masterTableView().get_selectedItems().length == 0) || (rgEmpHRInfo.get_masterTableView().get_selectedItems().length == 0)) {
                    alert("Insert of Company Properties must be in context of Emp Payroll Info.");
                    return false;
                }
            }

            function EventsAddButton_OnClientClick(sender, args) {
                var rgEmpInfo = $find("<%= rgEmpInfo.ClientID %>");
                var rgEmployment = $find("<%= rgEmployment.ClientID %>");
                var rgEmpHRInfo = $find("<%= rgEmpHRInfo.ClientID %>");

                if ((rgEmpInfo.get_masterTableView().get_selectedItems().length == 0) || (rgEmployment.get_masterTableView().get_selectedItems().length == 0) || (rgEmpHRInfo.get_masterTableView().get_selectedItems().length == 0)) {
                    alert("Insert of Emp HR Events must be in context of Emp Payroll Info.");
                    return false;
                }
            }

            function rgEmpevents_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgEmpevents.ClientID %>").GridDataDiv;
                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgEmpevents.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "120px";
                    }
                }
                if ($find("<%= rgEmpevents.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgEmpevents.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }


            function rgEmpevents_OnCommand(sender, args) {
                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("vgEmpEvents")) {
                        args.set_cancel(true);
                    }
                }

                else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                    Page_BlockSubmit = false;
                }
            }

            function rgTests_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgTests.ClientID %>").GridDataDiv;
                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgTests.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "120px";
                    }
                }
                if ($find("<%= rgTests.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgTests.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }


            function rgTests_OnCommand(sender, args) {
                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("vgTestResults")) {
                        args.set_cancel(true);
                    }
                }

                else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                    Page_BlockSubmit = false;
                }
            }

            function TestAddButton_OnClientClick(sender, args) {
                var rgEmpInfo = $find("<%= rgEmpInfo.ClientID %>");
                var rgEmployment = $find("<%= rgEmployment.ClientID %>");
                var rgEmpHRInfo = $find("<%= rgEmpHRInfo.ClientID %>");

                if ((rgEmpInfo.get_masterTableView().get_selectedItems().length == 0) || (rgEmployment.get_masterTableView().get_selectedItems().length == 0) || (rgEmpHRInfo.get_masterTableView().get_selectedItems().length == 0)) {
                    alert("Insert of Emp Test Results must be in context of Emp Payroll Info.");
                    return false;
                }
            }

            function rgEmpInfo_OnCommand(sender, args) {
                var rgEmpInfo = $find(sender.get_id());
                var EmpPayInfoID = rgEmpInfo.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("EMP_PAY_INFO_ID");
            }

            function radCombobox_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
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

        </script>
    </telerik:RadScriptBlock>
    <table id="tblucEMPMain" runat="server" width="100%">
        <tr>
            <td>
                <table id="tblEmpHRInfo" runat="server" width="100%">
                    <tr>
                        <td>
                            <asp:ImageButton ID="imgbtnSearch" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                Width="22px" Height="22px" ToolTip="Find" OnClientClick="return imgbtnSearch_OnClientClick(this);" />
                        </td>
                        <td align="left">
                            <telerik:RadGrid ID="rgEmpHRInfo" runat="server" DataSourceID="edsPayParties" GroupPanelPosition="Top"
                                ResolvedRenderMode="Classic" Width="90%">
                                <ClientSettings EnablePostBackOnRowClick="true">
                                    <Selecting AllowRowSelect="true" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PTY_ID" DataSourceID="edsPayParties">
                                    <Columns>
                                        <telerik:GridBoundColumn DataField="PTY_ID" DataType="System.Int32" FilterControlAltText="Filter PTY_ID column"
                                            HeaderText="PTY_ID" ReadOnly="True" SortExpression="PTY_ID" UniqueName="PTY_ID"
                                            Visible="false">
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="5%" />
                                            <ItemStyle Font-Bold="true" HorizontalAlign="Center" Width="5%" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridTemplateColumn DataField="FID_SSN" FilterControlAltText="Filter FID_SSN column"
                                            HeaderText="SSN" SortExpression="FID_SSN" UniqueName="FID_SSN">
                                            <ItemTemplate>
                                                <asp:Label ID="lblSSN" runat="server" SkinID="NoBold" Text='<%# Eval("FID_SSN") %>'>
                                                </asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="10%" />
                                            <ItemStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Right" Width="10%" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="FIRST_NAME" FilterControlAltText="Filter FIRST_NAME column"
                                            HeaderText="First Name" SortExpression="FIRST_NAME" UniqueName="FIRST_NAME">
                                            <ItemTemplate>
                                                <asp:Label ID="lblFName" runat="server" Text='<%# Eval("FIRST_NAME") %>' SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="20%" />
                                            <ItemStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Left" Width="20%" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="MIDDLE_INITIAL" FilterControlAltText="Filter MIDDLE_INITIAL column"
                                            HeaderText="MI" SortExpression="MIDDLE_INITIAL" UniqueName="MIDDLE_INITIAL">
                                            <ItemTemplate>
                                                <asp:Label ID="lblMiddleInitial" runat="server" Text='<%# Eval("MIDDLE_INITIAL") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="10%" />
                                            <ItemStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Left" Width="10%" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                            HeaderText="Last Name" SortExpression="NAME" UniqueName="NAME">
                                            <ItemTemplate>
                                                <asp:Label ID="lblName" runat="server" Text='<%# Eval("NAME") %>' SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Left" Width="20%" />
                                            <ItemStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Left" Width="20%" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="SUFFIX" FilterControlAltText="Filter SUFFIX column"
                                            HeaderText="Suffix" SortExpression="SUFFIX" UniqueName="SUFFIX">
                                            <ItemTemplate>
                                                <asp:Label ID="lblSuffix" runat="server" Text='<%# Eval("SUFFIX") %>' SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="5%" />
                                            <ItemStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Left" Width="5%" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="GENDER" FilterControlAltText="Filter GENDER column"
                                            HeaderText="Gender" SortExpression="GENDER" UniqueName="GENDER">
                                            <ItemTemplate>
                                                <asp:Label ID="lblGender" runat="server" Text='<%# IIf (Eval("GENDER")="M","Male","Female") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="10%" />
                                            <ItemStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Left" Width="10%" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="BIRTH_DATE" DataType="System.DateTime" FilterControlAltText="Filter BIRTH_DATE column"
                                            HeaderText="DOB" SortExpression="BIRTH_DATE" UniqueName="BIRTH_DATE">
                                            <ItemTemplate>
                                                <asp:Label ID="lblDOB" runat="server" Text='<%# Eval("BIRTH_DATE", "{0:MM-dd-yyyy}") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="10%" />
                                            <ItemStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="10%" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="MARITAL_STATUS" FilterControlAltText="Filter MARITAL_STATUS column"
                                            HeaderText="Marital Status" SortExpression="MARITAL_STATUS" UniqueName="MARITAL_STATUS">
                                            <ItemTemplate>
                                                <asp:Label ID="lblMarStatus" runat="server" Text='<%# Eval("MARITAL_STATUS") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="10%" />
                                            <ItemStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="10%" />
                                        </telerik:GridTemplateColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:EntityDataSource ID="edsPayParties" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                EntitySetName="PARTIES" OrderBy="it.NAME,it.FIRST_NAME" Where="EXISTS (SELECT 1 FROM emp_payroll_info As epi JOIN group_insured As gi ON(gi.grp_ins_id = epi.grp_ins_id) WHERE gi.pty_id = it.PTY_ID) AND it.PTY_ID=@PTY_ID">
                                <WhereParameters>
                                    <asp:ControlParameter ControlID="hfPartyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                                </WhereParameters>
                            </asp:EntityDataSource>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="2">
                            <uc:ucPayPartySearch ID="PartySearch" runat="server" />
                            <asp:HiddenField ID="hfPartyID" runat="server" />
                        </td>
                    </tr>
                    <tr>
                        <td colspan="2">
                            <asp:Label ID="lblHdrEmployment" runat="server" Text="Employment"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="2">
                            <telerik:RadGrid ID="rgEmployment" runat="server" Width="80%" GroupPanelPosition="Top"
                                AllowSorting="true" ResolvedRenderMode="Classic" DataSourceID="edsEmployment"
                                AllowFilteringByColumn="false">
                                <ClientSettings EnablePostBackOnRowClick="true">
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    <ClientEvents OnGridCreated="rgEmployment_OnGridCreated" OnRowClick="Employee_OnRowClick"
                                        OnRowSelecting="Employee_OnRowSelecting" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="GRP_INS_ID" DataSourceID="edsEmployment"
                                    CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                    <CommandItemSettings RefreshText="" />
                                    <CommandItemTemplate>
                                        <table id="tblEmploymentcmdTemp" runat="server" width="100%">
                                            <tr>
                                                <td align="right" width="88%">
                                                    <asp:LinkButton ID="LnkEmploymentClearFilter" runat="server" Text="Clear Filter"
                                                        CommandName="ClearFilter"></asp:LinkButton>
                                                </td>
                                                <td align="right" style="width: 8%; white-space: nowrap">
                                                    <asp:LinkButton ID="LnkEmploymentShowFilter" runat="server" Text="Show Filter" CommandName="Show Filter"></asp:LinkButton>
                                                </td>
                                                <td align="right" width="2%" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridTemplateColumn DataField="GROUPS.GRP_NUM" FilterControlAltText="Filter GROUPS.GRP_NUM column"
                                            HeaderText="Group Num" SortExpression="GROUPS.GRP_NUM" UniqueName="GROUPS.GRP_NUM"
                                            FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                            <ItemTemplate>
                                                <asp:Label ID="lblGroupNum" runat="server" Text='<%# Eval("GROUPS.GRP_NUM") %>' SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                            <ItemStyle Font-Bold="True" HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="GROUPS.NAME" FilterControlAltText="Filter GROUPS.NAME column"
                                            HeaderText="Name" SortExpression="GROUPS.NAME" UniqueName="GROUPS.NAME" FilterControlWidth="80%"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                            <ItemTemplate>
                                                <asp:Label ID="lblName" runat="server" Text='<%# Eval("GROUPS.NAME") %>' SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                            <ItemStyle Font-Bold="True" HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="HIRE_DATE" DataType="System.DateTime" FilterControlAltText="Filter HIRE_DATE column"
                                            HeaderText="Hire Date" SortExpression="HIRE_DATE" UniqueName="HIRE_DATE" FilterControlWidth="80%"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                            <ItemTemplate>
                                                <asp:Label ID="lblEmpHireDate" runat="server" Text='<%# Eval("HIRE_DATE", "{0:MM-dd-yyyy}") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                            <ItemStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" FilterControlWidth="80%"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                            <ItemTemplate>
                                                <asp:Label ID="lblEmpTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'
                                                    SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                            <ItemStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                        </telerik:GridTemplateColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:EntityDataSource ID="edsEmployment" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                EntitySetName="GROUP_INSURED" Include="GROUPS, EMP_PAYROLL_INFO" OrderBy="
                                CASE WHEN ANYELEMENT(SELECT VALUE(r.EMPLOYEE_STATUS) FROM it.EMP_PAYROLL_INFO as r WHERE r.grp_ins_id = it.grp_ins_id AND r.EMPLOYEE_STATUS = 'ACTIVE') IS NOT NULL THEN
                                    1
                                ELSE
                                    2 
                                END,it.TERMINATION_DATE DESC, it.HIRE_DATE DESC, it.GROUPS.NAME">
                            </asp:EntityDataSource>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="2">
                            <telerik:RadGrid ID="rgEmpInfo" runat="server" Width="80%" DataSourceID="edsEmpInfo"
                                GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                <ClientSettings EnablePostBackOnRowClick="true">
                                    <Selecting AllowRowSelect="true" />
                                    <ClientEvents OnCommand="rgEmpInfo_OnCommand" OnRowClick="Employee_OnRowClick" OnRowSelecting="Employee_OnRowSelecting" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="EMP_PAY_INFO_ID,GRP_INS_ID,CLIENT_PAY_INFO_ID"
                                    DataSourceID="edsEmpInfo">
                                    <Columns>
                                        <telerik:GridBoundColumn DataField="EMP_PAY_INFO_ID" DataType="System.Int32" FilterControlAltText="Filter EMP_PAY_INFO_ID column"
                                            HeaderText="EMP_PAY_INFO_ID" ReadOnly="True" SortExpression="EMP_PAY_INFO_ID"
                                            UniqueName="EMP_PAY_INFO_ID" Visible="false">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" UniqueName="RepAttachmentColumn"
                                            AllowFiltering="false" Display="true">
                                            <ItemTemplate>
                                                <asp:ImageButton ID="imgEmpAttachment" runat="server" ToolTip="Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                    Width="18px" Height="18px" />
                                            </ItemTemplate>
                                            <HeaderStyle VerticalAlign="Top" Wrap="false" Width="5%"></HeaderStyle>
                                            <ItemStyle HorizontalAlign="Center" Wrap="false" Width="5%" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="JOB_TITLE" FilterControlAltText="Filter JOB_TITLE column"
                                            HeaderText="Job Title" SortExpression="JOB_TITLE" UniqueName="JOB_TITLE">
                                            <ItemTemplate>
                                                <asp:Label ID="lblJobTitle" runat="server" SkinID="NoBold" Text='<%# Eval("JOB_TITLE") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="PAY_TYPE" FilterControlAltText="Filter PAY_TYPE column"
                                            HeaderText="Pay Type" SortExpression="PAY_TYPE" UniqueName="PAY_TYPE">
                                            <ItemTemplate>
                                                <asp:Label ID="lblPayType" runat="server" SkinID="NoBold" Text='<%# Eval("PAY_TYPE") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="EMPLOYEE_STATUS" FilterControlAltText="Filter EMPLOYEE_STATUS column"
                                            HeaderText="Status" SortExpression="EMPLOYEE_STATUS" UniqueName="EMPLOYEE_STATUS">
                                            <ItemTemplate>
                                                <asp:Label ID="lblEmpStatus" runat="server" SkinID="NoBold" Text='<%# Eval("EMPLOYEE_STATUS") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                        </telerik:GridTemplateColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:EntityDataSource ID="edsEmpInfo" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                EntitySetName="EMP_PAYROLL_INFO">
                            </asp:EntityDataSource>
                        </td>
                    </tr>
                </table>
                <table id="tblEmpTabs" runat="server" width="100%">
                    <tr>
                        <td>
                            <telerik:RadTabStrip ID="rtsEmpHRInfo" runat="server" SelectedIndex="0" Width="100%"
                                Align="Left" MultiPageID="rmpEmpHRInfo" AutoPostBack="True">
                                <Tabs>
                                    <telerik:RadTab Text="Education" runat="server" PageViewID="rpvEducation" ToolTip="Education">
                                    </telerik:RadTab>
                                    <telerik:RadTab Text="Skills" runat="server" PageViewID="rpvSkills" ToolTip="Skills">
                                    </telerik:RadTab>
                                    <telerik:RadTab Text="Trainings" runat="server" PageViewID="rpvTrainings" ToolTip="Trainings">
                                    </telerik:RadTab>
                                    <telerik:RadTab Text="Reviews" runat="server" PageViewID="rpvReviews" ToolTip="Reviews">
                                    </telerik:RadTab>
                                    <telerik:RadTab Text="Properties" runat="server" PageViewID="rpvProperties" ToolTip="Properties">
                                    </telerik:RadTab>
                                    <telerik:RadTab Text="Events" runat="server" PageViewID="rpvEvents" ToolTip="Events">
                                    </telerik:RadTab>
                                    <telerik:RadTab Text="Tests" runat="server" PageViewID="rpvTests" ToolTip="Tests">
                                    </telerik:RadTab>
                                </Tabs>
                            </telerik:RadTabStrip>
                            <telerik:RadMultiPage ID="rmpEmpHRInfo" runat="server" Width="100%" SelectedIndex="0"
                                RenderSelectedPageOnly="true">
                                <telerik:RadPageView ID="rpvEducation" runat="server" Width="100%">
                                    <table id="tblEducation" runat="server" width="100%" style="table-layout: fixed">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgEducations" runat="server" Width="100%" GroupPanelPosition="Top"
                                                    ResolvedRender3Mode="Classic" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                    AllowAutomaticDeletes="true" AllowFilteringByColumn="false" AllowSorting="true">
                                                    <ValidationSettings ValidationGroup="vgEducation" />
                                                    <ClientSettings>
                                                        <Selecting AllowRowSelect="true" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                        <ClientEvents OnGridCreated="EmpEducation_OnGridCreated" OnCommand="rgEducations_OnCommand" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="EMP_EDU_ID" CommandItemDisplay="Top"
                                                        EditMode="InPlace" AllowMultiColumnSorting="true">
                                                        <CommandItemSettings AddNewRecordText="Add Education" RefreshText="" />
                                                        <CommandItemTemplate>
                                                            <table id="tblEduCmdTemp" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            ToolTip="Add Education" CommandName="InitInsert" OnClientClick="return EducationAdd_OnClientClick(this);" />
                                                                    </td>
                                                                    <td style="white-space: nowrap">
                                                                        <asp:LinkButton ID="InitInsertButton" CommandName="InitInsert" runat="server" Text="Add Education"
                                                                            SkinID="NoBold" OnClientClick="return EducationAdd_OnClientClick(this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkEducationClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkEducationShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridTemplateColumn DataField="EDUCATION_LEVELS.EDU_LEVEL_CODE" FilterControlAltText="Filter EDUCATION_LEVELS.EDU_LEVEL_CODE column"
                                                                HeaderText="Education" SortExpression="EDUCATION_LEVELS.EDU_LEVEL_CODE" UniqueName="EDU_LEVEL_CODE"
                                                                DataType="System.String" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <telerik:RadComboBox ID="rcbEducationLevels" runat="server" DataSourceID="EdsEducationLevels"
                                                                        DataTextField="EDU_LEVEL_CODE" DataValueField="EDU_LVL_ID" DropDownWidth="400px"
                                                                        Height="250px" SelectedValue='<%# Bind("EDU_LVL_ID") %>' MarkFirstMatch="true"
                                                                        AllowCustomText="true" HighlightTemplatedItems="true" EmptyMessage="Select" TabIndex="1"
                                                                        OnClientSelectedIndexChanged="rcbEducationLevels_OnClientSelectedIndexChanged"
                                                                        OnClientDropDownClosed="rcbEducationLevels_OnClientDropDownClosed" Width="88%"
                                                                        Filter="StartsWith" OnClientKeyPressing="radCombobox_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true">
                                                                        <HeaderTemplate>
                                                                            <table id="tblhdrEducation" runat="server" width="370px">
                                                                                <tr>
                                                                                    <td style="width: 130px">
                                                                                        <asp:Label ID="lblEduCode" runat="server" Text="Education"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 240px">
                                                                                        <asp:Label ID="lblEducDesc" runat="server" Text="Description"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </HeaderTemplate>
                                                                        <ItemTemplate>
                                                                            <table id="tbliteEducation" width="370px">
                                                                                <tr>
                                                                                    <td style="width: 130px" valign="top">
                                                                                        <asp:Label ID="lblEducatioCode" runat="server" Text='<%# Eval("EDU_LEVEL_CODE") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 240px" valign="top">
                                                                                        <asp:Label ID="lblEducationDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </ItemTemplate>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblManEduCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvEduCode" runat="server" ControlToValidate="rcbEducationLevels"
                                                                        ErrorMessage="Please select Education" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEducation"
                                                                        Font-Bold="false"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblEducationCode" runat="server" Text='<%# Eval("EDUCATION_LEVELS.EDU_LEVEL_CODE") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="INSTITUTION" FilterControlAltText="Filter INSTITUTION column"
                                                                HeaderText="Institution" SortExpression="INSTITUTION" UniqueName="INSTITUTION"
                                                                FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbInstitution" runat="server" Text='<%# Bind("INSTITUTION") %>'
                                                                        TabIndex="2" MaxLength="40" Width="90%" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblManInstitution" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvInstitution" runat="server" ControlToValidate="rtbInstitution"
                                                                        ErrorMessage="Please enter Institution" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEducation"
                                                                        Font-Bold="false"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblInstitution" runat="server" Text='<%# Eval("INSTITUTION") %>' SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="MAJOR_SUBJECT" FilterControlAltText="Filter MAJOR_SUBJECT column"
                                                                HeaderText="Major Subject" SortExpression="MAJOR_SUBJECT" UniqueName="MAJOR_SUBJECT"
                                                                FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbMajor" runat="server" Text='<%# Bind("MAJOR_SUBJECT") %>'
                                                                        TabIndex="3" MaxLength="40" Width="88%" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblManMajor" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvMajor" runat="server" ControlToValidate="rtbMajor"
                                                                        ErrorMessage="Please enter Major Subject" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEducation"
                                                                        Font-Bold="false"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblMajor" runat="server" Text='<%# Eval("MAJOR_SUBJECT") %>' SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="GPA_SCORE" DataType="System.Decimal" FilterControlAltText="Filter GPA_SCORE column"
                                                                HeaderText="GPA" SortExpression="GPA_SCORE" UniqueName="GPA_SCORE" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                <EditItemTemplate>
                                                                    <telerik:RadNumericTextBox ID="rntGPAScore" runat="server" Text='<%# Bind("GPA_SCORE") %>'
                                                                        TabIndex="4" EnabledStyle-HorizontalAlign="Right" Width="88%" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-DecimalDigits="2" NumberFormat-GroupSeparator="">
                                                                    </telerik:RadNumericTextBox>
                                                                    <asp:Label ID="lblManGPAScore" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvGPAScore" runat="server" ControlToValidate="rntGPAScore"
                                                                        ErrorMessage="Please enter GPA" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEducation"
                                                                        Font-Bold="false"></asp:RequiredFieldValidator>
                                                                    <asp:RangeValidator ID="rvGPAScore" runat="server" MinimumValue="-999999.99" MaximumValue="999999.99" Type="Currency"
                                                                        Text="Must be in range -999999.99 to 999999.99" ForeColor="Red" ValidationGroup="vgEducation" ControlToValidate="rntGPAScore">
                                                                    </asp:RangeValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblGPAScore" runat="server" Text='<%# Eval("GPA_SCORE", "{0:n2}") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="FROM_DATE" FilterControlAltText="Filter FROM_DATE column"
                                                                HeaderText="From Date" SortExpression="FROM_DATE" UniqueName="FROM_DATE" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true" DataType="System.DateTime" CurrentFilterFunction="EqualTo">
                                                                <EditItemTemplate>
                                                                    <telerik:RadDatePicker ID="rdpEdFromDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                        DbSelectedDate='<%# Bind("FROM_DATE") %>' Width="100px">
                                                                        <DateInput ID="diEdFromDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            DisplayDateFormat="MM-dd-yyyy" TabIndex="5">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                    <asp:Label ID="lblManEduFromDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvEduFromDate" runat="server" ControlToValidate="rdpEdFromDate"
                                                                        ErrorMessage="Please enter From Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEducation"
                                                                        Font-Bold="false"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblEduFromDate" runat="server" Text='<%# Eval("FROM_DATE", "{0:MM-dd-yyyy}") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="TO_DATE" DataType="System.DateTime" FilterControlAltText="Filter TO_DATE column"
                                                                HeaderText="To Date" SortExpression="TO_DATE" UniqueName="TO_DATE" FilterControlWidth="75%"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                <EditItemTemplate>
                                                                    <telerik:RadDatePicker ID="rdpEdToDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                        DbSelectedDate='<%# Bind("TO_DATE") %>' Width="100px">
                                                                        <DateInput ID="diEdToDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="6">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                    <br />
                                                                    <asp:CompareValidator ID="cvEduToDate" runat="server" Type="Date" ControlToValidate="rdpEdToDate"
                                                                        ControlToCompare="rdpEdFromDate" ValidationGroup="vgEducation" Operator="GreaterThan"
                                                                        ErrorMessage="To date should be greater<br/> than From Date" Font-Names="Segoe UI"
                                                                        Display="Dynamic" Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                                                                    </asp:CompareValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblEduToDate" runat="server" Text='<%# Eval("TO_DATE", "{0:MM-dd-yyyy}") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="EDUCATION_LEVELS.DESCRIPTION" FilterControlAltText="Filter EDUCATION_LEVELS.DESCRIPTION column"
                                                                HeaderText="Education Description" SortExpression="EDUCATION_LEVELS.DESCRIPTION"
                                                                UniqueName="EDUCATION_LEVELS.EDU_LEVEL_CODE" DataType="System.String" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblEduDesc" runat="server" SkinID="NoBold" Text='<%# Eval("EDUCATION_LEVELS.DESCRIPTION") %>'></asp:Label>
                                                                </EditItemTemplate>
                                                                <InsertItemTemplate>
                                                                    <asp:Label ID="lblEduDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                                </InsertItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblEduDescription" runat="server" SkinID="NoBold" Text='<%# Eval("EDUCATION_LEVELS.DESCRIPTION") %>'></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="true" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter Delete column"
                                                                UniqueName="Delete" CommandName="Delete" ConfirmTextFields="EDUCATION_LEVELS.EDU_LEVEL_CODE"
                                                                ConfirmTextFormatString="Are you sure you want to delete the Education - {0}?">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                        <EditFormSettings>
                                                            <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                                            </EditColumn>
                                                        </EditFormSettings>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:EntityDataSource ID="edsEducations" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                    EntitySetName="EMP_EDUCATION" Include="EDUCATION_LEVELS" OrderBy="it.TO_DATE DESC">
                                                    <InsertParameters>
                                                        <asp:ControlParameter ControlID="rgEmpInfo" Name="EMP_PAY_INFO_ID" DbType="Int32"
                                                            PropertyName="SelectedValue" />
                                                    </InsertParameters>
                                                </asp:EntityDataSource>
                                                <asp:EntityDataSource ID="EdsEducationLevels" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                    EntitySetName="EDUCATION_LEVELS" OrderBy="it.EDU_LEVEL_CODE ASC">
                                                </asp:EntityDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </telerik:RadPageView>
                                <telerik:RadPageView ID="rpvSkills" runat="server" Width="100%">
                                    <table id="tblSkills" runat="server" width="100%" style="table-layout: fixed">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgSkills" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                    Width="100%" AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                    AllowFilteringByColumn="false" AllowSorting="true">
                                                    <ValidationSettings ValidationGroup="vgEmpSkills" />
                                                    <ClientSettings>
                                                        <Selecting AllowRowSelect="true" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                        <ClientEvents OnGridCreated="rgSkills_OnGridCreated" OnCommand="rgSkills_OnCommand" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="EMP_SKILL_SET_ID" CommandItemDisplay="Top"
                                                        AllowMultiColumnSorting="true" EditMode="InPlace">
                                                        <CommandItemSettings AddNewRecordText="Add Skill" RefreshText="" />
                                                        <CommandItemTemplate>
                                                            <table id="tblSkillsCmItmTmplte" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            ToolTip="Add Skill" CommandName="InitInsert" OnClientClick="return skillAddButton_OnClientClick(this);" />
                                                                    </td>
                                                                    <td style="white-space: nowrap">
                                                                        <asp:LinkButton ID="InitInsertButton" OnClientClick="return skillAddButton_OnClientClick(this);"
                                                                            CommandName="InitInsert" runat="server" Text="Add Skill" SkinID="NoBold"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkSkillsClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkSkillsShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridTemplateColumn DataField="SKILL_SETS.SKILL_SET_CODE" HeaderText="Skill"
                                                                CurrentFilterFunction="StartsWith" FilterControlAltText="Filter SKILL_SET_CODE column"
                                                                SortExpression="SKILL_SETS.SKILL_SET_CODE" UniqueName="SKILL_SETS.SKILL_SET_CODE"
                                                                FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                                <EditItemTemplate>
                                                                    <telerik:RadComboBox ID="rcbSkillSets" runat="server" DataSourceID="edsSkillSets"
                                                                        ResolvedRenderMode="Classic" DataValueField="SKILL_SET_ID" DataTextField="SKILL_SET_CODE"
                                                                        SelectedValue='<%# Bind("SKILL_SET_ID") %>' TabIndex="1" MarkFirstMatch="true"
                                                                        AllowCustomText="true" HighlightTemplatedItems="true" Height="250px" DropDownWidth="400px"
                                                                        EmptyMessage="Select" OnClientSelectedIndexChanged="rcbSkillSets_OnClientSelectedIndexChanged"
                                                                        Width="90%" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="radCombobox_OnClientKeyPressing">
                                                                        <HeaderTemplate>
                                                                            <table id="tblhdrrcbSkillSets" width="370px">
                                                                                <tr>
                                                                                    <td style="width: 170px">
                                                                                        <asp:Label ID="lblInsHdrSkillCode" runat="server" Text="Skill Set"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 200px">
                                                                                        <asp:Label ID="lblInsHdrSkillDesc" runat="server" Text="Description"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </HeaderTemplate>
                                                                        <ItemTemplate>
                                                                            <table id="tblitemrcbAttTypes" runat="server" width="370px">
                                                                                <tr>
                                                                                    <td style="width: 170px" valign="top">
                                                                                        <asp:Label ID="lblInsItemSkillCode" runat="server" Text='<%# Eval("SKILL_SET_CODE") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 200px" valign="top">
                                                                                        <asp:Label ID="lblInsItemSkillDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </ItemTemplate>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblManSkillCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvSkillCode" runat="server" ControlToValidate="rcbSkillSets"
                                                                        ErrorMessage="Please select Skill" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEmpSkills"
                                                                        Font-Bold="false"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblSkillCode" runat="server" Text='<%# Eval("SKILL_SETS.SKILL_SET_CODE") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Font-Bold="false"
                                                                    Width="250px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="SKILL_SET_RATINGS.SKILL_SET_RATE_CODE" DataType="System.String"
                                                                FilterControlAltText="Filter SKILL_SET_RATE_CODE column" SortExpression="SKILL_SET_RATINGS.SKILL_SET_RATE_CODE"
                                                                HeaderText="Skill Set Rating" UniqueName="SKILL_SET_RATE_CODE" FilterControlWidth="80%"
                                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                <EditItemTemplate>
                                                                    <telerik:RadComboBox ID="rcbSkillRating" runat="server" DataSourceID="edsSkillRatings"
                                                                        ResolvedRenderMode="Classic" DataTextField="SKILL_SET_RATE_CODE" DataValueField="SKILL_SET_RATE_ID"
                                                                        DropDownWidth="400px" Height="200px" SelectedValue='<%# Bind("SKILL_SET_RATE_ID")%>'
                                                                        MarkFirstMatch="true" AllowCustomText="true" HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbSkillRating_OnClientSelectedIndexChanged"
                                                                        EmptyMessage="Select" TabIndex="2" Width="90%" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                                        OnClientKeyPressing="radCombobox_OnClientKeyPressing">
                                                                        <HeaderTemplate>
                                                                            <table id="tblhdrTSkillRate" runat="server" width="370px">
                                                                                <tr>
                                                                                    <td style="width: 170px">
                                                                                        <asp:Label ID="lblSkillRateCode" runat="server" Text="Skill Set Rating"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 200px">
                                                                                        <asp:Label ID="lblSkillRateDesc" runat="server" Text="Description"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </HeaderTemplate>
                                                                        <ItemTemplate>
                                                                            <table id="tbliteSkillRate" width="370px">
                                                                                <tr>
                                                                                    <td style="width: 170px" valign="top">
                                                                                        <asp:Label ID="lblSkillRatingCode" runat="server" Text='<%# Eval("SKILL_SET_RATE_CODE") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 200px" valign="top">
                                                                                        <asp:Label ID="lblSkillRatingDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </ItemTemplate>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblManSkillRate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvSkillRate" runat="server" ControlToValidate="rcbSkillRating"
                                                                        ErrorMessage="Please select Skill Set <br /> Rating" ForeColor="Red" Display="Dynamic"
                                                                        ValidationGroup="vgEmpSkills" Font-Bold="false"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblSkillRatingCode" runat="server" Text='<%# Eval("SKILL_SET_RATINGS.SKILL_SET_RATE_CODE") %>'
                                                                        SkinID="NoBold" Width="80%"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="false" Width="150px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="ESS_COMMENT" FilterControlAltText="Filter ESS_COMMENT column"
                                                                HeaderText="Comment" SortExpression="ESS_COMMENT" UniqueName="ESS_COMMENT" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbESSComments" runat="server" Text='<%# Bind("ESS_COMMENT") %>'
                                                                        Width="90%" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                        MaxLength="128" TabIndex="3" Style="text-transform: uppercase;">
                                                                    </telerik:RadTextBox>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblESSComment" runat="server" Text='<%# Eval("ESS_COMMENT") %>' SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="SKILL_SETS.DESCRIPTION" HeaderText="Skill Description"
                                                                FilterControlAltText="Filter SKILL_SETS.DESCRIPTION column" SortExpression="SKILL_SETS.DESCRIPTION"
                                                                UniqueName="SkillDesc" FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblSkillDesc" runat="server" Text='<%# Eval("SKILL_SETS.DESCRIPTION") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </EditItemTemplate>
                                                                <InsertItemTemplate>
                                                                    <asp:Label ID="lblSkillDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                                </InsertItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblSkillDescription" runat="server" Text='<%# Eval("SKILL_SETS.DESCRIPTION") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Font-Bold="false"
                                                                    Width="200px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="SKILL_SET_RATINGS.DESCRIPTION" HeaderText="Skill Set Description"
                                                                FilterControlAltText="Filter SKILL_SET_RATINGS.DESCRIPTION column" SortExpression="SKILL_SET_RATINGS.DESCRIPTION"
                                                                UniqueName="SkillRateDesc" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblSkillRateDesc" runat="server" Text='<%# Eval("SKILL_SET_RATINGS.DESCRIPTION") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </EditItemTemplate>
                                                                <InsertItemTemplate>
                                                                    <asp:Label ID="lblSkillRateDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                                </InsertItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblSkillRateDescription" runat="server" Text='<%# Eval("SKILL_SET_RATINGS.DESCRIPTION") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Font-Bold="false"
                                                                    Width="200px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter Delete column"
                                                                UniqueName="Delete" ConfirmTextFields="SKILL_SETS.SKILL_SET_CODE" ConfirmTextFormatString="Are you sure you want to delete the Skill - {0}?">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                        <EditFormSettings>
                                                            <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                                            </EditColumn>
                                                        </EditFormSettings>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:EntityDataSource ID="edsEmployeeSkills" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                    EntitySetName="EMPLOYEE_SKILL_SETS" Include="SKILL_SETS, SKILL_SET_RATINGS">
                                                    <InsertParameters>
                                                        <asp:ControlParameter ControlID="rgEmpInfo" Name="EMP_PAY_INFO_ID" DbType="Int32"
                                                            PropertyName="SelectedValue" />
                                                    </InsertParameters>
                                                </asp:EntityDataSource>
                                                <asp:EntityDataSource ID="edsSkillSets" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                                    EnableFlattening="False" EntitySetName="SKILL_SETS" OrderBy="it.SKILL_SET_CODE">
                                                </asp:EntityDataSource>
                                                <asp:EntityDataSource ID="edsSkillRatings" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                                    EnableFlattening="False" EntitySetName="SKILL_SET_RATINGS" OrderBy="it.SKILL_SET_RATE_CODE">
                                                </asp:EntityDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </telerik:RadPageView>
                                <telerik:RadPageView ID="rpvTrainings" runat="server" Width="100%">
                                    <table id="tblTrainings" runat="server" width="100%" style="table-layout: fixed">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgEmpTrainings" runat="server" Width="100%" GroupPanelPosition="Top"
                                                    AllowSorting="true" ResolvedRenderMode="Classic" AllowAutomaticInserts="true"
                                                    AllowAutomaticUpdates="true" AllowAutomaticDeletes="true" AllowFilteringByColumn="false">
                                                    <ValidationSettings ValidationGroup="vgEmpTraining" />
                                                    <ClientSettings>
                                                        <Selecting AllowRowSelect="true" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                        <ClientEvents OnGridCreated="rgEmpTrainings_OnGridCreated" OnCommand="EmpTraining_OnCommand" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="EMP_TRN_ID, MAND_TRN_ID"
                                                        AllowMultiColumnSorting="true" EditMode="InPlace">
                                                        <CommandItemSettings AddNewRecordText="Add Training" RefreshText="" />
                                                        <CommandItemTemplate>
                                                            <table id="tblTrainingCmItmTmplte" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            ToolTip="Add Training" CommandName="InitInsert" OnClientClick="return TrainingAddButton_OnClientClick(this);" />
                                                                    </td>
                                                                    <td style="white-space: nowrap">
                                                                        <asp:LinkButton ID="InitInsertButton" OnClientClick="return TrainingAddButton_OnClientClick(this);"
                                                                            CommandName="InitInsert" runat="server" Text="Add Training" SkinID="NoBold"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkTrainingClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkTrainingShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridTemplateColumn DataField="MANDATORY_TRAININGS.CATEGORY" FilterControlAltText="Filter MANDATORY_TRAININGS.CATEGORY column"
                                                                HeaderText="Category" UniqueName="MANDATORY_TRAININGS.CATEGORY" SortExpression="MANDATORY_TRAININGS.CATEGORY"
                                                                DataType="System.String" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <telerik:RadComboBox ID="rcbMandatoryTraining" runat="server" DataSourceID="sdsMandatoryTrainings"
                                                                        ResolvedRenderMode="Classic" DataTextField="category" DataValueField="mand_trn_id"
                                                                        SelectedValue='<%# Bind("MAND_TRN_ID") %>' DropDownWidth="600px" Height="200px"
                                                                        MarkFirstMatch="true" AllowCustomText="true" HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbMandatoryTraining_OnClientSelectedIndexChanged"
                                                                        OnClientDropDownClosed="rcbMandatoryTraining_OnClientDropDownClosed" EmptyMessage="Select"
                                                                        TabIndex="1" Width="90%" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                                        OnClientKeyPressing="radCombobox_OnClientKeyPressing">
                                                                        <HeaderTemplate>
                                                                            <table id="tblhdrTManCat" runat="server">
                                                                                <tr>
                                                                                    <td style="width: 100px">
                                                                                        <asp:Label ID="lblTraMandCategory" runat="server" Text="Category"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 150px">
                                                                                        <asp:Label ID="lblManTraFreq" runat="server" Text="Training Frequency"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 100px">
                                                                                        <asp:Label ID="lblJobCode" runat="server" Text="Job Category"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 150px">
                                                                                        <asp:Label ID="lblJobDescri" runat="server" Text="Job Description"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </HeaderTemplate>
                                                                        <ItemTemplate>
                                                                            <table id="tbliteTJobCat">
                                                                                <tr>
                                                                                    <td style="width: 100px; vertical-align:top">
                                                                                        <asp:Label ID="lblManCategory" runat="server" Text='<%# Eval("category") %>' SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 150px; vertical-align:top">
                                                                                        <asp:Label ID="lblManFreq" runat="server" Text='<%# Eval("training_frequency") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 100px; vertical-align:top">
                                                                                        <asp:Label ID="lblJobCodes" runat="server" Text='<%# Eval("job_trn_cat_code") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 150px; vertical-align:top">
                                                                                        <asp:Label ID="lblJobDescrip" runat="server" Text='<%# Eval("job_trn_description") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </ItemTemplate>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblManCategory" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvCategory" runat="server" ControlToValidate="rcbMandatoryTraining"
                                                                        ErrorMessage="Please select category" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEmpTraining"
                                                                        Font-Bold="false"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblMandTrainingCategory" runat="server" Text='<%# Eval("MANDATORY_TRAININGS.CATEGORY")%>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Font-Bold="false"
                                                                    Width="200px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="MANDATORY_TRAININGS.TRAINING_FREQUENCY" FilterControlAltText="Filter MANDATORY_TRAININGS.TRAINING_FREQUENCY column"
                                                                HeaderText="Frequency" UniqueName="MANDATORY_TRAININGS.TRAINING_FREQUENCY" SortExpression="MANDATORY_TRAININGS.TRAINING_FREQUENCY"
                                                                DataType="System.String" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblManTraDesc" runat="server" Text='<%# Eval("MANDATORY_TRAININGS.TRAINING_FREQUENCY") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </EditItemTemplate>
                                                                <InsertItemTemplate>
                                                                    <asp:Label ID="lblManTraDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                                </InsertItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblMandFrequency" runat="server" Text='<%# Eval("MANDATORY_TRAININGS.TRAINING_FREQUENCY") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="NUMBER_OF_HOURS" DataType="System.Decimal"
                                                                FilterControlAltText="Filter NUMBER_OF_HOURS column" HeaderText="Hours" SortExpression="NUMBER_OF_HOURS"
                                                                UniqueName="NUMBER_OF_HOURS" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="EqualTo">
                                                                <EditItemTemplate>
                                                                    <telerik:RadNumericTextBox ID="rntHours" runat="server" Text='<%# Bind("NUMBER_OF_HOURS") %>'
                                                                        Width="80%" EnabledStyle-HorizontalAlign="Right" TabIndex="2" NumberFormat-DecimalDigits="2"
                                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                        NumberFormat-GroupSeparator="">
                                                                    </telerik:RadNumericTextBox>
                                                                    <asp:Label ID="lblManHours" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvHours" runat="server" ControlToValidate="rntHours"
                                                                        ErrorMessage="Please enter Hours" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEmpTraining"
                                                                        Font-Bold="false"></asp:RequiredFieldValidator>
                                                                    <asp:RangeValidator ID="rvHours" runat="server" MinimumValue="-9999.99" MaximumValue="9999.99" ValidationGroup="vgEmpTraining"
                                                                         Text="Field must be of form 9999.99" ControlToValidate="rntHours" ForeColor="Red" Type="Currency">
                                                                    </asp:RangeValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblHours" runat="server" Text='<%# Eval("NUMBER_OF_HOURS","{0:n2}") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="DATE_FROM" DataType="System.DateTime" FilterControlAltText="Filter DATE_FROM column"
                                                                HeaderText="Date From" SortExpression="DATE_FROM" UniqueName="DATE_FROM" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                <EditItemTemplate>
                                                                    <telerik:RadDatePicker ID="rdpTrainingDateFrom" runat="server" MaxDate="01-01-3000"
                                                                        MinDate="01-01-1800" DbSelectedDate='<%# Bind("DATE_FROM") %>' Width="100px">
                                                                        <DateInput ID="diTrainingDateFrom" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                            TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                    <asp:Label ID="lblManTraDateFrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvTraDateFrom" runat="server" ControlToValidate="rdpTrainingDateFrom"
                                                                        ErrorMessage="Please enter Date From" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEmpTraining"
                                                                        Font-Bold="false"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblTraDateFrom" runat="server" Text='<%# Eval("DATE_FROM", "{0:MM-dd-yyyy}") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="DATE_TO" DataType="System.DateTime" FilterControlAltText="Filter DATE_TO column"
                                                                HeaderText="Date To" SortExpression="DATE_TO" UniqueName="DATE_TO" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                <EditItemTemplate>
                                                                    <telerik:RadDatePicker ID="rdpTrainingDateTo" runat="server" MaxDate="01-01-3000"
                                                                        MinDate="01-01-1800" DbSelectedDate='<%# Bind("DATE_TO") %>' Width="100px">
                                                                        <DateInput ID="diTrainingDateTo" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                    <asp:Label ID="lblManTraDateTo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvTraDateTo" runat="server" ControlToValidate="rdpTrainingDateTo"
                                                                        ErrorMessage="Please enter Date To" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEmpTraining"
                                                                        Font-Bold="false"></asp:RequiredFieldValidator>
                                                                    <asp:CompareValidator ID="cvTraToDate" runat="server" Type="Date" ControlToValidate="rdpTrainingDateTo"
                                                                        ControlToCompare="rdpTrainingDateFrom" ValidationGroup="vgEmpTraining" Operator="GreaterThan"
                                                                        ErrorMessage="To date should be greater<br/> than From Date" Font-Names="Segoe UI"
                                                                        Display="Dynamic" Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                                                                    </asp:CompareValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblTraDateTo" runat="server" Text='<%# Eval("DATE_TO", "{0:MM-dd-yyyy}") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="MAND_TRN_ID" FilterControlAltText="Filter MAND_TRN_ID column"
                                                                HeaderText="Job Description" UniqueName="MAND_TRN_ID" SortExpression="MAND_TRN_ID"
                                                                FilterControlWidth="80%" AutoPostBackOnFilter="true" DataType="System.String"
                                                                AllowFiltering="false">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblJobDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblJobDescr" runat="server" SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <InsertItemTemplate>
                                                                    <asp:Label ID="lblJobDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                                </InsertItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter Delete column"
                                                                UniqueName="Delete" ConfirmTextFields="MANDATORY_TRAININGS.CATEGORY" ConfirmTextFormatString="Are you sure you want to delete the Category - {0}?">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Font-Bold="false" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                        <EditFormSettings>
                                                            <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                                            </EditColumn>
                                                        </EditFormSettings>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:EntityDataSource ID="edsEmpTrainings" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                    EntitySetName="EMP_TRAININGS" Include="MANDATORY_TRAININGS" OrderBy="it.DATE_TO DESC">
                                                    <InsertParameters>
                                                        <asp:ControlParameter ControlID="rgEmpInfo" Name="EMP_PAY_INFO_ID" DbType="Int32"
                                                            PropertyName="SelectedValue" />
                                                    </InsertParameters>
                                                </asp:EntityDataSource>
                                                <asp:SqlDataSource ID="sdsMandatoryTrainings" runat="server" ProviderName="System.Data.OracleClient"
                                                    SelectCommand="SELECT
                                                                        cmtv.mand_trn_id
                                                                        , cmtv.category
                                                                        , cmtv.training_frequency
                                                                        , cmtv.job_trn_cat_code
                                                                        , cmtv.job_trn_description
                                                                  FROM
                                                                        client_mandatory_training_view cmtv
                                                                  WHERE
                                                                        cmtv.client_pay_info_id = :P_CLI_PAY_INFO_ID   
                                                                  ORDER BY
                                                                        sequence">
                                                    <SelectParameters>
                                                        <asp:ControlParameter ControlID="hfCliPayInfoId" Name="P_CLI_PAY_INFO_ID" PropertyName="Value"
                                                            DbType="Int32" />
                                                    </SelectParameters>
                                                </asp:SqlDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </telerik:RadPageView>
                                <telerik:RadPageView ID="rpvReviews" runat="server" Width="100%">
                                    <table id="tblEmpReviews" runat="server" width="100%" style="table-layout: fixed">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgEmpReviews" runat="server" Width="100%" AllowSorting="true"
                                                    AllowAutomaticInserts="true" AllowAutomaticDeletes="true" AllowAutomaticUpdates="true"
                                                    AllowFilteringByColumn="false">
                                                    <ValidationSettings ValidationGroup="vgEmpReviews" />
                                                    <ClientSettings>
                                                        <Selecting AllowRowSelect="true" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                        <ClientEvents OnGridCreated="rgEmpReviews_OnGridCreated" OnCommand="rgEmpReviews_OnCommand" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="EMP_REV_ID"
                                                        AllowMultiColumnSorting="true" EditMode="InPlace">
                                                        <CommandItemSettings AddNewRecordText="Add Review" RefreshText="" />
                                                        <CommandItemTemplate>
                                                            <table id="tblRevCmItmTmplte" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            ToolTip="Add Review" CommandName="InitInsert" OnClientClick="return ReviewAddButton_OnClientClick(this);" />
                                                                    </td>
                                                                    <td style="white-space: nowrap">
                                                                        <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return ReviewAddButton_OnClientClick(this);"
                                                                            CommandName="InitInsert" Text="Add Review" SkinID="NoBold"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="LnkRevClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="LnkRevShowFilter" runat="server" Text="Show Filter" CommandName="Show Filter"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridTemplateColumn DataField="CLIENT_REVIEW_INFO.REVIEW_TYPE" FilterControlAltText="Filter CLIENT_REVIEW_INFO.REVIEW_TYPE column"
                                                                SortExpression="CLIENT_REVIEW_INFO.REVIEW_TYPE" UniqueName="CLIENT_REVIEW_INFO.REVIEW_TYPE"
                                                                HeaderText="Review Type" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <telerik:RadComboBox ID="rcbEmpRevInfo" runat="server" DataSourceID="sdsEmpRevInfo"
                                                                        ResolvedRenderMode="Classic" DataTextField="REVIEW_TYPE" DataValueField="CLI_REV_ID"
                                                                        SelectedValue='<%# Bind("CLI_REV_ID") %>' EmptyMessage="Select" AllowCustomText="true"
                                                                        MarkFirstMatch="true" HighlightTemplatedItems="true" Height="200px" DropDownWidth="400px"
                                                                        TabIndex="1" OnClientSelectedIndexChanged="rcbEmpRevInfo_OnClientSelectedIndexChanged"
                                                                        Width="90%" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="radCombobox_OnClientKeyPressing">
                                                                        <HeaderTemplate>
                                                                            <table id="tblhdrCliRevTypes" width="370px">
                                                                                <tr>
                                                                                    <td style="width: 170px">
                                                                                        <asp:Label ID="lblHdrEmpRevType" runat="server" Text="Review Type"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 200px">
                                                                                        <asp:Label ID="lblHdrEmpRevFreq" runat="server" Text="Frequency"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </HeaderTemplate>
                                                                        <ItemTemplate>
                                                                            <table id="tblitemrcbRevTypes" runat="server" width="370px">
                                                                                <tr>
                                                                                    <td style="width: 170px" valign="top">
                                                                                        <asp:Label ID="lblItemRevType" runat="server" Text='<%# Eval("review_type") %>' SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 200px" valign="top">
                                                                                        <asp:Label ID="lblItemRevFreq" runat="server" Text='<%# Eval("frequency") %>' SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </ItemTemplate>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblManrcbRevTypes" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvrcbRevTypes" runat="server" ControlToValidate="rcbEmpRevInfo"
                                                                        ErrorMessage="Please select Review Type" Display="Dynamic" ValidationGroup="vgEmpReviews"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblEmpReviewType" runat="server" Text='<%# Eval("CLIENT_REVIEW_INFO.REVIEW_TYPE") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="REVIEW_RATINGS.REV_RATING_CODE" FilterControlAltText="Filter REVIEW_RATINGS.REV_RATING_CODE column"
                                                                SortExpression="REVIEW_RATINGS.REV_RATING_CODE" UniqueName="REVIEW_RATINGS.REV_RATING_CODE"
                                                                CurrentFilterFunction="StartsWith" DataType="System.String" HeaderText="Rating"
                                                                FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                                <EditItemTemplate>
                                                                    <telerik:RadComboBox ID="rcbEmpRevRating" runat="server" DataSourceID="edsEmpRevRatings"
                                                                        ResolvedRenderMode="Classic" DataValueField="REV_RATING_ID" DataTextField="REV_RATING_CODE"
                                                                        SelectedValue='<%# Bind("REV_RATING_ID") %>' DropDownWidth="400px" Height="200px"
                                                                        MarkFirstMatch="true" AllowCustomText="true" HighlightTemplatedItems="true" TabIndex="2"
                                                                        EmptyMessage="Select" OnClientSelectedIndexChanged="rcbEmpRevRating_OnClientSelectedIndexChanged"
                                                                        Width="90%" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="radCombobox_OnClientKeyPressing">
                                                                        <HeaderTemplate>
                                                                            <table id="tblhdrrcbRevRating" width="370px">
                                                                                <tr>
                                                                                    <td style="width: 170px">
                                                                                        <asp:Label ID="lblHdrEmpRevRateCode" runat="server" Text="Review Rating"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 200px">
                                                                                        <asp:Label ID="lblHdrEmpRevRateDesc" runat="server" Text="Description"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </HeaderTemplate>
                                                                        <ItemTemplate>
                                                                            <table id="tblitemrcbRevRatings" runat="server" width="370px">
                                                                                <tr>
                                                                                    <td style="width: 170px" valign="top">
                                                                                        <asp:Label ID="lblItemRevRateCode" runat="server" Text='<%# Eval("REV_RATING_CODE") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 200px" valign="top">
                                                                                        <asp:Label ID="lblItemRevRateDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </ItemTemplate>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblManrcbRevRating" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvrcbRevRating" runat="server" ControlToValidate="rcbEmpRevRating"
                                                                        ErrorMessage="Please select Review Rating" Display="Dynamic" ValidationGroup="vgEmpReviews"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblEmpRevRateCode" runat="server" Text='<%# Eval("REVIEW_RATINGS.REV_RATING_CODE") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="REVIEW_DATE" FilterControlAltText="Filter REVIEW_DATE column"
                                                                HeaderText="Review Date" SortExpression="REVIEW_DATE" UniqueName="REVIEW_DATE"
                                                                DataType="System.DateTime" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="EqualTo">
                                                                <EditItemTemplate>
                                                                    <telerik:RadDatePicker ID="rdpRevDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                        DbSelectedDate='<%# Bind("REVIEW_DATE") %>' Width="100px">
                                                                        <DateInput ID="diRevDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                            TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                    <asp:Label ID="lblManRevDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvRevDate" runat="server" ControlToValidate="rdpRevDate"
                                                                        ErrorMessage="Please enter Review Date" Display="Dynamic" ValidationGroup="vgEmpReviews"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblReviewDate" runat="server" Text='<%# Eval("REVIEW_DATE", "{0:MM-dd-yyyy}") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="NEXT_REVIEW_DATE" DataType="System.DateTime"
                                                                FilterControlAltText="Filter NEXT_REVIEW_DATE column" HeaderText="Next Review Date"
                                                                SortExpression="NEXT_REVIEW_DATE" UniqueName="NEXT_REVIEW_DATE" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                <EditItemTemplate>
                                                                    <telerik:RadDatePicker ID="rdpNextRevDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                        DbSelectedDate='<%# Bind("NEXT_REVIEW_DATE") %>' Width="100px">
                                                                        <DateInput ID="diNextRevDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                    <asp:Label ID="lblManNextRevDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvNextRevDate" runat="server" ControlToValidate="rdpNextRevDate"
                                                                        ErrorMessage="Please enter Next Review Date" Display="Dynamic" ValidationGroup="vgEmpReviews"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblNextReviewDate" runat="server" Text='<%# Eval("NEXT_REVIEW_DATE", "{0:MM-dd-yyyy}") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="ER_COMMENT" FilterControlAltText="Filter ER_COMMENT column"
                                                                CurrentFilterFunction="StartsWith" HeaderText="Comment" SortExpression="ER_COMMENT"
                                                                UniqueName="ER_COMMENT" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbRevComment" runat="server" Text='<%# Bind("ER_COMMENT") %>'
                                                                        Width="90%" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                        TabIndex="5" MaxLength="128" Style="text-transform: uppercase;">
                                                                    </telerik:RadTextBox>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblRevComment" runat="server" Text='<%# Eval("ER_COMMENT") %>' SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="CLIENT_REVIEW_INFO.FREQUENCY" FilterControlAltText="Filter CLIENT_REVIEW_INFO.FREQUENCY column"
                                                                SortExpression="CLIENT_REVIEW_INFO.FREQUENCY" UniqueName="CLIENT_REVIEW_INFO.FREQUENCY"
                                                                CurrentFilterFunction="StartsWith" DataType="System.String" HeaderText="Frequency"
                                                                FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblEmpRevFreq" runat="server" Text='<%# Eval("CLIENT_REVIEW_INFO.FREQUENCY") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </EditItemTemplate>
                                                                <InsertItemTemplate>
                                                                    <asp:Label ID="lblEmpRevFreq" runat="server" SkinID="NoBold"></asp:Label>
                                                                </InsertItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblEmpRevFrequency" runat="server" Text='<%# Eval("CLIENT_REVIEW_INFO.FREQUENCY") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Font-Bold="false"
                                                                    Width="120px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="REVIEW_RATINGS.DESCRIPTION" FilterControlAltText="Filter REVIEW_RATINGS.DESCRIPTION column"
                                                                SortExpression="REVIEW_RATINGS.DESCRIPTION" UniqueName="REVIEW_RATINGS.DESCRIPTION"
                                                                CurrentFilterFunction="StartsWith" HeaderText="Description" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblEmpRevDesc" runat="server" Text='<%# Eval("REVIEW_RATINGS.DESCRIPTION") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </EditItemTemplate>
                                                                <InsertItemTemplate>
                                                                    <asp:Label ID="lblEmpRevDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                                </InsertItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblEmpRevDescription" runat="server" Text='<%# Eval("REVIEW_RATINGS.DESCRIPTION") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Font-Bold="false"
                                                                    Width="200px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter Delete column"
                                                                UniqueName="Delete" ConfirmTextFields="CLIENT_REVIEW_INFO.REVIEW_TYPE" ConfirmTextFormatString="Are you sure you want to delete the Review Type - {0}?">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                        <EditFormSettings>
                                                            <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                                            </EditColumn>
                                                        </EditFormSettings>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:EntityDataSource ID="edsEmpReviews" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                    EntitySetName="EMPLOYEE_REVIEWS" Include="CLIENT_REVIEW_INFO, REVIEW_RATINGS"
                                                    OrderBy="it.REVIEW_DATE DESC">
                                                    <InsertParameters>
                                                        <asp:ControlParameter ControlID="rgEmpInfo" Name="EMP_PAY_INFO_ID" DbType="Int32"
                                                            PropertyName="SelectedValue" />
                                                    </InsertParameters>
                                                </asp:EntityDataSource>
                                                <asp:EntityDataSource ID="edsEmpRevRatings" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                                    EnableFlattening="False" EntitySetName="REVIEW_RATINGS">
                                                </asp:EntityDataSource>
                                                <asp:SqlDataSource ID="sdsEmpRevInfo" runat="server" ProviderName="System.Data.OracleClient"
                                                    SelectCommand="SELECT
	criv.cli_rev_id
	, criv.review_type
	, criv.frequency
FROM
	client_review_info_view criv
WHERE
	criv.client_pay_info_id = :P_CLIENT_PAY_INFO_ID
ORDER BY
    criv.review_type">
                                                    <SelectParameters>
                                                        <asp:ControlParameter ControlID="hfCliPayInfoId" Name="P_CLIENT_PAY_INFO_ID" PropertyName="Value"
                                                            DbType="Int32" />
                                                    </SelectParameters>
                                                </asp:SqlDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </telerik:RadPageView>
                                <telerik:RadPageView ID="rpvProperties" runat="server" Width="100%">
                                    <table id="tblProperties" runat="server" width="100%" style="table-layout: fixed">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgProperties" runat="server" Width="100%" ResolvedRenderMode="Classic"
                                                    AllowSorting="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                    AllowAutomaticDeletes="true" AllowFilteringByColumn="false">
                                                    <ValidationSettings ValidationGroup="vgProperties" />
                                                    <ClientSettings>
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                        <Selecting AllowRowSelect="true" />
                                                        <ClientEvents OnGridCreated="rgProperties_OnGridCreated" OnCommand="rgProperties_OnCommand" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="EMP_COMP_PROP_ID"
                                                        AllowMultiColumnSorting="true" EditMode="InPlace">
                                                        <CommandItemSettings AddNewRecordText="Add Property" RefreshText="" />
                                                        <CommandItemTemplate>
                                                            <table id="tblCmItmTmplProperties" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            ToolTip="Add Property" CommandName="InitInsert" OnClientClick="return PropertiesAddButton_OnClientClick(this);" />
                                                                    </td>
                                                                    <td style="white-space: nowrap">
                                                                        <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Property"
                                                                            SkinID="NoBold" OnClientClick="return PropertiesAddButton_OnClientClick (this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkPropClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkPropShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridTemplateColumn DataField="ITEM_NAME" FilterControlAltText="Filter ITEM_NAME column"
                                                                HeaderText="Item" SortExpression="ITEM_NAME" UniqueName="ITEM_NAME" DataType="System.String"
                                                                FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbItemName" runat="server" Text='<%# Bind("ITEM_NAME") %>'
                                                                        Font-Bold="false" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                        Width="80%" TabIndex="1" MaxLength="40" Style="text-transform: uppercase;">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblManItem" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvItem" runat="server" ControlToValidate="rtbItemName"
                                                                        ErrorMessage="Please enter Item" Display="Dynamic" ValidationGroup="vgProperties"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblItemName" runat="server" Text='<%# Eval("ITEM_NAME") %>' SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                                HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                                DataType="System.String" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbItemDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                        Font-Bold="false" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                        Width="90%" TabIndex="2" MaxLength="60" Style="text-transform: uppercase;">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblManItemDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvItemDesc" runat="server" ControlToValidate="rtbItemDesc"
                                                                        ErrorMessage="Please enter Description" Display="Dynamic" ValidationGroup="vgProperties"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblItemDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="CHECK_OUT_DATE" FilterControlAltText="Filter CHECK_OUT_DATE column"
                                                                HeaderText="Check Out Date" SortExpression="CHECK_OUT_DATE" UniqueName="CHECK_OUT_DATE"
                                                                DataType="System.DateTime" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="EqualTo">
                                                                <EditItemTemplate>
                                                                    <telerik:RadDatePicker ID="rdpChkOutDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                        DbSelectedDate='<%# Bind("CHECK_OUT_DATE") %>' Width="100px">
                                                                        <DateInput ID="diChkOutDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                    <asp:Label ID="lblManChkOutDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvChkOutDate" runat="server" ControlToValidate="rdpChkOutDate"
                                                                        ErrorMessage="Please enter Check Out Date" Display="Dynamic" ValidationGroup="vgProperties"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblChkOutDate" runat="server" Text='<%# Eval("CHECK_OUT_DATE", "{0:MM-dd-yyyy}") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="RETURN_DATE" FilterControlAltText="Filter RETURN_DATE column"
                                                                HeaderText="Return Date" SortExpression="RETURN_DATE" UniqueName="RETURN_DATE"
                                                                DataType="System.DateTime" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                                CurrentFilterFunction="EqualTo">
                                                                <EditItemTemplate>
                                                                    <telerik:RadDatePicker ID="rdpReturnDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                        DbSelectedDate='<%# Bind("RETURN_DATE") %>' Width="100px">
                                                                        <DateInput ID="diReturnDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblReturnDate" runat="server" Text='<%# Eval("RETURN_DATE", "{0:MM-dd-yyyy}") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="NOTES" FilterControlAltText="Filter NOTES column"
                                                                HeaderText="Notes" SortExpression="NOTES" UniqueName="NOTES" DataType="System.String"
                                                                FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbNotes" runat="server" Text='<%# Bind("NOTES") %>' onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="95%" TabIndex="5" MaxLength="256"
                                                                        Style="text-transform: uppercase;">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblManNotes" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvNotes" runat="server" ControlToValidate="rtbNotes"
                                                                        ErrorMessage="Please enter Notes" Display="Dynamic" ValidationGroup="vgProperties"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblNotes" runat="server" Text='<%# Eval("NOTES") %>' Font-Bold="false"
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter Delete column"
                                                                UniqueName="Delete" ConfirmTextFields="ITEM_NAME" ConfirmTextFormatString="Are you sure you want to delete the Item - {0}?">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:EntityDataSource ID="edsProperties" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                    EntitySetName="EMP_COMPANY_PROPERTIES" OrderBy="it.CHECK_OUT_DATE ASC">
                                                    <InsertParameters>
                                                        <asp:ControlParameter ControlID="rgEmpInfo" Name="EMP_PAY_INFO_ID" DbType="Int32"
                                                            PropertyName="SelectedValue" />
                                                    </InsertParameters>
                                                </asp:EntityDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </telerik:RadPageView>
                                <telerik:RadPageView ID="rpvEvents" runat="server" Width="100%">
                                    <table id="tblEmpEvents" runat="server" width="100%" style="table-layout: fixed">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgEmpevents" runat="server" Width="100%" ResolvedRenderMode="Classic"
                                                    AllowSorting="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                    AllowAutomaticDeletes="true" AllowFilteringByColumn="false">
                                                    <ValidationSettings ValidationGroup="vgEmpEvents" />
                                                    <ClientSettings>
                                                        <Selecting AllowRowSelect="true" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                        <ClientEvents OnGridCreated="rgEmpevents_OnGridCreated" OnCommand="rgEmpevents_OnCommand" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="EMP_HR_EVT_ID"
                                                        AllowMultiColumnSorting="true" EditMode="InPlace">
                                                        <CommandItemSettings AddNewRecordText="Add Event" RefreshText="" />
                                                        <CommandItemTemplate>
                                                            <table id="tblCmItmTmplEvents" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            ToolTip="Add Event" CommandName="InitInsert" OnClientClick="return EventsAddButton_OnClientClick(this);" />
                                                                    </td>
                                                                    <td style="white-space: nowrap">
                                                                        <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Event"
                                                                            SkinID="NoBold" OnClientClick="return EventsAddButton_OnClientClick (this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkEventClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkEventShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridTemplateColumn DataField="CLIENT_HR_EVENT_TYPES.EVENT_TYPE" FilterControlAltText="Filter CLIENT_HR_EVENT_TYPES.EVENT_TYPE column"
                                                                SortExpression="CLIENT_HR_EVENT_TYPES.EVENT_TYPE" UniqueName="EVENT_TYPE" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true" HeaderText="Event">
                                                                <EditItemTemplate>
                                                                    <telerik:RadComboBox ID="rcbEventHRTypes" runat="server" DataSourceID="edsEmpHREventTypes"
                                                                        ResolvedRenderMode="Classic" DataValueField="CLI_HR_EVT_TYP_ID" DataTextField="EVENT_TYPE"
                                                                        SelectedValue='<%# Bind("CLI_HR_EVT_TYP_ID") %>' DropDownWidth="400px" Height="200px"
                                                                        MarkFirstMatch="true" AllowCustomText="true" HighlightTemplatedItems="true" TabIndex="1"
                                                                        EmptyMessage="Select" Width="80%" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                                        OnClientKeyPressing="radCombobox_OnClientKeyPressing">
                                                                        <HeaderTemplate>
                                                                            <table id="tblhdrrcbEventType" width="370px">
                                                                                <tr>
                                                                                    <td style="width: 170px">
                                                                                        <asp:Label ID="lblHdrEventCode" runat="server" Text="Event Type"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 200px">
                                                                                        <asp:Label ID="lblHdrEventDesc" runat="server" Text="Description"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </HeaderTemplate>
                                                                        <ItemTemplate>
                                                                            <table id="tblitemrcbHREvent" runat="server" width="370px">
                                                                                <tr>
                                                                                    <td style="width: 170px">
                                                                                        <asp:Label ID="lblItemEventType" runat="server" Text='<%# Eval("EVENT_TYPE") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                    <td style="width: 200px">
                                                                                        <asp:Label ID="lblItemEventDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </ItemTemplate>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblManEventType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvEventType" runat="server" ControlToValidate="rcbEventHRTypes"
                                                                        ErrorMessage="Please select Event Type" Display="Dynamic" ValidationGroup="vgEmpEvents"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblClientEventType" runat="server" Text='<%# Eval("CLIENT_HR_EVENT_TYPES.EVENT_TYPE") %>'
                                                                        SkinID="NoBold">
                                                                    </asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="EVENT_DATE" FilterControlAltText="Filter EVENT_DATE column"
                                                                HeaderText="Event Date" SortExpression="EVENT_DATE" UniqueName="EVENT_DATE" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true" DataType="System.DateTime" CurrentFilterFunction="EqualTo">
                                                                <EditItemTemplate>
                                                                    <telerik:RadDatePicker ID="rdpEventDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                        DbSelectedDate='<%# Bind("EVENT_DATE") %>' Width="100px">
                                                                        <DateInput ID="diEventDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                            TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                    <asp:Label ID="lblManEventDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvEventDate" runat="server" ControlToValidate="rdpEventDate"
                                                                        ErrorMessage="Please enter Event Date" Display="Dynamic" ValidationGroup="vgEmpEvents"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblEventDate" runat="server" Text='<%# Eval("EVENT_DATE", "{0:MM-dd-yyyy}") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="REGARDING" FilterControlAltText="Filter REGARDING column"
                                                                HeaderText="Regarding" SortExpression="REGARDING" UniqueName="REGARDING" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbRegarding" runat="server" Text='<%# Bind("REGARDING") %>'
                                                                        Font-Bold="false" Width="95%" TabIndex="3" MaxLength="80" Style="text-transform: uppercase;"
                                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblManRegarding" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvRegarding" runat="server" ControlToValidate="rtbRegarding"
                                                                        ErrorMessage="Please enter Regarding" Display="Dynamic" ValidationGroup="vgEmpEvents"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblRegarding" runat="server" Text='<%# Eval("REGARDING") %>' SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="NOTES" FilterControlAltText="Filter NOTES column"
                                                                HeaderText="Notes" SortExpression="NOTES" UniqueName="NOTES" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbNotes" runat="server" Text='<%# Bind("NOTES") %>' Width="95%"
                                                                        Font-Bold="false" TabIndex="4" MaxLength="256" Style="text-transform: uppercase;"
                                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblManNotes" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvNotes" runat="server" ControlToValidate="rtbNotes"
                                                                        ErrorMessage="Please enter Notes" Display="Dynamic" ValidationGroup="vgEmpEvents"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblNotes" runat="server" Text='<%# Eval("NOTES") %>' SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter Delete column"
                                                                UniqueName="Delete" ConfirmTextFields="CLIENT_HR_EVENT_TYPES.EVENT_TYPE" ConfirmTextFormatString="Are you sure you want to delete the Event - {0}?">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                        <EditFormSettings>
                                                            <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                                            </EditColumn>
                                                        </EditFormSettings>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:EntityDataSource ID="edsEmpHREvents" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                    EntitySetName="EMP_HR_EVENTS" Include="CLIENT_HR_EVENT_TYPES" OrderBy="it.EVENT_DATE DESC">
                                                    <InsertParameters>
                                                        <asp:ControlParameter ControlID="rgEmpInfo" Name="EMP_PAY_INFO_ID" DbType="Int32"
                                                            PropertyName="SelectedValue" />
                                                    </InsertParameters>
                                                </asp:EntityDataSource>
                                                <asp:EntityDataSource ID="edsEmpHREventTypes" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                                    EnableFlattening="False" EntitySetName="CLIENT_HR_EVENT_TYPES" Where="it.CLIENT_PAY_INFO_ID = @CLIENT_PAY_INFO_ID">
                                                    <WhereParameters>
                                                        <asp:ControlParameter ControlID="hfCliPayInfoId" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                                            PropertyName="Value" />
                                                    </WhereParameters>
                                                </asp:EntityDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </telerik:RadPageView>
                                <telerik:RadPageView ID="rpvTests" runat="server" Width="100%">
                                    <table id="tblTests" runat="server" width="100%" style="table-layout: fixed">
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgTests" runat="server" Width="100%" GroupPanelPosition="Top"
                                                    AllowSorting="true" ResolvedRenderMode="Classic" AllowAutomaticInserts="true"
                                                    AllowAutomaticUpdates="true" AllowAutomaticDeletes="true" AllowFilteringByColumn="false">
                                                    <ValidationSettings ValidationGroup="vgTestResults" />
                                                    <ClientSettings>
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                        <Selecting AllowRowSelect="true" />
                                                        <ClientEvents OnGridCreated="rgTests_OnGridCreated" OnCommand="rgTests_OnCommand" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="EMP_TST_RES_ID"
                                                        AllowMultiColumnSorting="true" EditMode="InPlace">
                                                        <CommandItemSettings AddNewRecordText="Add Test" RefreshText="" />
                                                        <CommandItemTemplate>
                                                            <table id="rblCmItmTmplteTest" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            ToolTip="Add Test" CommandName="InitInsert" OnClientClick="return TestAddButton_OnClientClick(this);" />
                                                                    </td>
                                                                    <td style="white-space: nowrap">
                                                                        <asp:LinkButton ID="InitInsertButton" CommandName="InitInsert" runat="server" Text="Add Test"
                                                                            SkinID="NoBold" OnClientClick="return TestAddButton_OnClientClick(this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkTestClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkTestShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridTemplateColumn DataField="TEST_NAME" FilterControlAltText="Filter TEST_NAME column"
                                                                HeaderText="Test Name" SortExpression="TEST_NAME" UniqueName="TEST_NAME" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbTestName" runat="server" Text='<%# Bind("TEST_NAME") %>'
                                                                        Font-Bold="false" Width="90%" TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="40" Style="text-transform: uppercase;">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblManTestName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvTestName" runat="server" ControlToValidate="rtbTestName"
                                                                        ErrorMessage="Please enter Test Name" Display="Dynamic" ValidationGroup="vgTestResults"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblTestName" runat="server" Text='<%# Eval("TEST_NAME") %>' SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="RESULTS" FilterControlAltText="Filter RESULTS column"
                                                                HeaderText="Results" SortExpression="RESULTS" UniqueName="RESULTS" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbResults" runat="server" Text='<%# Bind("RESULTS") %>'
                                                                        Font-Bold="false" Width="95%" TabIndex="2" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" Style="text-transform: uppercase;">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblManResults" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvResults" runat="server" ControlToValidate="rtbResults"
                                                                        ErrorMessage="Please enter Results" Display="Dynamic" ValidationGroup="vgTestResults"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblResults" runat="server" Text='<%# Eval("RESULTS") %>' SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="COMPLETED_DATE" DataType="System.DateTime"
                                                                FilterControlAltText="Filter COMPLETED_DATE column" HeaderText="Completed Date"
                                                                SortExpression="COMPLETED_DATE" UniqueName="COMPLETED_DATE" FilterControlWidth="80%"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                                <EditItemTemplate>
                                                                    <telerik:RadDatePicker ID="rdpCompleteDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                        DbSelectedDate='<%# Bind("COMPLETED_DATE") %>' Width="100px">
                                                                        <DateInput ID="diCompleteDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                    <asp:Label ID="lblManCompleteDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvCompleteDate" runat="server" ControlToValidate="rdpCompleteDate"
                                                                        ErrorMessage="Please enter Completed Date" Display="Dynamic" ValidationGroup="vgTestResults"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblCompleteDate" runat="server" Text='<%# Eval("COMPLETED_DATE", "{0:MM-dd-yyyy}") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="ANNUAL_REMINDER_FLAG" FilterControlAltText="Filter ANNUAL_REMINDER_FLAG column"
                                                                HeaderText="Annual Reminder Flag" SortExpression="ANNUAL_REMINDER_FLAG" UniqueName="ANNUAL_REMINDER_FLAG">
                                                                <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbAnnualRemindFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ANNUAL_REMINDER_FLAG").CurrentFilterValue %>'
                                                                        OnClientSelectedIndexChanged="rcbAnnualRemindFlag_OnClientSelectedIndexChanged"
                                                                        Width="80px">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <telerik:RadScriptBlock ID="rsbAnnualRemindFlag" runat="server">
                                                                        <script type="text/javascript">
                                                                            function rcbAnnualRemindFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                if (args.get_item().get_value() == "All")
                                                                                    tableView.filter("ANNUAL_REMINDER_FLAG", args.get_item().get_value(), "NoFilter");
                                                                                else
                                                                                    tableView.filter("ANNUAL_REMINDER_FLAG", args.get_item().get_value(), "EqualTo");

                                                                            }
                                                                        </script>
                                                                    </telerik:RadScriptBlock>
                                                                </FilterTemplate>
                                                                <EditItemTemplate>
                                                                    <asp:CheckBox ID="cbAnnualReminderFlag" runat="server" Checked='<%# IIF(Eval("ANNUAL_REMINDER_FLAG") = "Y", "True", "False") %>'
                                                                        TabIndex="4" />
                                                                </EditItemTemplate>
                                                                <InsertItemTemplate>
                                                                    <asp:CheckBox ID="cbAnnualReminderFlag" runat="server" TabIndex="4" />
                                                                </InsertItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:CheckBox ID="cbAnnualReminderFlag" runat="server" Checked='<%# IIF(Eval("ANNUAL_REMINDER_FLAG") = "Y", "True", "False") %>'
                                                                        TabIndex="4" Enabled="false" />
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter Delete column"
                                                                UniqueName="Delete" ConfirmTextFields="TEST_NAME" ConfirmTextFormatString="Are you sure you want to delete the Test Name - {0}?">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:EntityDataSource ID="edsTestResults" runat="server" DefaultContainerName="PayrollEmpHrInfo"
                                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                    EntitySetName="EMP_TEST_RESULTS" OrderBy="it.COMPLETED_DATE DESC">
                                                    <InsertParameters>
                                                        <asp:Parameter Name="ANNUAL_REMINDER_FLAG" DbType="String" />
                                                        <asp:ControlParameter ControlID="rgEmpInfo" Name="EMP_PAY_INFO_ID" DbType="Int32"
                                                            PropertyName="SelectedValue" />
                                                    </InsertParameters>
                                                    <UpdateParameters>
                                                        <asp:Parameter Name="ANNUAL_REMINDER_FLAG" DbType="String" />
                                                    </UpdateParameters>
                                                </asp:EntityDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </telerik:RadPageView>
                            </telerik:RadMultiPage>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <asp:HiddenField ID="hfCliPayInfoId" runat="server" />
            </td>
        </tr>
    </table>
</div>
