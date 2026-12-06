--
-- PostgreSQL database dump
--

\restrict xPKs4bf81cR0lRQS9UrqQZ5fh3YQNhfepeII3zzIzvstg3gxfBW9fHl8n98Ov99

-- Dumped from database version 16.16
-- Dumped by pg_dump version 16.16

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: dispensing; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dispensing (
    dispenseid integer NOT NULL,
    pharmacistname character varying(50) NOT NULL,
    dispensedate date NOT NULL,
    quantitydispensed integer NOT NULL,
    dispensestatus character varying(20) NOT NULL,
    CONSTRAINT dispensing_quantitydispensed_check CHECK ((quantitydispensed > 0))
);


--
-- Name: doctor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.doctor (
    doctorid character(9) NOT NULL,
    licensenum character varying(20) NOT NULL,
    firstname character varying(50) NOT NULL,
    lastname character varying(50) NOT NULL,
    specialty character varying(50) NOT NULL,
    phone character varying(15) NOT NULL,
    email character varying(50) NOT NULL
);


--
-- Name: drawn_from; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.drawn_from (
    dispenseid integer NOT NULL,
    inventoryid integer NOT NULL
);


--
-- Name: fridgemed; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.fridgemed (
    medicationcode integer NOT NULL,
    temprange character varying(20) NOT NULL,
    fridgeid character varying(20) NOT NULL
);


--
-- Name: medication; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.medication (
    medicationcode integer NOT NULL,
    medname character varying(50) NOT NULL,
    dosage character varying(50) NOT NULL,
    form character varying(50) NOT NULL,
    storagelocation character varying(50) NOT NULL,
    inventoryid integer NOT NULL
);


--
-- Name: medwarehouse; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.medwarehouse (
    inventoryid integer NOT NULL,
    quantityinstock integer NOT NULL,
    minimumthreshold integer NOT NULL,
    batchnumber character varying(50) NOT NULL,
    expirationdate date NOT NULL,
    CONSTRAINT chk_medwarehouse_threshold CHECK ((minimumthreshold > 0)),
    CONSTRAINT medwarehouse_quantityinstock_check CHECK ((quantityinstock >= 0))
);


--
-- Name: patient; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.patient (
    id character(9) NOT NULL,
    firstname character varying(50) NOT NULL,
    lastname character varying(50) NOT NULL,
    dateofbirth date NOT NULL,
    gender character varying(10) DEFAULT 'Female'::character varying NOT NULL,
    phone character varying(15) NOT NULL,
    address character varying(100) NOT NULL,
    wardid integer NOT NULL,
    CONSTRAINT patient_gender_check CHECK (((gender)::text = ANY (ARRAY[('Male'::character varying)::text, ('Female'::character varying)::text])))
);


--
-- Name: prescription; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prescription (
    prescriptioncode integer NOT NULL,
    dateissued date NOT NULL,
    doseinstructions character varying(255) NOT NULL,
    quantityrequested integer NOT NULL,
    urgencystatus character varying(20) NOT NULL,
    status character varying(20) NOT NULL,
    patientid character varying(9) NOT NULL,
    doctorid character varying(20) NOT NULL,
    dispenseid integer,
    medicationcode integer NOT NULL,
    CONSTRAINT chk_prescription_status CHECK (((status)::text = ANY (ARRAY[('Pending'::character varying)::text, ('Active'::character varying)::text, ('Completed'::character varying)::text, ('Cancelled'::character varying)::text]))),
    CONSTRAINT prescription_quantityrequested_check CHECK ((quantityrequested > 0))
);


--
-- Name: regularmed; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.regularmed (
    medicationcode integer NOT NULL
);


--
-- Name: specialmed; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.specialmed (
    medicationcode integer NOT NULL,
    safecode character varying(50) NOT NULL
);


--
-- Name: ward; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ward (
    wardid integer NOT NULL,
    floor integer NOT NULL,
    wardtype character varying(50) NOT NULL,
    capacity integer NOT NULL,
    headnumid character(9) NOT NULL,
    phone character varying(15) NOT NULL,
    CONSTRAINT ward_capacity_check CHECK ((capacity > 0)),
    CONSTRAINT ward_floor_check CHECK (((floor > '-7'::integer) AND (floor < 10)))
);


--
-- Name: dispensing dispensing_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dispensing
    ADD CONSTRAINT dispensing_pkey PRIMARY KEY (dispenseid);


--
-- Name: doctor doctor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.doctor
    ADD CONSTRAINT doctor_pkey PRIMARY KEY (doctorid);


--
-- Name: drawn_from drawn_from_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drawn_from
    ADD CONSTRAINT drawn_from_pkey PRIMARY KEY (dispenseid, inventoryid);


--
-- Name: fridgemed fridgemed_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fridgemed
    ADD CONSTRAINT fridgemed_pkey PRIMARY KEY (medicationcode);


--
-- Name: medication medication_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medication
    ADD CONSTRAINT medication_pkey PRIMARY KEY (medicationcode);


--
-- Name: medwarehouse medwarehouse_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medwarehouse
    ADD CONSTRAINT medwarehouse_pkey PRIMARY KEY (inventoryid);


--
-- Name: patient patient_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patient
    ADD CONSTRAINT patient_pkey PRIMARY KEY (id);


--
-- Name: prescription prescription_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescription
    ADD CONSTRAINT prescription_pkey PRIMARY KEY (prescriptioncode);


--
-- Name: regularmed regularmed_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.regularmed
    ADD CONSTRAINT regularmed_pkey PRIMARY KEY (medicationcode);


--
-- Name: specialmed specialmed_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.specialmed
    ADD CONSTRAINT specialmed_pkey PRIMARY KEY (medicationcode);


--
-- Name: medwarehouse uq_medwarehouse_batch; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medwarehouse
    ADD CONSTRAINT uq_medwarehouse_batch UNIQUE (batchnumber);


--
-- Name: ward ward_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ward
    ADD CONSTRAINT ward_pkey PRIMARY KEY (wardid);


--
-- Name: idx_dispensing_status_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dispensing_status_date ON public.dispensing USING btree (dispensestatus, dispensedate);


--
-- Name: idx_prescription_issued_ym; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prescription_issued_ym ON public.prescription USING btree (EXTRACT(year FROM dateissued), EXTRACT(month FROM dateissued));


--
-- Name: idx_prescription_medication; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prescription_medication ON public.prescription USING btree (medicationcode);


--
-- Name: drawn_from drawn_from_dispenseid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drawn_from
    ADD CONSTRAINT drawn_from_dispenseid_fkey FOREIGN KEY (dispenseid) REFERENCES public.dispensing(dispenseid);


--
-- Name: drawn_from drawn_from_inventoryid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drawn_from
    ADD CONSTRAINT drawn_from_inventoryid_fkey FOREIGN KEY (inventoryid) REFERENCES public.medwarehouse(inventoryid);


--
-- Name: fridgemed fridgemed_medicationcode_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fridgemed
    ADD CONSTRAINT fridgemed_medicationcode_fkey FOREIGN KEY (medicationcode) REFERENCES public.medication(medicationcode);


--
-- Name: medication medication_inventoryid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medication
    ADD CONSTRAINT medication_inventoryid_fkey FOREIGN KEY (inventoryid) REFERENCES public.medwarehouse(inventoryid);


--
-- Name: patient patient_wardid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patient
    ADD CONSTRAINT patient_wardid_fkey FOREIGN KEY (wardid) REFERENCES public.ward(wardid);


--
-- Name: prescription prescription_dispenseid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescription
    ADD CONSTRAINT prescription_dispenseid_fkey FOREIGN KEY (dispenseid) REFERENCES public.dispensing(dispenseid);


--
-- Name: prescription prescription_doctorid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescription
    ADD CONSTRAINT prescription_doctorid_fkey FOREIGN KEY (doctorid) REFERENCES public.doctor(doctorid);


--
-- Name: prescription prescription_medicationcode_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescription
    ADD CONSTRAINT prescription_medicationcode_fkey FOREIGN KEY (medicationcode) REFERENCES public.medication(medicationcode);


--
-- Name: prescription prescription_patientid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prescription
    ADD CONSTRAINT prescription_patientid_fkey FOREIGN KEY (patientid) REFERENCES public.patient(id);


--
-- Name: regularmed regularmed_medicationcode_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.regularmed
    ADD CONSTRAINT regularmed_medicationcode_fkey FOREIGN KEY (medicationcode) REFERENCES public.medication(medicationcode);


--
-- Name: specialmed specialmed_medicationcode_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.specialmed
    ADD CONSTRAINT specialmed_medicationcode_fkey FOREIGN KEY (medicationcode) REFERENCES public.medication(medicationcode);


--
-- PostgreSQL database dump complete
--

\unrestrict xPKs4bf81cR0lRQS9UrqQZ5fh3YQNhfepeII3zzIzvstg3gxfBW9fHl8n98Ov99

