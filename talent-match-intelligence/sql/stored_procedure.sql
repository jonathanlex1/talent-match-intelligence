create procedure sp_calculate_talent_match 
    @benchmark_ids varchar(max)
as
begin 
	
    set nocount on ;

    with benchmark_cte as (
        select
        percentile_cont(0.5) within group (order by pauli) over () as benchmark_pauli,
        percentile_cont(0.5) within group (order by iq) over () as benchmark_iq,
        percentile_cont(0.5) within group (order by gtq) over () as benchmark_gtq,
        percentile_cont(0.5) within group (order by tiki) over () as benchmark_tiki,
        percentile_cont(0.5) within group (order by achiever) over () as benchmark_achiever,
        percentile_cont(0.5) within group (order by adaptability) over () as benchmark_adaptability,
        percentile_cont(0.5) within group (order by analytical) over () as benchmark_analytical,
        percentile_cont(0.5) within group (order by arranger) over () as benchmark_arranger,
        percentile_cont(0.5) within group (order by belief) over () as benchmark_belief,
        percentile_cont(0.5) within group (order by command) over () as benchmark_command,
        percentile_cont(0.5) within group (order by communication) over () as benchmark_communication,
        percentile_cont(0.5) within group (order by connectedness) over () as benchmark_connectedness,
        percentile_cont(0.5) within group (order by deliberative) over () as benchmark_deliberative,
        percentile_cont(0.5) within group (order by developer) over () as benchmark_developer,
        percentile_cont(0.5) within group (order by discipline) over () as benchmark_discipline,
        percentile_cont(0.5) within group (order by futuristic) over () as benchmark_futuristic,
        percentile_cont(0.5) within group (order by ideation) over () as benchmark_ideation,
        percentile_cont(0.5) within group (order by relator) over () as benchmark_relator,
        percentile_cont(0.5) within group (order by self_assurance) over () as benchmark_self_assurance,
        percentile_cont(0.5) within group (order by strategic) over () as benchmark_strategic,
        percentile_cont(0.5) within group (order by woo) over () as benchmark_woo,
        percentile_cont(0.5) within group (order by papi_a) over () as benchmark_papi_a,
        percentile_cont(0.5) within group (order by papi_c) over () as benchmark_papi_c,
        percentile_cont(0.5) within group (order by papi_d) over () as benchmark_papi_d,
        percentile_cont(0.5) within group (order by papi_e) over () as benchmark_papi_e,
        percentile_cont(0.5) within group (order by papi_i) over () as benchmark_papi_i,
        percentile_cont(0.5) within group (order by papi_l) over () as benchmark_papi_l,
        percentile_cont(0.5) within group (order by papi_p) over () as benchmark_papi_p,
        percentile_cont(0.5) within group (order by papi_s) over () as benchmark_papi_s,
        percentile_cont(0.5) within group (order by papi_t) over () as benchmark_papi_t,
        percentile_cont(0.5) within group (order by papi_z) over () as benchmark_papi_z,
        percentile_cont(0.5) within group (order by disc_compliance) over () as benchmark_disc_compliance,
        percentile_cont(0.5) within group (order by disc_dominance) over () as benchmark_disc_dominance,
        percentile_cont(0.5) within group (order by disc_influence) over () as benchmark_disc_influence,
        percentile_cont(0.5) within group (order by disc_steadiness) over () as benchmark_disc_steadiness,
        percentile_cont(0.5) within group (order by mbti_extraversion) over () as benchmark_mbti_extraversion,
        percentile_cont(0.5) within group (order by mbti_introversion) over () as benchmark_mbti_introversion,
        percentile_cont(0.5) within group (order by mbti_intuition) over () as benchmark_mbti_intuition
        from tv_tgv_pivot 
        where cast(employee_id as varchar(50)) in (select ltrim(rtrim(value)) from string_split(@benchmark_ids, ','))
    ), 
    -- CTE untuk menghitung match rate per TV pada tiap employee
    tv_match_rate as (
        select p.employee_id, 
        coalesce((p.pauli/nullif(b.benchmark_pauli, 0)) * 100, 0) as pauli_match, 
        coalesce((p.iq/ nullif(b.benchmark_iq, 0)) * 100, 0) as iq_match,
        coalesce((p.gtq/nullif(b.benchmark_gtq, 0)) * 100, 0) as gtq_match,
        coalesce((p.tiki/nullif(b.benchmark_tiki,0)) * 100, 0) as tiki_match,
        coalesce((p.achiever/nullif(b.benchmark_achiever, 0)) * 100, 0) as achiever_match,
        coalesce((p.adaptability/nullif(b.benchmark_adaptability, 0)) * 100, 0) as adaptability_match,
        coalesce((p.analytical/nullif(b.benchmark_analytical, 0)) * 100,0) as analytical_match,
        coalesce((p.arranger/nullif(b.benchmark_arranger, 0)) * 100, 0) as arranger_match,
        coalesce((p.belief/nullif(b.benchmark_belief,0)) * 100, 0) as belief_match,
        coalesce((p.command/nullif(b.benchmark_command,0)) * 100, 0) as command_match,
        coalesce((p.communication/nullif(b.benchmark_communication, 0)) * 100,0) as communication_match,
        coalesce((p.connectedness/nullif(b.benchmark_connectedness, 0)) * 100, 0) as connectedness_match,
        coalesce((p.deliberative/nullif(b.benchmark_deliberative, 0)) * 100, 0) as deliberative_match,
        coalesce((p.developer/nullif(b.benchmark_developer, 0)) * 100, 0) as developer_match,
        coalesce((p.discipline/nullif(b.benchmark_discipline, 0)) * 100, 0) as discipline_match,
        coalesce((p.futuristic/nullif(b.benchmark_futuristic, 0)) * 100, 0) as futuristic_match,
        coalesce((p.ideation/nullif(b.benchmark_ideation, 0)) * 100, 0) as ideation_match,
        coalesce((p.relator/nullif(b.benchmark_relator, 0)) * 100, 0) as relator_match,
        coalesce((p.self_assurance/nullif(b.benchmark_self_assurance, 0)) * 100, 0) as self_assurance_match,
        coalesce((p.strategic/nullif(b.benchmark_strategic, 0)) * 100, 0) as strategic_match,
        coalesce((p.woo/nullif(b.benchmark_woo, 0)) * 100, 0) as woo_match,
        coalesce((p.papi_a/nullif(b.benchmark_papi_a, 0)) * 100, 0) as papi_a_match,
        coalesce((p.papi_c/nullif(b.benchmark_papi_c, 0)) * 100, 0) as papi_c_match,
        coalesce((p.Papi_d/nullif(b.benchmark_papi_d, 0)) * 100, 0) as papi_d_match,
        coalesce((p.papi_e/nullif(b.benchmark_papi_e, 0)) * 100, 0) as papi_e_match,
        coalesce((p.papi_i/nullif(b.benchmark_papi_i, 0)) * 100, 0) as papi_i_match,
        coalesce((p.papi_l/nullif(b.benchmark_papi_l, 0)) * 100, 0) as papi_l_match,
        coalesce((p.papi_s/nullif(b.benchmark_papi_s, 0)) * 100, 0) as papi_s_match,
        coalesce((p.papi_t/nullif(b.benchmark_papi_t, 0)) * 100, 0) as papi_t_match,
        coalesce((p.papi_p/nullif(b.benchmark_papi_p, 0)) * 100, 0) as papi_p_match,
        coalesce((p.papi_z/nullif(b.benchmark_papi_z, 0)) * 100, 0) as papi_z_match,
        coalesce((p.disc_compliance/nullif(b.benchmark_disc_compliance, 0)) * 100, 0) as disc_compliance_match,
        coalesce((p.disc_dominance/nullif(b.benchmark_disc_dominance, 0)) * 100, 0) as disc_dominance_match,
        coalesce((p.disc_influence/nullif(b.benchmark_disc_influence, 0)) * 100, 0) as disc_influence_match,
        coalesce((p.disc_steadiness/nullif(b.benchmark_disc_steadiness, 0)) * 100, 0) as disc_steadiness_match,
        coalesce((p.mbti_extraversion/nullif(b.benchmark_mbti_extraversion, 0)) * 100, 0) as mbti_extraversion_match,
        coalesce((p.mbti_Introversion/nullif(b.benchmark_mbti_Introversion, 0)) * 100, 0) as mbti_introversion_match,
        coalesce((p.mbti_Intuition/nullif(b.benchmark_mbti_Intuition, 0)) * 100, 0) as mbti_Intuition_match
        from tv_tgv_pivot p
        cross join (select top 1 * from benchmark_cte) b
    ),
    tgv_match_rate as (
        select 
        employee_id, 
        (coalesce(pauli_match, 0) + coalesce(papi_a_match, 0) + coalesce(achiever_match, 0))/3 as motivation_and_drive,
        (coalesce(mbti_extraversion_match, 0) + coalesce(mbti_introversion_match, 0) + coalesce(disc_dominance_match, 0) + coalesce(papi_l_match, 0) + coalesce(papi_p_match, 0) + coalesce(arranger_match, 0) + coalesce(command_match, 0) +  coalesce(self_assurance_match, 0) + coalesce(developer_match, 0))/9 as leadership_and_influence,
        (coalesce(mbti_Intuition_match, 0) + coalesce(papi_z_match, 0) + coalesce(futuristic_match, 0) + coalesce(ideation_match, 0))/4 as creativity_and_innovation_orientation,
        (coalesce(disc_steadiness_match, 0) + coalesce(papi_t_match, 0) + coalesce(papi_e_match, 0) + coalesce(ideation_match, 0) + coalesce(woo_match, 0))/5 as social_orientation_and_collaboration,
        (coalesce(disc_influence_match, 0) + coalesce(papi_s_match, 0) + coalesce(communication_match, 0) + coalesce(adaptability_match, 0))/4 as adaptability_and_stress_tolerance	,
        (coalesce(disc_compliance_match, 0) + coalesce(papi_c_match, 0) + coalesce(papi_d_match, 0) + coalesce(deliberative_match, 0) + coalesce(discipline_match, 0))/5 as conscientiousness_and_reliability,
        (coalesce(gtq_match, 0) + coalesce(tiki_match, 0) + coalesce(iq_match, 0) + coalesce(papi_i_match, 0) + coalesce(connectedness_match, 0) + coalesce(analytical_match, 0) + coalesce(strategic_match, 0))/7 as cognitive_complexity_and_problem_solving,
        (coalesce(belief_match, 0)) as cultural_and_values_urgency
        from tv_match_rate

    ),
    final_match_rate as (
        select 
        employee_id,
        (coalesce(motivation_and_drive, 0) + 
        coalesce(leadership_and_influence, 0) + 
        coalesce(creativity_and_innovation_orientation, 0) + 
        coalesce(social_orientation_and_collaboration, 0) +
        coalesce(adaptability_and_stress_tolerance, 0) + 
        coalesce(conscientiousness_and_reliability, 0) + 
        coalesce(cognitive_complexity_and_problem_solving, 0) + 
        coalesce(cultural_and_values_urgency, 0))/8 as final_match_rate	
        from tgv_match_rate

    )
    
	insert into dbo.talent_match_results (
        employee_id,
        fullname,
        directorate,
        position,
        grade,
        motivation_and_drive,
        leadership_and_influence,
        creativity_and_innovation_orientation,
        social_orientation_and_collaboration,
        adaptability_and_stress_tolerance,
        conscientiousness_and_reliability,
        cognitive_complexity_and_problem_solving,
        cultural_and_values_urgency,
        final_match_rate
    )
    select 
        e.employee_id,
        e.fullname,
        e.directorate,
        e.position,
        e.grade,
        g.motivation_and_drive,
        g.leadership_and_influence,
        g.creativity_and_innovation_orientation,
        g.social_orientation_and_collaboration,
        g.adaptability_and_stress_tolerance,
        g.conscientiousness_and_reliability,
        g.cognitive_complexity_and_problem_solving,
        g.cultural_and_values_urgency,
        f.final_match_rate
    from employees e
    join tgv_match_rate g on e.employee_id = g.employee_id
    join final_match_rate f on e.employee_id = f.employee_id;

end;

exec sp_calculate_talent_match @benchmark_ids = 'EMP101906';


