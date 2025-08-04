codeunit 83000 "MFC-CI01 Event Subscriber"
{
    trigger OnRun()
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"Coupling Record Buffer", OnAfterInsertEvent, '', false, false)]
    local procedure OnAfterInsertEvent(RunTrigger: Boolean; var Rec: Record "Coupling Record Buffer")
    begin
        IF Not RunTrigger and (Rec."NAV Table ID" = Database::"Default Dimension") then begin
            Rec."Sync Action" := Rec."Sync Action"::"To Integration Table";
            Rec.Modify();
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Coupling Record Buffer", OnBeforeModifyEvent, '', false, false)]
    local procedure OnBeforeModifyEvent(RunTrigger: Boolean; var Rec: Record "Coupling Record Buffer")
    begin
        IF Not RunTrigger and (Rec."NAV Table ID" = Database::"Default Dimension") then begin
            Rec."Sync Action" := Rec."Sync Action"::"To Integration Table";
            //Rec.Modify();
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CRM Setup Defaults", 'OnBeforeGetDefaultDirection', '', false, false)]
    local procedure OnBeforeGetDefaultDirection(NAVTableId: Integer; var DefaultDirection: Option; var IsHandled: Boolean)
    Var
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        case NAVTableID of
            DATABASE::"Default Dimension":
                Begin
                    DefaultDirection := IntegrationTableMapping.Direction::ToIntegrationTable;
                    IsHandled := true;
                End;
        End;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CRM Setup Defaults", 'OnGetCDSTableNo', '', false, false)]
    local procedure HandleOnGetCDSTableNo(BCTableNo: Integer; var CDSTableNo: Integer; var handled: Boolean)
    begin
        if BCTableNo = DATABASE::"Default Dimension" then begin
            CDSTableNo := DATABASE::"CDS mfc_DefaultDimension";
            handled := true;
        end;
        if BCTableNo = DATABASE::"Dimension" then begin
            CDSTableNo := DATABASE::"CDS mfc_Dimension";
            handled := true;
        end;
        if BCTableNo = DATABASE::"Dimension Value" then begin
            CDSTableNo := DATABASE::"CDS mfc_DimensionValue";
            handled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Lookup CRM Tables", 'OnLookupCRMTables', '', true, true)]
    local procedure HandleOnLookupCRMTables(CRMTableID: Integer; NAVTableId: Integer; SavedCRMId: Guid; var CRMId: Guid; IntTableFilter: Text; var Handled: Boolean)
    begin
        if CRMTableID = Database::"CDS mfc_DefaultDimension" then Handled := LookupCDSmfc_DefaultDimension(SavedCRMId, CRMId, IntTableFilter);
        if CRMTableID = Database::"CDS mfc_Dimension" then Handled := LookupCDSmfc_Dimension(SavedCRMId, CRMId, IntTableFilter);
        if CRMTableID = Database::"CDS mfc_DimensionValue" then Handled := LookupCDSmfc_DimensionValue(SavedCRMId, CRMId, IntTableFilter);
        if CRMTableID = Database::"CDS mfc_OrderRequest" then Handled := LookupCDSmfc_OrderRequest(SavedCRMId, CRMId, IntTableFilter);
    end;

    local procedure LookupCDSmfc_DefaultDimension(SavedCRMId: Guid; var CRMId: Guid; IntTableFilter: Text): Boolean
    var
        CDSDefaultDimension: Record "CDS mfc_DefaultDimension";
        OriginalCDSDefDim: Record "CDS mfc_DefaultDimension";
        CDSmfcDefaultDimensions: Page "MFC-CI01 CDS DefaultDimensions";
    begin
        if not IsNullGuid(CRMId) then begin
            if CDSDefaultDimension.Get(CRMId) then CDSmfcDefaultDimensions.SetRecord(CDSDefaultDimension);
            if not IsNullGuid(SavedCRMId) then if OriginalCDSDefDim.Get(SavedCRMId) then CDSmfcDefaultDimensions.SetCurrentlyCoupledCDSDefaultDim(OriginalCDSDefDim);
        end;
        CDSDefaultDimension.SetView(IntTableFilter);
        CDSmfcDefaultDimensions.SetTableView(CDSDefaultDimension);
        CDSmfcDefaultDimensions.LookupMode(true);
        if CDSmfcDefaultDimensions.RunModal() = ACTION::LookupOK then begin
            CDSmfcDefaultDimensions.GetRecord(CDSDefaultDimension);
            CRMId := CDSDefaultDimension.mfc_DefaultDimensionId;
            exit(true);
        end;
        exit(false);
    end;

    local procedure LookupCDSmfc_Dimension(SavedCRMId: Guid; var CRMId: Guid; IntTableFilter: Text): Boolean
    var
        CDSDimension: Record "CDS mfc_Dimension";
        OriginalCDSDim: Record "CDS mfc_Dimension";
        CDSmfcDimensions: Page "MFC-CI01 CDS mfcDimensions";
    begin
        if not IsNullGuid(CRMId) then begin
            if CDSDimension.Get(CRMId) then CDSmfcDimensions.SetRecord(CDSDimension);
            if not IsNullGuid(SavedCRMId) then if OriginalCDSDim.Get(SavedCRMId) then CDSmfcDimensions.SetCurrentlyCoupledCDSDimension(OriginalCDSDim);
        end;
        CDSDimension.SetView(IntTableFilter);
        CDSmfcDimensions.SetTableView(CDSDimension);
        CDSmfcDimensions.LookupMode(true);
        if CDSmfcDimensions.RunModal() = ACTION::LookupOK then begin
            CDSmfcDimensions.GetRecord(CDSDimension);
            CRMId := CDSDimension.mfc_DimensionId;
            exit(true);
        end;
        exit(false);
    end;

    local procedure LookupCDSmfc_DimensionValue(SavedCRMId: Guid; var CRMId: Guid; IntTableFilter: Text): Boolean
    var
        CDSDimensionValue: Record "CDS mfc_DimensionValue";
        OriginalCDSDimValue: Record "CDS mfc_DimensionValue";
        CDSmfcDimensionValues: Page "MFC-CI01 CDS DimensionValues";
    begin
        if not IsNullGuid(CRMId) then begin
            if CDSDimensionValue.Get(CRMId) then CDSmfcDimensionValues.SetRecord(CDSDimensionValue);
            if not IsNullGuid(SavedCRMId) then if OriginalCDSDimValue.Get(SavedCRMId) then CDSmfcDimensionValues.SetCurrentlyCoupledCDSDimensionValue(OriginalCDSDimValue);
        end;
        CDSDimensionValue.SetView(IntTableFilter);
        CDSmfcDimensionValues.SetTableView(CDSDimensionValue);
        CDSmfcDimensionValues.LookupMode(true);
        if CDSmfcDimensionValues.RunModal() = ACTION::LookupOK then begin
            CDSmfcDimensionValues.GetRecord(CDSDimensionValue);
            CRMId := CDSDimensionValue.mfc_DimensionValueId;
            exit(true);
        end;
        exit(false);
    end;

    local procedure LookupCDSmfc_OrderRequest(SavedCRMId: Guid; var CRMId: Guid; IntTableFilter: Text): Boolean
    var
        CDSOrderRequest: Record "CDS mfc_OrderRequest";
        OriginalCDSOrderRequest: Record "CDS mfc_OrderRequest";
        CDSSORList: Page "MFC-CI01 CDS SOR List";
    begin
        if not IsNullGuid(CRMId) then begin
            if CDSOrderRequest.Get(CRMId) then CDSSORList.SetRecord(CDSOrderRequest);
            if not IsNullGuid(SavedCRMId) then if OriginalCDSOrderRequest.Get(SavedCRMId) then CDSSORList.SetCurrentlyCoupledCDSDefaultDim(OriginalCDSOrderRequest);
        end;
        CDSOrderRequest.SetView(IntTableFilter);
        CDSSORList.SetTableView(CDSOrderRequest);
        CDSSORList.LookupMode(true);
        if CDSSORList.RunModal() = ACTION::LookupOK then begin
            CDSSORList.GetRecord(CDSOrderRequest);
            CRMId := CDSOrderRequest.mfc_OrderRequestId;
            exit(true);
        end;
        exit(false);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CRM Setup Defaults", 'OnAddEntityTableMapping', '', true, true)]
    local procedure HandleOnAddEntityTableMapping(var TempNameValueBuffer: Record "Name/Value Buffer" temporary);
    var
        CRMSetupDefaults: Codeunit "CRM Setup Defaults";
    begin
        CRMSetupDefaults.AddEntityTableMapping('mfc_defaultdimension', DATABASE::"Default Dimension", TempNameValueBuffer);
        CRMSetupDefaults.AddEntityTableMapping('mfc_defaultdimension', DATABASE::"CDS mfc_DefaultDimension", TempNameValueBuffer);
        CRMSetupDefaults.AddEntityTableMapping('mfc_dimension', DATABASE::"Dimension", TempNameValueBuffer);
        CRMSetupDefaults.AddEntityTableMapping('mfc_dimension', DATABASE::"CDS mfc_Dimension", TempNameValueBuffer);
        CRMSetupDefaults.AddEntityTableMapping('mfc_dimensionvalue', DATABASE::"Dimension Value", TempNameValueBuffer);
        CRMSetupDefaults.AddEntityTableMapping('mfc_dimensionvalue', DATABASE::"CDS mfc_DimensionValue", TempNameValueBuffer);
        CRMSetupDefaults.AddEntityTableMapping('mfc_orderrequest', DATABASE::"Sales Header", TempNameValueBuffer);
        CRMSetupDefaults.AddEntityTableMapping('mfc_orderrequest', DATABASE::"CDS mfc_OrderRequest", TempNameValueBuffer);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CDS Integration Mgt.", 'OnHasCompanyIdField', '', false, false)]
    local procedure HandleOnHasCompanyIdField(TableId: Integer; var HasField: Boolean)
    begin
        if TableId = Database::"CDS mfc_DefaultDimension" then HasField := true;
        if TableId = Database::"CDS mfc_Dimension" then HasField := true;
        if TableId = Database::"CDS mfc_DimensionValue" then HasField := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CRM Integration Management", 'OnIsIntegrationRecordChild', '', false, false)]
    local procedure OnIsIntegrationRecordChild(TableID: Integer; var Handled: Boolean; var ReturnValue: Boolean)
    begin
        IF TableID = Database::"Dimension Value" then Begin
            Handled := True;
            ReturnValue := False;
        End
    end;
    // [EventSubscriber(ObjectType::Codeunit, Codeunit::"CRM Int. Table. Subscriber", 'OnFindNewValueForCoupledRecordPK', '', false, false)]
    // local procedure OnFindNewValueForCoupledRecordPK(IntegrationTableMapping: Record "Integration Table Mapping"; SourceFieldRef: FieldRef; DestinationFieldRef: FieldRef; var NewValue: Variant; var IsValueFound: Boolean)
    // var
    //     OriginalDestinationFieldValue: Variant;
    //     SourceValue: Text;
    //     EmptyGuid: Guid;
    // begin
    //     OriginalDestinationFieldValue := DestinationFieldRef.Value();
    //     if DestinationFieldRef.Name() = 'mfc_DimensionCode' then begin
    //         NewValue := OriginalDestinationFieldValue;
    //         IsValueFound := true;
    //         //NeedsConversion := false;
    //         exit;
    //     end;
    // end;
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Integration Record Synch.", 'OnTransferFieldData', '', false, false)]
    local procedure OnTransferFieldData(SourceFieldRef: FieldRef; DestinationFieldRef: FieldRef; var NewValue: Variant; var IsValueFound: Boolean; var NeedsConversion: Boolean)
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
        SourceValue: Integer;
        SourceRecordCode: Code[20];
        Customer: Record Customer;
        DimensionValue: Record "Dimension Value";
        cdsMfcDefDim: Record "CDS mfc_DefaultDimension";
        DestRecordId: RecordId;
        RecRef: RecordRef;
        MyFieldRef: FieldRef;
    //SourceName: Text;
    Begin
        //SourceName := SourceFieldRef.Caption;
        SourceValue := SourceFieldRef.Record().Number();
        case SourceFieldRef.Record().Number() of
            Database::"Dimension Value":
                begin
                    IF (SourceFieldRef.Number <> 2) OR (SourceFieldRef.Number <> 4) then Exit;
                    SourceFieldRef.Record().SetTable(DimensionValue);
                    SourceRecordCode := DimensionValue."Dimension Code";
                    if DimensionValue.Get(SourceRecordCode, SourceFieldRef.Value()) then
                        if CRMIntegrationRecord.FindIDFromRecordID(DimensionValue.RecordId, NewValue) then begin
                            IsValueFound := true;
                            NeedsConversion := false;
                            Exit;
                        end;
                end;
            Database::"CDS mfc_DefaultDimension":
                Begin
                    IF SourceFieldRef.Number <> 42 then exit;
                    SourceFieldRef.Record().SetTable(cdsMfcDefDim);
                    IF CRMIntegrationRecord.FindRecordIDFromID(SourceFieldRef.Value(), Database::"Dimension Value", DestRecordId) then
                        IF RecRef.Get(DestRecordId) then Begin
                            MyFieldRef := RecRef.Field(1);
                            SourceRecordCode := MyFieldRef.Value;
                            MyFieldRef := RecRef.Field(2);
                            NewValue := MyFieldRef.Value;
                            DimensionValue.Get(SourceRecordCode, NewValue);
                            IsValueFound := true;
                            NeedsConversion := false;
                            Exit;
                        End;
                End;
        End;
    end;

    [EventSubscriber(ObjectType::Table, Database::Dimension, 'OnAfterDeleteEvent', '', false, false)]
    local procedure DeleteCouplingOnAfterDeleteDimension(var Rec: Record Dimension; RunTrigger: Boolean)
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
    begin
        if Rec.IsTemporary() then exit;
        CRMIntegrationRecord.SetCurrentKey("Integration ID");
        CRMIntegrationRecord.SetRange("Integration ID", Rec.SystemId);
        if CRMIntegrationRecord.FindFirst() then CRMIntegrationRecord.Delete();
    end;

    [EventSubscriber(ObjectType::Table, Database::"Dimension Value", 'OnAfterDeleteEvent', '', false, false)]
    local procedure DeleteCouplingOnAfterDeleteDimensionValue(var Rec: Record "Dimension Value"; RunTrigger: Boolean)
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
    begin
        if Rec.IsTemporary() then exit;
        CRMIntegrationRecord.SetCurrentKey("Integration ID");
        CRMIntegrationRecord.SetRange("Integration ID", Rec.SystemId);
        if CRMIntegrationRecord.FindFirst() then CRMIntegrationRecord.Delete();
    end;

    [EventSubscriber(ObjectType::Table, Database::"Default Dimension", 'OnAfterDeleteEvent', '', false, false)]
    local procedure DeleteCouplingOnAfterDeleteDefDimension(var Rec: Record "Default Dimension"; RunTrigger: Boolean)
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
    begin
        if Rec.IsTemporary() then exit;
        CRMIntegrationRecord.SetCurrentKey("Integration ID");
        CRMIntegrationRecord.SetRange("Integration ID", Rec.SystemId);
        if CRMIntegrationRecord.FindFirst() then CRMIntegrationRecord.Delete();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CRM Int. Table. Subscriber", 'OnFindNewValueForCoupledRecordPK', '', false, false)]
    local procedure OnFindNewValueForCoupledRecordPK(IntegrationTableMapping: Record "Integration Table Mapping"; SourceFieldRef: FieldRef; DestinationFieldRef: FieldRef; var NewValue: Variant; var IsValueFound: Boolean)
    begin
        if CheckifDimensionValue(SourceFieldRef, DestinationFieldRef, IntegrationTableMapping) then IsValueFound := FindNewValueForCoupledRecordPK(IntegrationTableMapping, SourceFieldRef, DestinationFieldRef, NewValue);
        //if CheckifDimensionValue(SourceFieldRef, DestinationFieldRef, IntegrationTableMapping) then
    end;

    procedure CheckifDimensionValue(SourceFieldRef: FieldRef; DestinationFieldRef: FieldRef; var IntegrationTableMapping: Record "Integration Table Mapping"): Boolean
    var
        SourceTableID: Integer;
        DestinationTableID: Integer;
        Direction: Integer;
        MappingMustBeSetForGUIDFieldErr: Label 'Table %1 must be mapped to table %2 to transfer value between fields %3  and %4.', Comment = '%1 and %2 are table IDs, %3 and %4 are field captions.';
    begin
        //SourceTableID := GetFieldRelation(SourceFieldRef);
        DestinationTableID := GetFieldRelation(DestinationFieldRef);
        IF DestinationTableID = Database::"CDS mfc_DimensionValue" then Exit(true);
        IF DestinationTableID = Database::"Dimension Value" then Exit(true);
    end;

    procedure CheckifDefDimension(SourceFieldRef: FieldRef; DestinationFieldRef: FieldRef; var IntegrationTableMapping: Record "Integration Table Mapping"): Boolean
    var
        // SourceTableID: Integer;
        DestinationTableID: Integer;
    // Direction: Integer;
    // MappingMustBeSetForGUIDFieldErr: Label 'Table %1 must be mapped to table %2 to transfer value between fields %3  and %4.', Comment = '%1 and %2 are table IDs, %3 and %4 are field captions.';
    begin
        // SourceTableID := GetFieldRelation(SourceFieldRef);
        DestinationTableID := GetFieldRelation(DestinationFieldRef);
        IF DestinationTableID = Database::"CDS mfc_DefaultDimension" then Exit(true);
    end;

    local procedure GetFieldRelation(FldRef: FieldRef) TableID: Integer
    var
    // DefDimension: Record "Default Dimension";
    // Dimension: Record Dimension;
    // RecRef: RecordRef;
    begin
        TableID := FldRef.Relation();
        // if TableID = 0 then begin
        //     RecRef := FldRef.Record();
        //     case RecRef.Number of
        //         Database::"Default Dimension":
        //             begin
        //                 RecRef.SetTable(DefDimension);
        //                 TableID := GetFieldRelation(DefDimension, FldRef.Number);
        //                 RecRef.Close();
        //             end;
        //         Database::"Dimension":
        //             begin
        //                 RecRef.SetTable(Dimension);
        //                 TableID := GetFieldRelation(Dimension, FldRef.Number);
        //                 RecRef.Close();
        //             end;
        //     end;
        // OnAfterGetFieldRelation(RecRef, FldRef, TableID);
    end;

    local procedure GetFieldRelation(DefDimension: Record "Default Dimension"; FieldId: Integer) TableID: Integer;
    begin
        case FieldId of
            DefDimension.FieldNo("No."):
                TableID := Database::Customer;
            DefDimension.FieldNo("Dimension Code"):
                TableID := Database::Dimension;
            DefDimension.FieldNo("Dimension Value Code"):
                TableID := Database::"Dimension Value";
        end;
    end;

    local procedure GetFieldRelation(Dimension: Record Dimension; FieldId: Integer) TableID: Integer;
    begin
        case FieldId of
            Dimension.FieldNo(Code):
                TableID := Database::Dimension;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CRM Synch. Helper", 'OnAfterGetFieldRelation', '', false, false)]
    local procedure OnAfterGetFieldRelation(RecRef: RecordRef; FldRef: FieldRef; var TableID: Integer)
    var
        DefDimension: Record "Default Dimension";
    begin
        if TableID = 0 then begin
            case RecRef.Number of
                Database::"Default Dimension":
                    begin
                        RecRef.SetTable(DefDimension);
                        TableID := GetFieldRelation(DefDimension, FldRef.Number);
                        RecRef.Close();
                    end;
            end;
        end;
    end;

    local procedure FindNewValueForCoupledRecordPK(IntegrationTableMapping: Record "Integration Table Mapping"; SourceFieldRef: FieldRef; DestinationFieldRef: FieldRef; var NewValue: Variant) IsValueFound: Boolean
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
        CRMSynchHelper: Codeunit "CRM Synch. Helper";
        CRMProductName: Codeunit "CRM Product Name";
        RecID: RecordID;
        CRMID: Guid;
        RecordMustBeCoupledErr: Label '%1 %2 must be coupled to a record in %3.', Comment = '%1 =field caption, %2 = field value, %3 - product name ';
    begin
        //OnFindNewValueForCoupledRecordPK(IntegrationTableMapping, SourceFieldRef, DestinationFieldRef, NewValue, IsValueFound);
        if IsValueFound then exit(true);
        if CRMSynchHelper.FindNewValueForSpecialMapping(SourceFieldRef, NewValue) then exit(true);
        case IntegrationTableMapping.Direction of
            IntegrationTableMapping.Direction::ToIntegrationTable:
                if Format(SourceFieldRef.Value()) = '' then begin
                    NewValue := CRMID; // Blank GUID
                    IsValueFound := true;
                end
                else begin
                    if FindRecordIDByPK(IntegrationTableMapping."Table ID", SourceFieldRef.Value(), RecID) then if CRMIntegrationRecord.FindIDFromRecordID(RecID, NewValue) then exit(true);
                    if CRMSynchHelper.IsClearValueOnFailedSync(SourceFieldRef, DestinationFieldRef) then begin
                        NewValue := CRMID;
                        exit(true);
                    end;
                    Error(RecordMustBeCoupledErr, SourceFieldRef.Caption(), SourceFieldRef.Value(), CRMProductName.CDSServiceName());
                end;
            IntegrationTableMapping.Direction::FromIntegrationTable:
                begin
                    CRMID := SourceFieldRef.Value();
                    if IsNullGuid(CRMID) then begin
                        NewValue := '';
                        IsValueFound := true;
                    end
                    else begin
                        if CRMIntegrationRecord.FindRecordIDFromID(CRMID, IntegrationTableMapping."Table ID", RecID) then if FindPKByRecordID(RecID, NewValue) then exit(true);
                        if CRMSynchHelper.IsClearValueOnFailedSync(DestinationFieldRef, SourceFieldRef) then begin
                            NewValue := '';
                            exit(true);
                        end;
                        Error(RecordMustBeCoupledErr, SourceFieldRef.Caption(), CRMID, PRODUCTNAME.Short());
                    end;
                end;
        end;
    end;

    procedure FindRecordIDByPK(TableID: Integer; PrimaryKey: Variant; var RecID: RecordID) Found: Boolean
    var
        RecordRef: RecordRef;
        FieldRef: FieldRef;
        KeyRef: KeyRef;
    begin
        RecordRef.Open(TableID);
        KeyRef := RecordRef.KeyIndex(1);
        FieldRef := KeyRef.FieldIndex(KeyRef.FieldCount);
        FieldRef.SetRange(PrimaryKey);
        Found := RecordRef.FindFirst();
        RecID := RecordRef.RecordId();
        RecordRef.Close();
    end;

    procedure FindPKByRecordID(RecID: RecordID; var PrimaryKey: Variant) Found: Boolean
    var
        RecordRef: RecordRef;
        KeyRef: KeyRef;
        FieldRef: FieldRef;
    begin
        if RecID.TableNo() = 0 then exit;
        Found := RecordRef.Get(RecID);
        KeyRef := RecordRef.KeyIndex(1);
        FieldRef := KeyRef.FieldIndex(KeyRef.FieldCount);
        PrimaryKey := FieldRef.Value();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CRM Setup Defaults", 'OnBeforeGetNameFieldNo', '', false, false)]
    local procedure OnBeforeGetNameFieldNo(TableId: Integer; var FieldNo: Integer)
    var
        Dimension: Record Dimension;
        DimensionValue: Record "Dimension Value";
        mfcDimension: Record "CDS mfc_Dimension";
        mfcDimensionvalue: Record "CDS mfc_DimensionValue";
        mfcOrderRequest: Record "CDS mfc_OrderRequest";
    begin
        case TableID of
            DATABASE::Dimension:
                FieldNo := Dimension.FieldNo(Name);
            DATABASE::"Dimension Value":
                FieldNo := DimensionValue.FieldNo(Name);
            DATABASE::"CDS mfc_Dimension":
                FieldNo := mfcDimension.FieldNo(mfc_DimensionName);
            DATABASE::"CDS mfc_DimensionValue":
                FieldNo := mfcDimensionvalue.FieldNo(mfc_DimensionValueName);
            DATABASE::"CDS mfc_OrderRequest":
                FieldNo := mfcOrderRequest.FieldNo(mfc_SORNumber);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Approval Document Line", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterTransferlinestoArtWork(var Rec: Record "Approval Document Line"; RunTrigger: Boolean)
    var
        SalesLine: Record "Sales Line";
        ArtworkHeader: Record "Approval Document Header";
    begin
        IF Rec.IsTemporary then exit;
        ArtworkHeader.Get(Rec."Document Type", Rec."No.");
        IF not SalesLine.Get(SalesLine."Document Type"::"Blanket Order", ArtworkHeader."Drop Shipping No.", Rec."Line No.") then exit;
        // Rec."MFC-CI01 FrontDecorationMethod" := SalesLine."MFC-CI01 FrontDecorationMethod";
        // Rec."MFC-CI01 BackDecorationMethod" := SalesLine."MFC-CI01 BackDecorationMethod";
        // Rec."MFC-CI01 TopDecorationMethod" := SalesLine."MFC-CI01 TopDecorationMethod";
        // Rec."MFC-CI01 BottomDecorationMethod" := SalesLine."MFC-CI01 BottomDecorationMethod";
        // Rec."MFC-CI01 LeftDecorationMethod" := SalesLine."MFC-CI01 LeftDecorationMethod";
        // Rec."MFC-CI01 RightDecorationMethod" := SalesLine."MFC-CI01 RightDecorationMethod";
        //SreenivasDL04-Aug-2025++
        //Rec."MFC-CI01 Colorfill":=SalesLine."MFC-CI01 Colorfill";
        Rec.Colorfills := SalesLine."MFC-CI01 Colorfill";
        //SreenivasDL04-Aug-2025--
        Rec."MFC-CI01 Decoration Location" := SalesLine."MFC-CI01 Decoration Location";
        Rec."MFC-CI01 Decoration Method" := SalesLine."MFC-CI01 Decoration Method";
        Rec."MFC-CI01 Colorfill Location" := SalesLine."MFC-CI01 Colorfill Location";
        Rec."MFC-CI01 Bevel Location" := SalesLine."MFC-CI01 Bevel Location";
        Rec."Special Instructions" := Copystr(SalesLine.GetPersonalizationInformation(), 1, 250);
        Rec.Modify();
    end;

    [EventSubscriber(ObjectType::Table, Database::"Approval Document Line", 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAfterModifyEvent(var Rec: Record "Approval Document Line"; var xRec: Record "Approval Document Line"; RunTrigger: Boolean)
    var
        ApprovalHeader: Record "Approval Document Header";
        DSOHeader: Record "Sales Header";
        DSOComment: Record "Sales Comment Line";
        LineNo: Integer;
        PlaceholderTxt: Label ' : %1', Comment = '%1=Method';
    begin
        IF (Not RunTrigger) or Rec.IsTemporary() then Exit;
        if ApprovalHeader.Get(Rec."Document Type", rec."No.") then begin
            if DSOHeader.Get(DSOHeader."Document Type"::"Blanket Order", ApprovalHeader."Drop Shipping No.") then begin
                // Carry over any comments
                DSOComment.Reset();
                DSOComment.SetRange("Document Type", DSOHeader."Document Type");
                DSOComment.SetRange("No.", DSOHeader."No.");
                DSOComment.SetRange("Document Line No.", Rec."Line No.");
                DSOComment.SetRange("Print on Assembly Order", true);
                DSOComment.DeleteAll();
                DSOComment.Reset();
                DSOComment.SetRange("Document Type", DSOHeader."Document Type");
                DSOComment.SetRange("No.", DSOHeader."No.");
                DSOComment.SetRange("Document Line No.", Rec."Line No.");
                IF DSOComment.FindLast() then
                    LineNo := 10000 + DSOComment."Line No."
                else
                    LineNo := 10000;
                DSOComment.Init();
                DSOComment.Validate("Document Type", DSOHeader."Document Type");
                DSOComment.Validate("No.", DSOHeader."No.");
                DSOComment.Validate("Document Line No.", rec."Line No.");
                DSOComment.Validate("Print on Assembly Order", true);
                /*
                                if Rec.Width <> 0 then begin
                                    DSOComment.Validate("Line No.", LineNo);
                                    LineNo += 10000;
                                    DSOComment.Validate(Comment, StrSubstNo('Width: %1', Rec.Width));
                                    DSOComment.Insert();
                                end;
                                if Rec.Height <> 0 then begin
                                    DSOComment.Validate("Line No.", LineNo);
                                    LineNo += 10000;
                                    DSOComment.Validate(Comment, StrSubstNo('Height: %1', Rec.Height));
                                    DSOComment.Insert();
                                end;
                                if Rec."Artwork Area Height" <> '' then begin
                                    DSOComment.Validate("Line No.", LineNo);
                                    LineNo += 10000;
                                    DSOComment.Validate(Comment, StrSubstNo('Artwork Area Height: %1', Rec."Artwork Area Height"));
                                    DSOComment.Insert();
                                end;
                                if Rec."Artwork Area Width" <> '' then begin
                                    DSOComment.Validate("Line No.", LineNo);
                                    LineNo += 10000;
                                    DSOComment.Validate(Comment, StrSubstNo('Artwork Area Width: %1', Rec."Artwork Area Width"));
                                    DSOComment.Insert();
                                end;
                */
                if Rec."Locations of Decorations" <> '' then begin
                    DSOComment.Validate("Line No.", LineNo);
                    LineNo += 10000;
                    DSOComment.Validate(Comment, StrSubstNo('Locations of Decorations: %1', Rec."Locations of Decorations"));
                    DSOComment.Insert();
                end;
                if Rec."Decoration Method" <> '' then begin
                    DSOComment.Validate("Line No.", LineNo);
                    LineNo += 10000;
                    DSOComment.Validate(Comment, StrSubstNo('Decoration Method: %1', Rec."Decoration Method"));
                    DSOComment.Insert();
                end;
                if Rec.Colorfills <> '' then begin
                    DSOComment.Validate("Line No.", LineNo);
                    LineNo += 10000;
                    DSOComment.Validate(Comment, StrSubstNo('Colorfills: %1', Rec.Colorfills));
                    DSOComment.Insert();
                end;
                if Rec."Special Instructions" <> '' then begin
                    DSOComment.Validate("Line No.", LineNo);
                    LineNo += 10000;
                    DSOComment.Validate(Comment, StrSubstNo('Special Instructions: %1', Rec."Special Instructions"));
                    DSOComment.Insert();
                end;
                //New Comments
                IF Rec."MFC-CI01 Colorfill" <> '' then Begin
                    DSOComment.Comment := Rec.fieldCaption("MFC-CI01 Colorfill") + StrSubstNo(PlaceholderTxt, copystr(Rec."MFC-CI01 Colorfill", 1, MaxStrLen(DSOComment.Comment) - 18));
                    LineNo += 10000;
                    DSOComment."Line No." := LineNo;
                    DSOComment.Insert();
                    IF StrLen(Rec."MFC-CI01 Colorfill") > 80 then begin
                        DSOComment.Comment := copystr(Rec."MFC-CI01 Colorfill", 81, StrLen(Rec."MFC-CI01 Colorfill"));
                        LineNo += 10000;
                        DSOComment."Line No." := LineNo;
                        DSOComment.Insert();
                    end
                end;
                IF Rec."MFC-CI01 Decoration Method" <> '' then Begin
                    DSOComment.Comment := Rec.fieldCaption("MFC-CI01 Decoration Method") + StrSubstNo(PlaceholderTxt, copystr(Rec."MFC-CI01 Decoration Method", 1, MaxStrLen(DSOComment.Comment) - 26));
                    LineNo += 10000;
                    DSOComment."Line No." := LineNo;
                    DSOComment.Insert();
                    IF StrLen(Rec."MFC-CI01 Decoration Method") > 80 then begin
                        DSOComment.Comment := copystr(Rec."MFC-CI01 Decoration Method", 81, StrLen(Rec."MFC-CI01 Decoration Method"));
                        LineNo += 10000;
                        DSOComment."Line No." := LineNo;
                        DSOComment.Insert();
                    end
                end;
                IF Rec."MFC-CI01 Decoration Location" <> '' then Begin
                    DSOComment.Comment := Rec.fieldCaption("MFC-CI01 Decoration Location") + StrSubstNo(PlaceholderTxt, copystr(Rec."MFC-CI01 Decoration Location", 1, MaxStrLen(DSOComment.Comment) - 28));
                    LineNo += 10000;
                    DSOComment."Line No." := LineNo;
                    DSOComment.Insert();
                    IF StrLen(Rec."MFC-CI01 Decoration Location") > 80 then begin
                        DSOComment.Comment := copystr(Rec."MFC-CI01 Decoration Location", 81, StrLen(Rec."MFC-CI01 Decoration Location"));
                        LineNo += 10000;
                        DSOComment."Line No." := LineNo;
                        DSOComment.Insert();
                    end
                end;
                IF Rec."MFC-CI01 Colorfill Location" <> '' then Begin
                    DSOComment.Comment := Rec.fieldCaption("MFC-CI01 Colorfill Location") + StrSubstNo(PlaceholderTxt, copystr(Rec."MFC-CI01 Colorfill Location", 1, MaxStrLen(DSOComment.Comment) - 27));
                    LineNo += 10000;
                    DSOComment."Line No." := LineNo;
                    DSOComment.Insert();
                    IF StrLen(Rec."MFC-CI01 Colorfill Location") > 80 then begin
                        DSOComment.Comment := copystr(Rec."MFC-CI01 Colorfill Location", 81, StrLen(Rec."MFC-CI01 Colorfill Location"));
                        LineNo += 10000;
                        DSOComment."Line No." := LineNo;
                        DSOComment.Insert();
                    end
                end;
                IF Rec."MFC-CI01 Bevel Location" <> '' then Begin
                    DSOComment.Comment := Rec.fieldCaption("MFC-CI01 Bevel Location") + StrSubstNo(PlaceholderTxt, copystr(Rec."MFC-CI01 Bevel Location", 1, MaxStrLen(DSOComment.Comment) - 23));
                    LineNo += 10000;
                    DSOComment."Line No." := LineNo;
                    DSOComment.Insert();
                    IF StrLen(Rec."MFC-CI01 Bevel Location") > 80 then begin
                        DSOComment.Comment := copystr(Rec."MFC-CI01 Bevel Location", 81, StrLen(Rec."MFC-CI01 Bevel Location"));
                        LineNo += 10000;
                        DSOComment."Line No." := LineNo;
                        DSOComment.Insert();
                    end
                end;
            end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Approval Document Header", 'OnAfterValidateEvent', 'Drop Shipping No.', false, false)]
    local procedure TBL_OnAfterValidateEvent_90000(var Rec: Record "Approval Document Header"; var xRec: Record "Approval Document Header"; CurrFieldNo: Integer)
    var
        SalesHeader: Record "Sales Header";
    begin
        IF Rec.IsTemporary then exit;
        IF not SalesHeader.Get(SalesHeader."Document Type"::"Blanket Order", Rec."Drop Shipping No.") then exit;
        Rec.Validate("Production Date", SalesHeader."Production Date");
        Rec.Validate("Project Reference", SalesHeader."Project Reference");
        Rec.Modify();
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnAfterValidateEvent', 'Blanket Sales Order No.', false, false)]
    local procedure TBL_36_OnAfterValidateEvent_50013(var Rec: Record "Sales Header"; var xRec: Record "Sales Header"; CurrFieldNo: Integer)
    var
        SalesHeader: Record "Sales Header";
    begin
        IF Rec.IsTemporary then exit;
        IF not SalesHeader.Get(SalesHeader."Document Type"::"Blanket Order", Rec."Blanket Sales Order No.") then exit;
        Rec.Validate("MFC-CI01 CRM Quote No.", SalesHeader."MFC-CI01 CRM Quote No.");
        Rec.Validate("MFC-CI01 CRM SOR No.", SalesHeader."MFC-CI01 CRM SOR No.");
        Rec.Modify();
    end;

    [EventSubscriber(ObjectType::Table, Database::"Collected Sales Invoice", 'OnAfterInsertEvent', '', false, false)]
    local procedure TBL_50000_OnAfterInsertEvent(var Rec: Record "Collected Sales Invoice"; RunTrigger: Boolean)
    var
        SalesHeader: Record "Sales Header";
    begin
        IF Rec.IsTemporary then exit;
        IF not SalesHeader.Get(SalesHeader."Document Type"::"Blanket Order", Rec."Blanket Sales Order No.") then exit;
        Rec.Validate("MFC-CI01 CRM Quote No.", SalesHeader."MFC-CI01 CRM Quote No.");
        Rec.Validate("MFC-CI01 CRM SOR No.", SalesHeader."MFC-CI01 CRM SOR No.");
        Rec.Modify();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CRM Integration Table Synch.", 'OnBeforeUpdateTableMappingModifiedOn', '', false, false)]
    local procedure OnBeforeUpdateTableMappingModifiedOn(var IntegrationTableMapping: Record "Integration Table Mapping"; ModifiedOn: array[2] of DateTime; var IsHandled: Boolean)
    var
        DateType: Option ,Integration,Local;
    begin
        IF (IntegrationTableMapping.Name = Uppercase('CustDifDim-CDDEFDim')) OR (IntegrationTableMapping.Name = Uppercase('CONTACT')) then Begin
            //IF IntSyncjob.Next(-1) <> 0 then;
            IsHandled := True;
            IntegrationTableMapping."Synch. Modified On Filter" := CreateDateTime(Today, 000001T);
            //if ModifiedOn[DateType::Local] > IntegrationTableMapping."Synch. Int. Tbl. Mod. On Fltr." then
            IntegrationTableMapping."Synch. Int. Tbl. Mod. On Fltr." := CreateDateTime(Today, 000001T);
            IntegrationTableMapping.Modify(true);
        End
    End;
    // OnBeforeUpdateTableMappingModifiedOn(IntegrationTableMapping, LatestModifiedOn, IsHandled);
    // Default Dimension Table Start >>
    [EventSubscriber(ObjectType::table, 352, 'OnBeforeInsertEvent', '', true, true)]
    local procedure DefaultDimInsert(VAR Rec: Record "Default Dimension"; RunTrigger: Boolean)
    var
        GLSetup: Record "General Ledger Setup";
    begin
        IF not RunTrigger then Exit;
        GLSetup.GET();
        iF Rec."Table ID" = Database::Customer then Begin
            Case Rec."Dimension Code" OF
                GLSetup."Shortcut Dimension 3 Code":
                    UpdateCustGlobalDimCode(3, Rec."No.", Rec."Dimension Value Code");
                GLSetup."Shortcut Dimension 4 Code":
                    UpdateCustGlobalDimCode(4, Rec."No.", Rec."Dimension Value Code");
                GLSetup."Shortcut Dimension 5 Code":
                    UpdateCustGlobalDimCode(5, Rec."No.", Rec."Dimension Value Code");
                GLSetup."Shortcut Dimension 6 Code":
                    UpdateCustGlobalDimCode(6, Rec."No.", Rec."Dimension Value Code");
                GLSetup."Shortcut Dimension 7 Code":
                    UpdateCustGlobalDimCode(7, Rec."No.", Rec."Dimension Value Code");
                GLSetup."Shortcut Dimension 8 Code":
                    UpdateCustGlobalDimCode(8, Rec."No.", Rec."Dimension Value Code");
            End;
        End;
    end;

    [EventSubscriber(ObjectType::Table, 352, 'OnBeforeModifyEvent', '', true, true)]
    local procedure DefaultDimModify(VAR Rec: Record "Default Dimension"; VAR xRec: Record "Default Dimension"; RunTrigger: Boolean)
    var
        GLSetup: Record "General Ledger Setup";
    begin
        IF not RunTrigger then Exit;
        GLSetup.GET();
        iF Rec."Table ID" = Database::Customer then Begin
            Case Rec."Dimension Code" OF
                GLSetup."Shortcut Dimension 3 Code":
                    UpdateCustGlobalDimCode(3, Rec."No.", Rec."Dimension Value Code");
                GLSetup."Shortcut Dimension 4 Code":
                    UpdateCustGlobalDimCode(4, Rec."No.", Rec."Dimension Value Code");
                GLSetup."Shortcut Dimension 5 Code":
                    UpdateCustGlobalDimCode(5, Rec."No.", Rec."Dimension Value Code");
                GLSetup."Shortcut Dimension 6 Code":
                    UpdateCustGlobalDimCode(6, Rec."No.", Rec."Dimension Value Code");
                GLSetup."Shortcut Dimension 7 Code":
                    UpdateCustGlobalDimCode(7, Rec."No.", Rec."Dimension Value Code");
                GLSetup."Shortcut Dimension 8 Code":
                    UpdateCustGlobalDimCode(8, Rec."No.", Rec."Dimension Value Code");
            End;
        End;
    end;

    [EventSubscriber(ObjectType::Table, 352, 'OnBeforeDeleteEvent', '', true, true)]
    local procedure DefaultDimDelete(VAR Rec: Record "Default Dimension"; RunTrigger: Boolean)
    var
        GLSetup: Record "General Ledger Setup";
    begin
        IF not RunTrigger then Exit;
        GLSetup.GET;
        iF Rec."Table ID" = Database::Customer then Begin
            Case Rec."Dimension Code" OF
                GLSetup."Shortcut Dimension 3 Code":
                    UpdateCustGlobalDimCode(3, Rec."No.", '');
                GLSetup."Shortcut Dimension 4 Code":
                    UpdateCustGlobalDimCode(4, Rec."No.", '');
                GLSetup."Shortcut Dimension 5 Code":
                    UpdateCustGlobalDimCode(5, Rec."No.", '');
                GLSetup."Shortcut Dimension 6 Code":
                    UpdateCustGlobalDimCode(6, Rec."No.", '');
                GLSetup."Shortcut Dimension 7 Code":
                    UpdateCustGlobalDimCode(7, Rec."No.", '');
                GLSetup."Shortcut Dimension 8 Code":
                    UpdateCustGlobalDimCode(8, Rec."No.", '');
            End;
        End;
    end;

    local procedure UpdateCustGlobalDimCode(GlobalDimCodeNo: Integer; CustNo: Code[20]; NewDimValue: Code[20])
    var
        Cust: Record Customer;
    begin
        if Cust.Get(CustNo) then begin
            case GlobalDimCodeNo of
                3:
                    Cust."Shortcut Dimension 3 Code" := NewDimValue;
                4:
                    Cust."Shortcut Dimension 4 Code" := NewDimValue;
                5:
                    Cust."Shortcut Dimension 5 Code" := NewDimValue;
                6:
                    Cust."Shortcut Dimension 6 Code" := NewDimValue;
                7:
                    Cust."Shortcut Dimension 7 Code" := NewDimValue;
                8:
                    Cust."Shortcut Dimension 8 Code" := NewDimValue;
            end;
            Cust.Modify(true);
        end;
    end;
}
