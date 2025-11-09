    <%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollTax.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollTax" %>
<asp:HiddenField ID="hfPayInfoIdTax" runat="server" />
<telerik:RadScriptBlock ID="rsbPayGL" runat="server">
    <script language="javascript" type="text/javascript">

        var alertFlag = "YES";
        var browserWinHeight;
        var gridCmdName;
        var mas_tax_id;
        var mas_tax_id_code;
        var ee_mas_tax_id;
        var ee_mas_tax_code;

        function rgTax_OnGridCreated(sender, args) {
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

            var provdecidedHt = (browserWinHeight - 400);
            if (provdecidedHt < 50)
                provdecidedHt = 50;
            var scrollArea = $find("<%= rgTax.ClientID %>").GridDataDiv;
            
            if (scrollArea != null) {
                var dataHeight = $find("<%= rgTax.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgTax.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgTax.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    $find("<%= rgTax.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgTax.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }


                if ($find("<%= rgTax.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgTax.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }
        

        function rcbEmployeeGL_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {                        
                document.getElementById(sender.get_id().replace("rcbEmployeeGL", "lblEmployeeGLDescription")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblEEDescription").innerHTML;
            }
        }


        function rcbEmployeeGL_OnClientDropDownClosed(sender, eventArgs) {
            if (sender.get_text() == "Select") {
                document.getElementById(sender.get_id().replace("rcbEmployeeGL", "lblEmployeeGLDescription")).innerHTML = "";
            }
        }

        function rcbGLNumber_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                document.getElementById(sender.get_id().replace("rcbGLNumber", "lblEmployerGLDescription")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblitDescription").innerHTML;
            }
        }

        function rcbGLNumber_OnClientDropDownClosed(sender, eventArgs) {
            if (sender.get_text() == "Select") {
                document.getElementById(sender.get_id().replace("rcbGLNumber", "lblEmployerGLDescription")).innerHTML = "";
            }
        }

        function rcbPayFrequency_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                document.getElementById(sender.get_id().replace("rcbPayFrequency", "lblTaxPaymentFrequencies")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblFrequencyDescription").innerHTML;
            }
        }

        function rcbPayFrequency_OnClientDropDownClosed(sender, eventArgs) {
            if (sender.get_text() == "Select") {
                document.getElementById(sender.get_id().replace("rcbPayFrequency", "lblTaxPaymentFrequencies")).innerHTML = "";
            }
        }


        function rcbErMasterTax_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
        }

        function rcbErMasterTax_OnClientLoad(sender, args) {
            if (gridCmdName == "Edit") {

                if (mas_tax_id != null) {

                    sender.set_text(ee_mas_tax_code);
                    sender.set_value(mas_tax_id);


                }

                
            }

        }


        function rcbEeMasterTax_OnClientLoad(sender, args) {

            if (gridCmdName == "Edit") {

            if (ee_mas_tax_id != null) {
             sender.set_text(mas_tax_id_code);
                sender.set_value(ee_mas_tax_id);


            }

               
            }
        }


        function rcbErMasterTax_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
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
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                            return false;
                        }
                    }
                }
            }
        }


       

        function rcbEeMasterTax_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
        }

        function rcbEeMasterTax_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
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
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                            return false;
                        }
                    }
                }
            }
        }

       

        function rgTax_OnCommand(sender, args) {
            gridCmdName = args.get_commandName();
            if (args.get_commandName() == "PerformInsert") {
                var EmployeeFlag = document.getElementById(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "chkEmployeeContrib")).checked;
                var EmployerFlag = document.getElementById(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "chkEmployerContrib")).checked;
                var rcbErMasterTaxes = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rcbErMasterTaxes")).get_value();
                var rcbEeMasterTaxes = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rcbEeMasterTaxes")).get_value();

                if (EmployerFlag == true) {
                    if (rcbErMasterTaxes == "" || rcbErMasterTaxes == null) {
                        alert("Please enter ER Master Tax Code");
                        args.set_cancel(true);
                    }
                }

                if (EmployeeFlag == true) {
                    if (rcbEeMasterTaxes == "" || rcbEeMasterTaxes == null) {
                        alert("Please enter EE Master Tax Code");
                        args.set_cancel(true);
                    }
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("vgTax")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }

            if (args.get_commandName() == "Edit") {
                mas_tax_id_code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("MASTER_TAX_CODES.TAX_CODE");
                mas_tax_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("MASTER_TAX_ID");

                ee_mas_tax_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("EE_MASTER_TAX_ID");
                ee_mas_tax_code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("MASTER_TAX_CODES1.TAX_CODE");

            }
        }

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function rcbTaxTypeCode_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                var lblEmployeeFlg = $telerik.findElement(eventArgs.get_item().get_element(), "lblEmployeeFlg").innerHTML;
                var lblEmplyerFlg = $telerik.findElement(eventArgs.get_item().get_element(), "lblEmplyerFlg").innerHTML;
                document.getElementById(sender.get_id().replace("rcbTaxTypeCode", "chkEmployeeContrib")).checked = lblEmployeeFlg == "Y";
                document.getElementById(sender.get_id().replace("rcbTaxTypeCode", "chkEmployerContrib")).checked = lblEmplyerFlg == "Y";
            }
        }
              
        function rbDelete_OnClientClicking(sender, args) {
            if (!confirm("Are you sure you want to delete the Master Tax Info?")) {
                args.set_cancel(true);
            }
        }


        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                args.set_cancel(true);
            }
        }

    </script>
</telerik:RadScriptBlock>
<table id="tblTax" runat="server" width="100%" style="table-layout: fixed"  cellspacing="0" >
    <tr>
        <td>
            <table width="100%" style="table-layout: fixed" cellspacing="0">
                <tr>
                    <td>
                        <telerik:RadDataForm ID="rdfMasterTax" runat="server" DataKeyNames="MASTER_TAX_INFO_ID"
                            DataSourceID="edsMasterTaxInfo" ResolvedRenderMode="Classic" DataSourceCount="0"
                            Width="100%">
                            <ValidationSettings CommandsToValidate="PerformInsert,Update" ValidationGroup="vgMasterTax" />
                            <ItemTemplate>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <table>
                                    <tr>
                                        <td>
                                            <table style ="width:100%;">
                                                <tr>
                                                    <td>
                                                        <fieldset>
                                                            <legend>
                                                                <asp:Label ID="lblHdr" runat="server" Text="Master Tax Info"></asp:Label>
                                                            </legend>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 130px; white-space: nowrap; vertical-align:top">
                                                                        <asp:Label ID="lblCmpnydate" runat="server" Text="Company Start Date"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 140px; vertical-align:top">
                                                                        <telerik:RadDatePicker ID="rdpStartDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                            Culture="en-US" DbSelectedDate='<%# Bind("COMPANY_START_DATE") %>' Width="100px">
                                                                            <DateInput ID="diStartDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="101"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" DisplayDateFormat="MM-dd-yyyy">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <asp:Label ID="lblrfvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="EffDate" runat="server" ControlToValidate="rdpStartDate"
                                                                            ErrorMessage="Please enter Company Start Date" ForeColor="Red" Display="Dynamic"
                                                                            ValidationGroup="vgMasterTax"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td style="width: 70px; vertical-align:top">
                                                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                                                    </td>
                                                                    <td style=" vertical-align:top; width:100px">
                                                                        <telerik:RadDatePicker ID="rdpTermDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                            Culture="en-US" DbSelectedDate='<%# Bind("COMPANY_TERM_DATE") %>' Width="100px">
                                                                            <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="102"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" DisplayDateFormat="MM-dd-yyyy">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <br />
                                                                        <asp:CompareValidator ID="cvTermDate" runat="server" Type="Date" ControlToValidate="rdpTermDate"
                                                                            ControlToCompare="rdpStartDate" ValidationGroup="vgMasterTax" Operator="GreaterThan"
                                                                            ErrorMessage="Please check the Date Range" Font-Names="Segoe UI" Display="Dynamic"
                                                                            Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                                                                        </asp:CompareValidator>
                                                                    </td>
                                                                    <td style="vertical-align:top ; width:90px">
                                                                        <asp:Label ID="lbl944filer" runat="server" Text="944 Filer"></asp:Label>
                                                                        <asp:CheckBox ID="cb944filerFlag" runat="server" Checked='<%# IIf(Eval("FILER_944") = "Y", "True", "False") %>'/>
                                                                    </td>
                                                                </tr>
                                                                </table>
                                                                <table>
                                                                <tr>
                                                                    <td style= "vertical-align :top; width:130px">
                                                                        <asp:Label ID="lbllevel" runat="server" Text="Service Level"></asp:Label>
                                                                    </td>
                                                                    <td style= "vertical-align :top; width:140px">
                                                                        <telerik:RadComboBox ID="rcbServicelvl" runat="server" Width="120px" Filter="StartsWith"
                                                                            TabIndex="103" OnClientKeyPressing="OnClientKeyPressing" HighlightTemplatedItems="true"
                                                                            MarkFirstMatch="true" SelectedValue='<%# Bind("SERVICE_LEVEL_FLAG") %>'>
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="FULL SERVICE" Value="F" />
                                                                                <telerik:RadComboBoxItem Text="RETURN ONLY" Value="R" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </td>
                                                                    <td style= "vertical-align :top;width:70px">
                                                                        <asp:Label ID="lbETActive" runat="server" Text="Active?"></asp:Label>
                                                                    </td>
                                                                    <td style= "vertical-align :top; width:100px">
                                                                        <asp:CheckBox ID="cbActive" runat="server" TabIndex="104" Checked='<%# IIf(Eval("COMPANY_STATUS_FLAG") = "A", "True", "False") %>' />
                                                                    </td>
                                                                    <td style="width: 90px; vertical-align:top">
                                                                        <asp:Label ID="lblControl" runat="server" Text="Name Control"></asp:Label>
                                                                    </td>
                                                                    <td style= "vertical-align :top; Width:50px">
                                                                        <telerik:RadTextBox ID="rtbControl" runat="server" Text='<%# Bind("NAME_CONTROL") %>'
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase"
                                                                            TabIndex="105" MaxLength="4" Width="50px">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td align="center" colspan="5" style=" vertical-align:top">
                                                                        <telerik:RadButton ID="rbUpdate" runat="server" CommandName="Update" ToolTip="Update"
                                                                            Text="Update" ValidationGroup="vgMasterTax" TabIndex="106">
                                                                        </telerik:RadButton>
                                                                        <telerik:RadButton ID="rbCancel" runat="server" CommandName="Cancel" ToolTip="Cancel"
                                                                            Text="Cancel" TabIndex="107">
                                                                        </telerik:RadButton>
                                                                        <telerik:RadButton ID="rbDelete" runat="server" CommandName="Delete" ToolTip="Delete"
                                                                            TabIndex="108" Text="Delete" ValidationGroup="vgMasterTax" OnClientClicking="rbDelete_OnClientClicking">
                                                                        </telerik:RadButton>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </fieldset>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </EditItemTemplate>
                            <EmptyDataTemplate>
                                <table>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td>
                                                        <fieldset>
                                                            <legend>
                                                                <asp:Label ID="lblHdr" runat="server" Text="Master Tax Info"></asp:Label>
                                                            </legend>
                                                            <table>
                                                                <tr>
                                                                    <td rowspan="2" style="width:30px; vertical-align: top">
                                                                        <asp:ImageButton ID="imgAdd" runat="server" ImageUrl="~/Picture/AddRecord.gif" ToolTip="Add Master Tax Info"
                                                                            Width="18px" Height="18px" CommandName="InitInsert" />
                                                                    </td>
                                                                    <td style="width: 130px; white-space: nowrap;  vertical-align: top"">
                                                                        <asp:Label ID="lblCmpnydate" runat="server" Text="Company Start Date"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 140px;  vertical-align: top">
                                                                        <telerik:RadDatePicker ID="rdpStartDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                            Culture="en-US" Width="100px">
                                                                            <DateInput ID="diStartDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="101"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" DisplayDateFormat="MM-dd-yyyy">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <asp:Label ID="lblrfvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="EffDate" runat="server" ControlToValidate="rdpStartDate"
                                                                            ErrorMessage="Please enter Company Start Date" ForeColor="Red" Display="Dynamic"
                                                                            ValidationGroup="vgMasterTax"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td style="width: 70px;  vertical-align: top">
                                                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                                                    </td>
                                                                    <td style="vertical-align:top; width:100px">
                                                                        <telerik:RadDatePicker ID="rdpTermDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                            Culture="en-US" Width="100px">
                                                                            <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="102"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" DisplayDateFormat="MM-dd-yyyy">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                    </td>
                                                                    <td style="vertical-align:top; width:90px">
                                                                        <asp:Label ID="lbl944filer" runat="server" Text="944 Filer" Width="55px"></asp:Label> 
                                                                        <asp:CheckBox ID="cb944filerFlag" runat="server" />
                                                                    </td>
                                                                </tr>
                                                             </table>
                                                             <table>
                                                                <tr>
                                                                    <td style="width: 30px"></td>
                                                                    <td style=" vertical-align:top; width:130px">
                                                                        <asp:Label ID="lbllevel" runat="server" Text="Service Level"></asp:Label>
                                                                    </td>
                                                                    <td style=" vertical-align:top; width:140px">
                                                                        <telerik:RadComboBox ID="rcbServicelvl" runat="server" Width="120px" Filter="StartsWith"
                                                                            TabIndex="103" OnClientKeyPressing="OnClientKeyPressing" HighlightTemplatedItems="true"
                                                                            MarkFirstMatch="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="FULL SERVICE" Value="F" />
                                                                                <telerik:RadComboBoxItem Text="RETURN ONLY" Value="R" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </td>
                                                                    <td style=" vertical-align:top; width:70px">
                                                                        <asp:Label ID="lblActive" runat="server" Text="Active?"></asp:Label>
                                                                    </td>
                                                                    <td style=" vertical-align:top; width:100px">
                                                                        <asp:CheckBox ID="cbActive" runat="server" Checked="true" TabIndex="104" />
                                                                    </td>
                                                                    <td style="width: 90px; vertical-align:top">
                                                                        <asp:Label ID="lblControl" runat="server" Text="Name Control"></asp:Label>
                                                                    </td>
                                                                    <td style=" vertical-align:top;Width:50px">
                                                                        <telerik:RadTextBox ID="rtbControl" runat="server" MaxLength="4" Width="50px" TabIndex="105"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </fieldset>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </EmptyDataTemplate>
                            <InsertItemTemplate>
                                <table>
                                    <tr>
                                        <td>
                                            <table width="100%">
                                                <tr>
                                                    <td>
                                                        <fieldset>
                                                            <legend>
                                                                <asp:Label ID="lblHdr" runat="server" Text="Master Tax Info"></asp:Label>
                                                            </legend>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 130px; white-space: nowrap; vertical-align:top">
                                                                        <asp:Label ID="lblCmpnydate" runat="server" Text="Company Start Date"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 140px; vertical-align:top">
                                                                        <telerik:RadDatePicker ID="rdpStartDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                            Culture="en-US" DbSelectedDate='<%# Bind("COMPANY_START_DATE") %>' Width="100px">
                                                                            <DateInput ID="diStartDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="101"
                                                                                DisplayDateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <asp:Label ID="lblrfvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="EffDate" runat="server" ControlToValidate="rdpStartDate"
                                                                            ErrorMessage="Please enter Company Start Date" ForeColor="Red" Display="Dynamic"
                                                                            ValidationGroup="vgMasterTax"></asp:RequiredFieldValidator>
                                                                    </td>
                                                                    <td style="width: 70px; vertical-align:top">
                                                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                                                    </td>
                                                                    <td style= "vertical-align :top; width:100px">
                                                                        <telerik:RadDatePicker ID="rdpTermDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                            Culture="en-US" DbSelectedDate='<%# Bind("COMPANY_TERM_DATE") %>' Width="100px">
                                                                            <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="102"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" DisplayDateFormat="MM-dd-yyyy">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <br />
                                                                        <asp:CompareValidator ID="cvITTermDate" runat="server" Type="Date" ControlToValidate="rdpTermDate"
                                                                            ControlToCompare="rdpStartDate" ValidationGroup="vgMasterTax" Operator="GreaterThan"
                                                                            ErrorMessage="Please check the Date Range" Font-Names="Segoe UI" Display="Dynamic"
                                                                            Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                                                                        </asp:CompareValidator>
                                                                    </td>
                                                                    <td style="vertical-align:top ; width:90px">
                                                                        <asp:Label ID="lbl944filer" runat="server" Text="944 Filer"></asp:Label>
                                                                        <asp:CheckBox ID="cb944filerFlag" runat="server" Checked='<%# IIf(Eval("FILER_944") = "Y", "True", "False") %>'/>
                                                                    </td>
                                                                </tr>
                                                             </table>
                                                             <table>
                                                                <tr>
                                                                    <td style= "vertical-align :top; width:130px">
                                                                        <asp:Label ID="lbllevel" runat="server" Text="Service Level"></asp:Label>
                                                                    </td>
                                                                    <td style= "vertical-align :top; width:140px">
                                                                        <telerik:RadComboBox ID="rcbServicelvl" runat="server" Width="120px" Filter="StartsWith"
                                                                            TabIndex="103" OnClientKeyPressing="OnClientKeyPressing" HighlightTemplatedItems="true"
                                                                            MarkFirstMatch="true" SelectedValue='<%# Bind("SERVICE_LEVEL_FLAG") %>'>
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem Text="FULL SERVICE" Value="F" />
                                                                                <telerik:RadComboBoxItem Text="RETURN ONLY" Value="R" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </td>
                                                                    <td style= "vertical-align :top;width:70px">
                                                                        <asp:Label ID="lblITActive" runat="server" Text="Active?"></asp:Label>
                                                                    </td>
                                                                    <td style= "vertical-align :top; width:100px">
                                                                        <asp:CheckBox ID="cbActive" runat="server" TabIndex="104" Checked='<%# IIf(Eval("COMPANY_STATUS_FLAG") = "A", "True", "False") %>' />
                                                                    </td>
                                                                    <td style="width: 90px; vertical-align:top">
                                                                        <asp:Label ID="lblControl" runat="server" Text="Name Control"></asp:Label>
                                                                    </td>
                                                                    <td style= "vertical-align :top; Width:50px">
                                                                        <telerik:RadTextBox ID="rtbControl" runat="server" Text='<%# Bind("NAME_CONTROL") %>'
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase"
                                                                            TabIndex="105" MaxLength="4" Width="50px">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td colspan="5" align="center" style=" vertical-align:top">
                                                                        <telerik:RadButton ID="rbSave" runat="server" CommandName="PerformInsert" ToolTip="Save"
                                                                            Text="Save" ValidationGroup="vgMasterTax" TabIndex="106">
                                                                        </telerik:RadButton>
                                                                        <telerik:RadButton ID="rbCancel" runat="server" CommandName="Cancel" ToolTip="Cancel"
                                                                            Text="Cancel" TabIndex="107">
                                                                        </telerik:RadButton>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </fieldset>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </InsertItemTemplate>
                        </telerik:RadDataForm>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:EntityDataSource ID="edsMasterTaxInfo" runat="server" EnableInsert="true" EnableUpdate="true"
                            EnableDelete="true" DefaultContainerName="PayCostingShiftEntities" EnableFlattening="False"
                            EntitySetName="MASTER_TAX_INFO" Where="it.CLIENT_PAY_INFO_ID=@CLIENT_PAY_INFO_ID">
                            <WhereParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdTax" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </WhereParameters>
                            <InsertParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdTax" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                                <asp:Parameter Name="COMPANY_STATUS_FLAG" DbType="String" />
                                <asp:Parameter Name="FILER_944" DbType="String" DefaultValue="N" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdTax" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                                <asp:Parameter Name="COMPANY_STATUS_FLAG" DbType="String" />
                                <asp:Parameter Name="FILER_944" DbType="String" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
            </table>
            <table id="tblTaxs" runat="server" width="100%" style="table-layout: fixed;" cellspacing="0">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgTax" runat="server" CellSpacing="0" DataSourceID="edsClientTaxInfo"
                            GridLines="None" Width="100%" AllowAutomaticDeletes="true" AllowAutomaticInserts="true"
                            AllowSorting="true" AllowAutomaticUpdates="true">
                            <ClientSettings>
                                <ClientEvents OnGridCreated="rgTax_OnGridCreated" OnCommand="rgTax_OnCommand" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="3" />
                                <Selecting AllowRowSelect="true" />
                            </ClientSettings>
                            <ValidationSettings ValidationGroup="vgTax" />
                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="CLIENT_TAX_INFO_ID, MASTER_TAX_ID, EE_MASTER_TAX_ID"
                                DataSourceID="edsClientTaxInfo" ClientDataKeyNames="MASTER_TAX_ID,EE_MASTER_TAX_ID, MASTER_TAX_CODES1.TAX_CODE, MASTER_TAX_CODES.TAX_CODE" CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                                <CommandItemSettings AddNewRecordText="Add Tax" />
                                <CommandItemTemplate>
                                    <table id="tblTaxCmItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Tax" CommandName="InitInsert" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkTaxCmdItmTxt" CommandName="InitInsert" runat="server" Text="Add Tax"
                                                    SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkTaxClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkTaxFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="TaxEditColumn"
                                        InsertText="Save" UpdateText="Update">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="PAYROLL_STATES.STATE_CODE" FilterControlAltText="Filter PAYROLL_STATES.STATE_CODE column"
                                        HeaderText="State" SortExpression="PAYROLL_STATES.STATE_CODE" UniqueName="PAYROLL_STATES.STATE_CODE"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblTaxState" runat="server" Text='<%# Eval("PAYROLL_STATES.STATE_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <telerik:RadComboBox ID="rcbTaxState" runat="server" DataTextField="STATE_CODE" SelectedValue='<%# Bind("PAYROLL_STATE_ID") %>'
                                                DataValueField="PAYROLL_STATE_ID" DataSourceID="sdsStates" DropDownWidth="400px"
                                                TabIndex="201" OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true"
                                                ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" Filter="StartsWith"
                                                Width="90%" EmptyMessage="Select" AutoPostBack="true" OnSelectedIndexChanged="rcbTaxState_OnSelectedIndexChanged">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;" align="left">
                                                                <asp:Label ID="lblHdrTaxStateCode" runat="server" Text="State Code"></asp:Label>
                                                            </td>
                                                            <td style="width: 300px;" align="left">
                                                                <asp:Label ID="lblHdrTaxStateName" runat="server" Text="State Name"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;">
                                                                <asp:Label ID="lblTaxStateCode" runat="server" SkinID="NoBold" Text='<%# Eval("STATE_CODE") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 300px;">
                                                                <asp:Label ID="lblTaxStateName" runat="server" SkinID="NoBold" Text='<%# Eval("STATE_NAME") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTaxState" runat="server" Text='<%# Eval("PAYROLL_STATES.STATE_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TAX_TYPE_CODES.TAX_TYP_CODE" FilterControlAltText="Filter TAX_TYPE_CODES.TAX_TYP_CODE column"
                                        HeaderText="Tax Type" SortExpression="TAX_TYPE_CODES.TAX_TYP_CODE" UniqueName="TAX_TYPE_CODES.TAX_TYP_CODE"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <InsertItemTemplate>
                                            <telerik:RadComboBox ID="rcbTaxTypeCode" runat="server" DataTextField="tax_typ_code"
                                                ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanged="rcbTaxTypeCode_OnClientSelectedIndexChanged"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                                Width="90%" DataValueField="tax_typ_id" DataSourceID="edsTaxTypeCodes" DropDownWidth="520px"
                                                EmptyMessage="Select" TabIndex="202">
                                                <HeaderTemplate>
                                                    <table style="table-layout: fixed">
                                                        <tr>
                                                            <td style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblHdrTaxType" runat="server" Text="Tax Type"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblHdrTaxAuthority" runat="server" Text="Tax Authority"></asp:Label>
                                                            </td>
                                                            <td style="width: 300px; vertical-align:top">
                                                                <asp:Label ID="lblHdrTaxDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                            <td style="display: none">
                                                                <asp:Label ID="lblEmployeFlg" runat="server" Text="Employee Contrib?"></asp:Label>
                                                            </td>
                                                            <td style="display: none">
                                                                <asp:Label ID="lblEmplyerFlag" runat="server" Text="Employer Contrib?"> </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table style="table-layout: fixed">
                                                        <tr>
                                                            <td style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblTaxType" runat="server" SkinID="NoBold" Text='<%# Eval("tax_typ_code") %>'></asp:Label>
                                                            </td>
                                                            <td  style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblTaxAuthority" runat="server" SkinID="NoBold" Text='<%# Eval("tax_authority") %>'></asp:Label>
                                                            </td>
                                                            <td  style="width: 300px; vertical-align:top">
                                                                <asp:Label ID="lblHdrTaxDescription" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                            </td>
                                                            <td align="left" style="display: none">
                                                                <asp:Label ID="lblEmployeeFlg" runat="server" SkinID="NoBold" Text='<%# Eval("employee_contrib_flag") %>'></asp:Label>
                                                            </td>
                                                            <td align="left" style="display: none">
                                                                <asp:Label ID="lblEmplyerFlg" runat="server" SkinID="NoBold" Text='<%# Eval("employer_contrib_flag") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblRfTypeCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            </br>
                                            <asp:RequiredFieldValidator ID="rfvTypeCode" runat="server" Display="Dynamic" ForeColor="Red"
                                                ControlToValidate="rcbTaxTypeCode" ValidationGroup="vgTax" ErrorMessage="Please select Tax Type"></asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblTaxTypeCode" runat="server" Text='<%# Eval("TAX_TYPE_CODES.TAX_TYP_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTaxTypeCode" runat="server" Text='<%# Eval("TAX_TYPE_CODES.TAX_TYP_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="190px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="190px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="COUNTY_CODE" FilterControlAltText="Filter COUNTY_CODE column"
                                        HeaderText="County Code" SortExpression="COUNTY_CODE" UniqueName="COUNTY_CODE"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                             <telerik:RadTextBox ID="rtbcountyCode" runat="server" Width="90%" MaxLength="5"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("COUNTY_CODE") %>'>
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <telerik:RadTextBox ID="rtbcountyCode" runat="server" Width="90%" MaxLength="5"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("COUNTY_CODE") %>'>
                                            </telerik:RadTextBox>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblcountycodeitems" runat="server" Text='<%# Eval("COUNTY_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="LOCAL_STE_CODE" FilterControlAltText="Filter LOCAL_STE_CODE column"
                                        HeaderText="STE Code" SortExpression="LOCAL_STE_CODE" UniqueName="LOCAL_STE_CODE"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblLocalSteCode" runat="server" Text='<%# Eval("LOCAL_STE_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <telerik:RadTextBox ID="rtbLocalSteCode" runat="server" Width="90%" MaxLength="12"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="203" Style="text-transform: uppercase"
                                                Text='<%# Bind("LOCAL_STE_CODE") %>'>
                                            </telerik:RadTextBox>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblLocalSteCode" runat="server" Text='<%# Eval("LOCAL_STE_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="EMPLOYER_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYER_CONTRIB_FLAG column"
                                        HeaderText="Employer Contrib?" SortExpression="EMPLOYER_CONTRIB_FLAG" UniqueName="EMPLOYER_CONTRIB_FLAG"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="50%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbEmplyerFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("EMPLOYER_CONTRIB_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbEmplyrFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" >
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbEmplyrFlg" runat="server">
                                                <script type="text/javascript">

                                                    function rcbEmplyrFlag_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("EMPLOYER_CONTRIB_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("EMPLOYER_CONTRIB_FLAG", args.get_item().get_value(), "StartsWith");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="chkEmployerContrib" runat="server" TabIndex="204" Checked='<%# IIf(Eval("EMPLOYER_CONTRIB_FLAG") = "Y", "True", "False") %>' />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkEmployerContrib" runat="server" Checked='<%# IIf(Eval("EMPLOYER_CONTRIB_FLAG") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="chkEmployerContrib" runat="server" TabIndex="204" />
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="MASTER_TAX_CODES1.TAX_CODE" FilterControlAltText="Filter MASTER_TAX_CODES1.TAX_CODE column"
                                        HeaderText="ER Master Tax" SortExpression="MASTER_TAX_CODES1.TAX_CODE" UniqueName="MASTER_TAX_CODES1.TAX_CODE"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <InsertItemTemplate>
                                            <telerik:RadComboBox ID="rcbErMasterTaxes" runat="server" DropDownWidth="450px" EmptyMessage="Select"
                                                Width="90%" AutoPostBack="false" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true"
                                                MarkFirstMatch="true" TabIndex="205" 
                                                Filter="StartsWith" DataTextField="tax_code" OnClientItemsRequesting="rcbErMasterTax_OnClientItemsRequesting"
                                                OnClientItemsRequested="rcbErMasterTax_OnClientItemsRequested" OnClientKeyPressing="OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table style=" table-layout:fixed">
                                                        <tr>
                                                            <td  style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblTaxcode" runat="server" Text="Tax code">
                                                                </asp:Label>
                                                            </td>
                                                            <td  style="width: 300px; vertical-align:top">
                                                                <asp:Label ID="lblShortDescription" runat="server" Text="Description">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                          <table style=" table-layout:fixed">
                                                               <tr>
                                                                   <td  style="width: 100px; vertical-align:top" >
                                                                        #= Text #     
                                                                   </td>
                                                                   <td style="width: 300px; vertical-align:top">
                                                                              #= Attributes.description #
                                                                   </td>
                                                                   
                                                              </tr>
                                                            </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="~/wsPayroll.asmx" Method="GetMasterTaxCode">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </InsertItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbErMasterTax" runat="server" 
                                                DropDownWidth="450px" EmptyMessage="Select" Width="90%" AutoPostBack="false"
                                                Filter="StartsWith" TabIndex="205" DataTextField="TAX_CODE" EnableLoadOnDemand="true" OnClientLoad="rcbErMasterTax_OnClientLoad"
                                                ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                                AppendDataBoundItems="true" OnClientKeyPressing="OnClientKeyPressing" 
                                                OnClientItemsRequesting="rcbErMasterTax_OnClientItemsRequesting" OnClientItemsRequested="rcbErMasterTax_OnClientItemsRequested">
                                                <HeaderTemplate>
                                                    <table style=" table-layout:fixed">
                                                        <tr>
                                                            <td  style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblTaxcode" runat="server" Text="Tax code">
                                                                </asp:Label>
                                                            </td>
                                                            <td  style="width: 300px; vertical-align:top">
                                                                <asp:Label ID="lblShortDescription" runat="server" Text="Description">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                          <table style=" table-layout:fixed" >
                                                               <tr>
                                                                   <td align="left" style="width: 100px; vertical-align:top" >
                                                                        #= Text #     
                                                                   </td>
                                                                   <td align="left" style="width: 300px; vertical-align:top">
                                                                              #= Attributes.description #
                                                                   </td>
                                                                   
                                                              </tr>
                                                            </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="~/wsPayroll.asmx" Method="GetMasterTaxCode">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblERMasterTax" runat="server" Text='<%# Eval("MASTER_TAX_CODES1.TAX_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="220px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="EMPLOYEE_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYEE_CONTRIB_FLAG column"
                                        HeaderText="Employee Contrib?" SortExpression="EMPLOYEE_CONTRIB_FLAG" UniqueName="EMPLOYEE_CONTRIB_FLAG"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbEmployeFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("EMPLOYEE_CONTRIB_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbEmplyeFlag_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" >
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbActFlg" runat="server">
                                                <script type="text/javascript">

                                                    function rcbEmplyeFlag_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("EMPLOYEE_CONTRIB_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("EMPLOYEE_CONTRIB_FLAG", args.get_item().get_value(), "StartsWith");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="chkEmployeeContrib" runat="server" Checked='<%# IIf(Eval("EMPLOYEE_CONTRIB_FLAG") = "Y", "True", "False") %>'
                                                TabIndex="206" />
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkEmployeeContrib" runat="server" Checked='<%# IIf(Eval("EMPLOYEE_CONTRIB_FLAG") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="chkEmployeeContrib" runat="server" TabIndex="206" />
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="MASTER_TAX_CODES.TAX_CODE" FilterControlAltText="Filter MASTER_TAX_CODES.TAX_CODE column"
                                        HeaderText="EE Master Tax" SortExpression="MASTER_TAX_CODES.TAX_CODE" UniqueName="MASTER_TAX_CODES.TAX_CODE"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <InsertItemTemplate>
                                            <telerik:RadComboBox ID="rcbEeMasterTaxes" runat="server" HighlightTemplatedItems="true"
                                                TabIndex="207" EnableLoadOnDemand="true" AppendDataBoundItems="true" MarkFirstMatch="true"
                                                OnClientKeyPressing="OnClientKeyPressing" DropDownWidth="450px" EmptyMessage="Select"
                                                Width="90%" AutoPostBack="false" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                 OnClientItemsRequesting="rcbEeMasterTax_OnClientItemsRequesting"
                                                OnClientItemsRequested="rcbEeMasterTax_OnClientItemsRequested">
                                                <HeaderTemplate>
                                                    <table style=" table-layout:fixed">
                                                        <tr>
                                                            <td  style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblTaxcode" runat="server" Text="Tax Code">
                                                                </asp:Label>
                                                            </td>
                                                            <td  style="width: 300px; vertical-align:top">
                                                                <asp:Label ID="lblShortDescription" runat="server" Text="Description">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                          <table style=" table-layout:fixed">
                                                               <tr>
                                                                   <td  style="width: 100px; vertical-align:top" >
                                                                        #= Text #     
                                                                   </td>
                                                                   <td  style="width: 300px; vertical-align:top ">
                                                                              #= Attributes.description #
                                                                   </td>
                                                                   
                                                              </tr>
                                                            </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="~/wsPayroll.asmx" Method="GetMasterTaxCode">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </InsertItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbEeMasterTax" runat="server" 
                                                EnableLoadOnDemand="true" AppendDataBoundItems="true" MarkFirstMatch="true" DropDownWidth="450px"
                                                EmptyMessage="Select" Width="90%" HighlightTemplatedItems="true" AutoPostBack="false" OnClientLoad="rcbEeMasterTax_OnClientLoad"
                                                Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" TabIndex="207" DataTextField="TAX_CODE"
                                                OnClientKeyPressing="OnClientKeyPressing"
                                                OnClientItemsRequesting="rcbEeMasterTax_OnClientItemsRequesting" OnClientItemsRequested="rcbEeMasterTax_OnClientItemsRequested">
                                                <HeaderTemplate>
                                                    <table style=" table-layout:fixed">
                                                        <tr>
                                                            <td style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblTaxcode" runat="server" Text="Tax code">
                                                                </asp:Label>
                                                            </td>
                                                            <td  style="width: 300px; vertical-align:top">
                                                                <asp:Label ID="lblShortDescription" runat="server" Text="Description">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                          <table style=" table-layout:fixed">
                                                               <tr>
                                                                   <td  style="width: 100px; vertical-align:top" >
                                                                        #= Text #     
                                                                   </td>
                                                                   <td  style="width: 300px; vertical-align:top">
                                                                              #= Attributes.description #
                                                                   </td>
                                                                   
                                                              </tr>
                                                            </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="~/wsPayroll.asmx" Method="GetMasterTaxCode">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblEEMasterTax" runat="server" Text='<%# Eval("MASTER_TAX_CODES.TAX_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="220px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TAX_PAYMENT_FREQUENCIES.TAX_PAY_FREQ_CODE"
                                        FilterControlAltText="Filter TAX_PAYMENT_FREQUENCIES.TAX_PAY_FREQ_CODE column"
                                        HeaderText="Pay Frequency" SortExpression="TAX_PAYMENT_FREQUENCIES.TAX_PAY_FREQ_CODE"
                                        UniqueName="TAX_PAYMENT_FREQUENCIES.TAX_PAY_FREQ_CODE" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbPayFrequency" runat="server" DataTextField="TAX_PAY_FREQ_CODE"
                                                SelectedValue='<%# Bind("TAX_PAY_FREQ_ID") %>' DataValueField="TAX_PAY_FREQ_ID"
                                                OnClientDropDownClosed="rcbPayFrequency_OnClientDropDownClosed" Filter="StartsWith"
                                                HighlightTemplatedItems="true" MarkFirstMatch="true" DataSourceID="sdsTaxPaymentFrequencies"
                                                DropDownWidth="430px" OnClientKeyPressing="OnClientKeyPressing" TabIndex="208"
                                                AllowCustomText="true" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select"
                                                OnClientSelectedIndexChanged="rcbPayFrequency_OnClientSelectedIndexChanged">
                                                <HeaderTemplate>
                                                    <table style=" table-layout:fixed">
                                                        <tr>
                                                            <td style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblHdrFrequencyCode" runat="server" Text="Frequency"></asp:Label>
                                                            </td>
                                                            <td style="width: 300px; vertical-align:top">
                                                                <asp:Label ID="lblHdrFrequencyDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table style=" table-layout:fixed">
                                                        <tr>
                                                            <td style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblFrequencyCode" runat="server" SkinID="NoBold" Text='<%# Eval("TAX_PAY_FREQ_CODE") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 300px; vertical-align:top">
                                                                <asp:Label ID="lblFrequencyDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblErrFreq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            </br>
                                            <asp:RequiredFieldValidator ID="rfvPayFrequncy" runat="server" Display="Dynamic"
                                                ForeColor="Red" ControlToValidate="rcbPayFrequency" ValidationGroup="vgTax" ErrorMessage="Please select Pay Frequency"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPayFrequency" runat="server" Text='<%# Eval("TAX_PAYMENT_FREQUENCIES.TAX_PAY_FREQ_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TAX_EIN_NO" FilterControlAltText="Filter TAX_EIN_NO column"
                                        HeaderText="Tax ID" SortExpression="TAX_EIN_NO" UniqueName="TAX_EIN_NO" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbTaxEINNo" runat="server" MaxLength="25" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Text='<%# Bind("TAX_EIN_NO") %>' Width="70%" TabIndex="209">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblErrTax" runat="server" Text="*" ForeColor="Red" SkinID="NoBold"></asp:Label>
                                            <br>
                                            <asp:RequiredFieldValidator ID="rfvTax" runat="server" ForeColor="Red" Display="Dynamic"
                                                ErrorMessage="Please enter Tax ID" ValidationGroup="vgTax" ControlToValidate="rtbTaxEINNo"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTaxEINNo" runat="server" Text='<%# Eval("TAX_EIN_NO") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TAX_RATE" DataType="System.Decimal" FilterControlAltText="Filter TAX_RATE column"
                                        HeaderText="Rate %" SortExpression="TAX_RATE" UniqueName="TAX_RATE" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="EqualTo" FilterControlWidth="60%">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbTaxRate" runat="server" Text='<%# Bind("TAX_RATE") %>'
                                                MaxLength="9" Width="80%" TabIndex="210" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                <NumberFormat DecimalDigits="4" />
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblErrRate" runat="server" Text="*" ForeColor="Red" SkinID="NoBold"></asp:Label>
                                            </br>
                                            <asp:RequiredFieldValidator ID="rfvRate" runat="server" ForeColor="Red" Display="Dynamic"
                                                ErrorMessage="Please enter Rate %" ControlToValidate="rntbTaxRate" ValidationGroup="vgTax"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTaxRate" runat="server" Text='<%# Eval("TAX_RATE") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TAX_RATE_FOR_MASTER_TAX" DataType="System.Decimal"
                                        FilterControlAltText="Filter TAX_RATE_FOR_MASTER_TAX column" HeaderText="Tax Rate2(MT)"
                                        SortExpression="TAX_RATE_FOR_MASTER_TAX" UniqueName="TAX_RATE_FOR_MASTER_TAX"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="60%">
                                        <EditItemTemplate>
                                            <telerik:RadNumericTextBox ID="rntbMasTax" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Text='<%# Bind("TAX_RATE_FOR_MASTER_TAX") %>' MaxLength="9" Width="80%" TabIndex="211">
                                                <NumberFormat DecimalDigits="4" />
                                            </telerik:RadNumericTextBox>
                                              <asp:Label ID="lblErrMasTax" runat="server" Text="*" ForeColor="Red" SkinID="NoBold"></asp:Label>
                                            </br>
                                            <asp:RequiredFieldValidator ID="rfvMasTax" runat="server" ForeColor="Red" Display="Dynamic"
                                                ErrorMessage="Please enter Tax Rate2(MT)" ControlToValidate="rntbMasTax" ValidationGroup="vgTax"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblMasterTax" runat="server" Text='<%#String.Format("{0:n4}", Eval("TAX_RATE_FOR_MASTER_TAX")) %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                        FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                                        UniqueName="EFFECTIVE_DATE" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                        FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpAltKyEffDate" runat="server" TabIndex="3" MaxDate="01-01-3000"
                                                Width="90%" MinDate="01-01-1800" Culture="en-US" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'>
                                                <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    TabIndex="212" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="COMPANY_TAX_STATUS" FilterControlAltText="Filter COMPANY_TAX_STATUS column"
                                        HeaderText="Tax Status" SortExpression="COMPANY_TAX_STATUS" UniqueName="COMPANY_TAX_STATUS"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="100%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbCmpnyTax" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                OnClientSelectedIndexChanged="rcbCmpnyTax_TitleIndexChanged" 
                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" Width="100%" AutoPostBackOnFilter="true"
                                                CurrentFilterFunction="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("COMPANY_TAX_STATUS").CurrentFilterValue %>'>
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="ACTIVE" Value="A" />
                                                    <telerik:RadComboBoxItem Text="INACTIVE" Value="I" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbStatus" runat="server">
                                                <script type="text/javascript">

                                                    function rcbCmpnyTax_TitleIndexChanged(sender, args) {

                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() != "All")
                                                            tableView.filter("COMPANY_TAX_STATUS", args.get_item().get_value(), "EqualTo");
                                                        else
                                                            tableView.filter("COMPANY_TAX_STATUS", args.get_item().get_value(), "NoFilter");
                                                    }

                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbCmpnyTax" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" Width="100%" TabIndex="213"
                                                ChangeTextOnKeyBoardNavigation="true" SelectedValue='<%# Bind("COMPANY_TAX_STATUS") %>'>
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="ACTIVE" Value="A" />
                                                    <telerik:RadComboBoxItem Text="INACTIVE" Value="I" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCmpnyStatus" runat="server" Text='<%# IIf(Eval("COMPANY_TAX_STATUS") = "A", "ACTIVE", "INACTIVE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TAX_EIN_TYPE" FilterControlAltText="Filter TAX_EIN_TYPE column"
                                        HeaderText="Tax Ein Type" SortExpression="TAX_EIN_TYPE" UniqueName="TAX_EIN_TYPE"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="100%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbEinType" runat="server" Filter="StartsWith" HighlightTemplatedItems="true"
                                                MaxLength="1" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                OnClientSelectedIndexChanged="rcbEinType_TitleIndexChanged" 
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" Width="100%" DropDownWidth="140px"
                                                SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("TAX_EIN_TYPE").CurrentFilterValue %>'>
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="APPLIED FOR" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="REGISTERED" Value="N" />
                                                    <telerik:RadComboBoxItem Text="REIMBURSABLE" Value="I" />
                                                    <telerik:RadComboBoxItem Text="SAME AS THE FEIN" Value="F" />
                                                    <telerik:RadComboBoxItem Text="EXEMPT" Value="E" />
                                                    <telerik:RadComboBoxItem Text="COMMON PAY" Value="P" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbClaimAllocationCodes" runat="server">
                                                <script type="text/javascript">

                                                    function rcbEinType_TitleIndexChanged(sender, args) {

                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() != "All")
                                                            tableView.filter("TAX_EIN_TYPE", args.get_item().get_value(), "EqualTo");
                                                        else
                                                            tableView.filter("TAX_EIN_TYPE", args.get_item().get_value(), "NoFilter");
                                                    }

                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbEinType" runat="server" Filter="StartsWith" HighlightTemplatedItems="true"
                                                MaxLength="1" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                ChangeTextOnKeyBoardNavigation="true" TabIndex="214" Width="100%" DropDownWidth="140px"
                                                SelectedValue='<%# Bind("TAX_EIN_TYPE") %>'>
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="APPLIED FOR" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="REGISTERED" Value="N" />
                                                    <telerik:RadComboBoxItem Text="REIMBURSABLE" Value="I" />
                                                    <telerik:RadComboBoxItem Text="SAME AS THE FEIN" Value="F" />
                                                    <telerik:RadComboBoxItem Text="EXEMPT" Value="E" />
                                                    <telerik:RadComboBoxItem Text="COMMON PAY" Value="P" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTaxType" runat="server" Text='<%# IIf(Eval("TAX_EIN_TYPE") = "Y", "APPLIED FOR", IIf(Eval("TAX_EIN_TYPE") = "N", "REGISTERED", IIf(Eval("TAX_EIN_TYPE") = "I", "REIMBURSABLE", IIf(Eval("TAX_EIN_TYPE") = "F", "SAME AS THE FEIN", IIf(Eval("TAX_EIN_TYPE") = "E", "EXEMPT", "COMMON PAY"))))) %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="170px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="EIN_REFERENNCE" FilterControlAltText="Filter EIN_REFERENNCE column"
                                        HeaderText="EIN Reference" SortExpression="EIN_REFERENNCE" UniqueName="EIN_REFERENNCE"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbEinRef" runat="server" MaxLength="25" Style="text-transform: uppercase"
                                                Text='<%# Bind("EIN_REFERENNCE") %>' Width="90%" TabIndex="215" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblEinRef" runat="server" Text='<%# Eval("EIN_REFERENNCE") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="EFT_PASSWORD" FilterControlAltText="Filter EFT_PASSWORD column"
                                        HeaderText="EFT Pwd" SortExpression="EFT_PASSWORD" UniqueName="EFT_PASSWORD"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbEft" runat="server" MaxLength="20" Width="90%" Style="text-transform: uppercase"
                                                Text='<%# Bind("EFT_PASSWORD") %>' TabIndex="216" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblEft" runat="server" Text='<%# Eval("EFT_PASSWORD") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PAYMENT_METHOD" FilterControlAltText="Filter PAYMENT_METHOD column"
                                        HeaderText="Payment Method" SortExpression="PAYMENT_METHOD" UniqueName="PAYMENT_METHOD"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="90%">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbPymntMethod" runat="server" Width="90%" MaxLength="240"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="TitleIndexChanged"
                                                Filter="StartsWith" HighlightTemplatedItems="true" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("PAYMENT_METHOD").CurrentFilterValue %>'
                                                >
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="CHECK" Value="01" />
                                                    <telerik:RadComboBoxItem Text="EFT" Value="11" />
                                                    <telerik:RadComboBoxItem Text="EFT DEBIT" Value="21" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbPymntMethod" runat="server">
                                                <script type="text/javascript">

                                                    function TitleIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() != "All")
                                                            tableView.filter("PAYMENT_METHOD", args.get_item().get_value(), "EqualTo");
                                                        else
                                                            tableView.filter("PAYMENT_METHOD", args.get_item().get_value(), "NoFilter");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbPymntMethod" runat="server" Width="90%" MaxLength="240"
                                                Filter="StartsWith" HighlightTemplatedItems="true" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                SelectedValue='<%# Bind("PAYMENT_METHOD") %>' TabIndex="217">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="CHECK" Value="01" />
                                                    <telerik:RadComboBoxItem Text="EFT" Value="11" />
                                                    <telerik:RadComboBoxItem Text="EFT DEBIT" Value="21" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPaymentMethods" runat="server" Text='<%# IIf(Eval("PAYMENT_METHOD") = "01", "CHECK", IIf(Eval("PAYMENT_METHOD") = "11", "EFT", "EFT DEBIT")) %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL1.GL_NUMBER" FilterControlAltText="Filter CLIENT_PAYROLL_GL1.GL_NUMBER column"
                                        HeaderText="Employer GL" SortExpression="CLIENT_PAYROLL_GL1.GL_NUMBER" UniqueName="CLIENT_PAYROLL_GL1.GL_NUMBER"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbGLNumber" runat="server" DataTextField="GL_NUMBER" SelectedValue='<%# Bind("EMPLOYER_PAY_GL_ID") %>'
                                                DataValueField="PAY_GL_ID" DataSourceID="sdsPayrollEmployerGL" DropDownWidth="450px"
                                                TabIndex="218" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                AllowCustomText="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                                MarkFirstMatch="true" OnClientDropDownClosed="rcbGLNumber_OnClientDropDownClosed"
                                                Width="90%" EmptyMessage="Select" OnClientSelectedIndexChanged="rcbGLNumber_OnClientSelectedIndexChanged">
                                                <HeaderTemplate>
                                                    <table style=" table-layout:fixed">
                                                        <tr>
                                                            <td style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblHdrGLNumber" runat="server" Text="GL Number"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblHdrGLType" runat="server" Text="GL Type"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px; vertical-align:top">
                                                                <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table style=" table-layout:fixed">
                                                        <tr>
                                                            <td style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblitGLNumber" runat="server" SkinID="NoBold" Text='<%# Eval("GL_NUMBER") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblitGLType" runat="server" SkinID="NoBold" Text='<%# Eval("GL_TYPE") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 200px; vertical-align:top">
                                                                <asp:Label ID="lblitDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblEmployerGL" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL1.GL_NUMBER") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL1.DESCRIPTION" FilterControlAltText="Filter CLIENT_PAYROLL_GL1.DESCRIPTION column"
                                        HeaderText="Employer Contribution GL Desc" SortExpression="CLIENT_PAYROLL_GL1.DESCRIPTION"
                                        UniqueName="CLIENT_PAYROLL_GL1.DESCRIPTION" CurrentFilterFunction="StartsWith"
                                        AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblEmployerGLDescription" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_PAYROLL_GL1.DESCRIPTION") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblEmployerGLDescription" runat="server" TabIndex="219" SkinID="NoBold">
                                            </asp:Label>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblEmployerGLDescription" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_PAYROLL_GL1.DESCRIPTION") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.GL_NUMBER" FilterControlAltText="Filter CLIENT_PAYROLL_GL.GL_NUMBER column"
                                        HeaderText="Employee GL" SortExpression="CLIENT_PAYROLL_GL.GL_NUMBER" UniqueName="CLIENT_PAYROLL_GL.GL_NUMBER"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbEmployeeGL" runat="server" DataTextField="GL_NUMBER"
                                                TabIndex="220" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                SelectedValue='<%# Bind("EMPLOYEE_PAY_GL_ID") %>' DataValueField="PAY_GL_ID"
                                                AllowCustomText="true" OnClientDropDownClosed="rcbEmployeeGL_OnClientDropDownClosed"
                                                DataSourceID="sdsPayrollGL" DropDownWidth="450px" EmptyMessage="Select" Width="90%"
                                                OnClientSelectedIndexChanged="rcbEmployeeGL_OnClientSelectedIndexChanged">
                                                <HeaderTemplate>
                                                    <table style=" table-layout:fixed">
                                                        <tr>
                                                            <td style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblHdrEEGLNumber" runat="server" Text="GL Number"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px; vertical-align:top" >
                                                                <asp:Label ID="lblHdrEEGLType" runat="server" Text="GL Type"></asp:Label>
                                                            </td>
                                                            <td style="width: 200px; vertical-align:top" >
                                                                <asp:Label ID="lblHdrEEDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table style=" table-layout: fixed">
                                                        <tr>
                                                            <td  style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblEEGLNumber" runat="server" SkinID="NoBold" Text='<%# Eval("GL_NUMBER") %>'></asp:Label>
                                                            </td>
                                                            <td  style="width: 100px; vertical-align:top">
                                                                <asp:Label ID="lblEEGLType" runat="server" SkinID="NoBold" Text='<%# Eval("GL_TYPE") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 200px; vertical-align:top">
                                                                <asp:Label ID="lblEEDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblEmployeeGL" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.GL_NUMBER") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.DESCRIPTION" FilterControlAltText="Filter CLIENT_PAYROLL_GL.DESCRIPTION column"
                                        HeaderText="Employee Contribution GL Desc" SortExpression="CLIENT_PAYROLL_GL.DESCRIPTION"
                                        UniqueName="CLIENT_PAYROLL_GL.DESCRIPTION" FilterControlWidth="90%" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblEmployeeGLDescription" runat="server" TabIndex="221" Text='<%# Eval("CLIENT_PAYROLL_GL.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblEmployeeGLDescription" runat="server" TabIndex="221" SkinID="NoBold"></asp:Label>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblEmployeeGLDescription" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TAX_PAYMENT_FREQUENCIES.DESCRIPTION" FilterControlAltText="Filter TAX_PAYMENT_FREQUENCIES.DESCRIPTION column"
                                        HeaderText="Tax Payment Freq Description" SortExpression="TAX_PAYMENT_FREQUENCIES.DESCRIPTION"
                                        UniqueName="TAX_PAYMENT_FREQUENCIES.DESCRIPTION" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblTaxPaymentFrequencies" runat="server" TabIndex="222" Text='<%# Eval("TAX_PAYMENT_FREQUENCIES.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblTaxPaymentFrequencies" runat="server" TabIndex="222" Width="100%"
                                                SkinID="NoBold"></asp:Label>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTaxPaymentFrequencies" runat="server" Text='<%# Eval("TAX_PAYMENT_FREQUENCIES.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                        UniqueName="TaxDeleteColumn" ConfirmTextFields="PAYROLL_STATES.STATE_CODE" ConfirmTextFormatString="Are you sure you want to delete this State - {0}?">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                                <EditFormSettings>
                                    <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                    </EditColumn>
                                </EditFormSettings>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsClientTaxInfo" runat="server" DefaultContainerName="PayCostingShiftEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="CLIENT_TAX_INFO" Include="PAYROLL_STATES,TAX_PAYMENT_FREQUENCIES,TAX_TYPE_CODES,CLIENT_PAYROLL_GL,CLIENT_PAYROLL_GL1,MASTER_TAX_CODES,MASTER_TAX_CODES1"
                            OrderBy="CASE WHEN it.payroll_states.state_code IS NULL THEN '11' ELSE  it.payroll_states.state_code END,it.tax_type_codes.tax_typ_code">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdTax" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                                <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="TAX_TYP_ID" DbType="Int32" />
                                <asp:Parameter Name="MASTER_TAX_ID" DbType="Int32" />
                                 <asp:Parameter Name="EE_MASTER_TAX_ID" DbType="Int32" />
                                                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdTax" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                                <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" DefaultValue="N" />
                                <asp:Parameter Name="MASTER_TAX_ID" DbType="Int32" />
                                 <asp:Parameter Name="EE_MASTER_TAX_ID" DbType="Int32" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                        <asp:SqlDataSource ID="sdsStates" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT
                                                  payroll_state_id
                                                , state_code
                                                , state_name
                                        FROM
                                                 payroll_states
                                        ORDER BY
                                                  state_code"></asp:SqlDataSource>
                        <asp:SqlDataSource ID="sdsPayrollGL" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT
                                                    cpg.pay_gl_id
                                                  , cpg.gl_number
                                                  , cpg.gl_type
                                                  , cpg.description
                                                  , cpg.client_pay_info_id
                                            FROM
                                                   client_payroll_gl          cpg
                                            WHERE
                                                   cpg.client_pay_info_id=:P_CLIENT_PAY_INFO_ID AND cpg.gl_type='LIABILITY'
                                            ORDER BY 
                                                     cpg.gl_number">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdTax" Name="P_CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                        <asp:SqlDataSource ID="sdsPayrollEmployerGL" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT
                                                    cpg.pay_gl_id
                                                  , cpg.gl_number
                                                  , cpg.gl_type
                                                  , cpg.description
                                                  , cpg.client_pay_info_id
                                            FROM
                                                   client_payroll_gl          cpg
                                            WHERE
                                                   cpg.client_pay_info_id=:P_CLIENT_PAY_INFO_ID AND cpg.gl_type='EXPENSE'
                                            ORDER BY
                                                    cpg.gl_number">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="hfPayInfoIdTax" Name="P_CLIENT_PAY_INFO_ID" DbType="Int32"
                                    PropertyName="Value" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                        <asp:SqlDataSource ID="sdsTaxPaymentFrequencies" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT
                                                  tax_pay_freq_id
                                                , tax_pay_freq_code
                                                , description
                                        FROM
                                                 tax_payment_frequencies
                                        ORDER BY
                                                    tax_pay_freq_code "></asp:SqlDataSource>
                        <asp:EntityDataSource ID="edsTaxTypeCodes" runat="server" DefaultContainerName="PayCostingShiftEntities"
                             EnableFlattening="False" 
                            EntitySetName="TAX_TYPE_CODES" OrderBy="it.SORT_ORDER">
                        </asp:EntityDataSource>
                    </td>
                </tr>
                <tr>
                    <td>
                      
                     
                        <asp:HiddenField ID="hfTaxID" runat="server" />
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
