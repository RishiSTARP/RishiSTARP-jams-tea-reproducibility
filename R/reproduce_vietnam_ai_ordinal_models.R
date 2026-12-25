#!/usr/bin/env Rscript
# Reproduce the Vietnam AI-recommendation ordinal CFA and SEM.
# Exact source model: 8-factor ordinal WLSMV CFA (theta, std.lv=TRUE);
# 7-factor comparison; SEM with nlminb and BFGS; full optimizer diagnostics.
# No respondent values are changed, imputed, or synthesized. PC4 is excluded
# because the source dataset documentation says it was removed from the final model.

options(stringsAsFactors = FALSE, warn = 1)
set.seed(20261219)

required <- c("readxl", "lavaan", "semTools", "psych", "readr")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Missing packages: ", paste(missing, collapse = ", "),
                          ". Run R/install_pinned_packages.R first.")
suppressPackageStartupMessages(invisible(lapply(required, library, character.only = TRUE)))

expected <- c(readxl="1.6.0", lavaan="0.7.4", psych="2.6.9")
record_only <- c("semTools", "readr")
actual <- vapply(names(expected), function(p) as.character(utils::packageVersion(p)), character(1))
versions <- data.frame(package=names(expected), expected=unname(expected),
                       actual=unname(actual), match=unname(actual)==unname(expected))
args <- commandArgs(trailingOnly=TRUE)
if (length(args) < 2L) stop("Usage: Rscript --vanilla R/reproduce_vietnam_ai_ordinal_models.R input.xlsx output_dir")
input <- normalizePath(args[[1]], mustWork=TRUE)
out <- args[[2]]
dir.create(out, recursive=TRUE, showWarnings=FALSE)
out <- normalizePath(out, mustWork=TRUE)
write_csv <- function(x, f) readr::write_csv(as.data.frame(x), file.path(out,f), na="")
capture_fit <- function(fun) {
  warns <- character()
  obj <- tryCatch(withCallingHandlers(fun(), warning=function(w) {
    warns <<- c(warns, conditionMessage(w)); invokeRestart("muffleWarning")
  }), error=function(e) e)
  list(object=obj, warnings=unique(warns),
       error=if (inherits(obj,"error")) conditionMessage(obj) else NA_character_)
}
fit_measures <- function(fit) {
  x <- tryCatch(lavaan::fitMeasures(fit), error=function(e) numeric())
  keys <- c("chisq","df","pvalue","cfi","tli","rmsea","srmr",
            "chisq.scaled","df.scaled","pvalue.scaled","cfi.scaled",
            "tli.scaled","rmsea.scaled","cfi.robust","tli.robust","rmsea.robust")
  as.list(setNames(vapply(keys, function(k) if (k %in% names(x)) unname(x[[k]]) else NA_real_,
                         numeric(1)), keys))
}
min_eigen <- function(x) {
  if (is.null(x) || !is.matrix(x) || any(!is.finite(x))) return(NA_real_)
  tryCatch(min(eigen((x+t(x))/2, symmetric=TRUE, only.values=TRUE)$values),
           error=function(e) NA_real_)
}

# Read the first worksheet and normalize punctuation in item names.
dat <- as.data.frame(readxl::read_excel(input, sheet=1, .name_repair="unique"))
names(dat) <- gsub("[^A-Za-z0-9]", "", enc2utf8(names(dat)))
if (!"ID" %in% names(dat)) stop("Source workbook has no ID column.")
dat <- dat[!is.na(dat$ID), , drop=FALSE]
if (anyDuplicated(dat$ID)) stop("Duplicate respondent IDs found.")
for (i in 1:4) {
  pairs <- c(paste0("AILit",i),paste0("AIL",i),
             paste0("Tcog",i),paste0("T_cog",i),
             paste0("Taff",i),paste0("T_aff",i))
  if (pairs[1] %in% names(dat) && !(pairs[2] %in% names(dat))) names(dat)[names(dat)==pairs[1]] <- pairs[2]
  if (pairs[3] %in% names(dat) && !(pairs[4] %in% names(dat))) names(dat)[names(dat)==pairs[3]] <- pairs[4]
  if (pairs[5] %in% names(dat) && !(pairs[6] %in% names(dat))) names(dat)[names(dat)==pairs[5]] <- pairs[6]
}
constructs <- list(
  ContentRelevance=paste0("CR",1:4),
  Personalization=paste0("PP",1:4),
  PerceivedTransparency=paste0("PT",1:4),
  CognitiveAITrust=paste0("T_cog",1:4),
  AffectiveAITrust=paste0("T_aff",1:4),
  AILiteracy=paste0("AIL",1:4),
  PrivacyConcern=paste0("PC",1:3),
  PurchaseIntention=paste0("PI",1:4)
)
items <- unlist(constructs, use.names=FALSE)
missing_items <- setdiff(items,names(dat))
if (length(missing_items)) stop("Missing indicators: ",paste(missing_items,collapse=", "))
if (nrow(dat)!=437L) stop("Expected N=437 after excluding blank IDs; found N=",nrow(dat))
for (v in items) dat[[v]] <- suppressWarnings(as.numeric(dat[[v]]))
X <- as.matrix(dat[items])
if (anyNA(X) || any(!is.finite(X)) || !all(X %in% 1:7)) {
  stop("The 31 specified indicators must be complete, finite integer responses from 1 to 7; no imputation is performed.")
}
if (!all(versions$match)) {
  write_csv(versions,"R_package_version_check.csv")
  stop("Pinned R package versions do not match; inspect R_package_version_check.csv. No exact-version run claimed.")
}
write_csv(versions,"R_package_version_check.csv")
write_csv(data.frame(source=basename(input),n=nrow(dat),unique_IDs=length(unique(dat$ID)),
                     indicators=length(items),missing_cells=sum(is.na(X)),
                     minimum=min(X),maximum=max(X),PC4_excluded=TRUE),
          "source_data_audit.csv")
item_audit <- do.call(rbind,lapply(items,function(v) {
  fr <- tabulate(dat[[v]],nbins=7L)
  data.frame(item=v,n=length(dat[[v]]),mean=mean(dat[[v]]),sd=sd(dat[[v]]),
             min=min(dat[[v]]),max=max(dat[[v]]),unique_values=length(unique(dat[[v]])),
             empty_categories=sum(fr==0),frequencies=paste0(1:7,":",fr,collapse=";"))
}))
write_csv(item_audit,"AI_Item_Category_Audit.csv")

model8 <- '
 ContentRelevance =~ CR1 + CR2 + CR3 + CR4
 Personalization =~ PP1 + PP2 + PP3 + PP4
 PerceivedTransparency =~ PT1 + PT2 + PT3 + PT4
 CognitiveAITrust =~ T_cog1 + T_cog2 + T_cog3 + T_cog4
 AffectiveAITrust =~ T_aff1 + T_aff2 + T_aff3 + T_aff4
 AILiteracy =~ AIL1 + AIL2 + AIL3 + AIL4
 PrivacyConcern =~ PC1 + PC2 + PC3
 PurchaseIntention =~ PI1 + PI2 + PI3 + PI4
'
model7 <- '
 ContentRelevance =~ CR1 + CR2 + CR3 + CR4
 Personalization =~ PP1 + PP2 + PP3 + PP4
 PerceivedTransparency =~ PT1 + PT2 + PT3 + PT4
 GeneralAITrust =~ T_cog1 + T_cog2 + T_cog3 + T_cog4 + T_aff1 + T_aff2 + T_aff3 + T_aff4
 AILiteracy =~ AIL1 + AIL2 + AIL3 + AIL4
 PrivacyConcern =~ PC1 + PC2 + PC3
 PurchaseIntention =~ PI1 + PI2 + PI3 + PI4
'
fit_cfa <- function(model,label) {
  cap <- capture_fit(function() lavaan::cfa(model,data=dat,ordered=items,
    estimator="WLSMV",parameterization="theta",std.lv=TRUE))
  if (!is.na(cap$error)) stop(label," failed: ",cap$error)
  fit <- cap$object
  conv <- isTRUE(tryCatch(lavaan::lavInspect(fit,"converged"),error=function(e) FALSE))
  post <- tryCatch(lavaan::lavInspect(fit,"post.check"),error=function(e) NA)
  if (!conv || !isTRUE(post)) stop(label," failed convergence/post-check; inspect outputs before reporting.")
  std <- lavaan::standardizedSolution(fit,type="std.all",ci=TRUE)
  load <- std[std$op=="=~",,drop=FALSE]
  crave <- do.call(rbind,lapply(split(load$est.std,load$lhs),function(lam) {
    sumlam2 <- sum(lam)^2
    data.frame(CR=sumlam2/(sumlam2+sum(1-lam^2)),AVE=mean(lam^2))
  }))
  crave$factor <- rownames(crave); rownames(crave) <- NULL
  list(fit=fit,summary=data.frame(model=label,n=nrow(dat),converged=conv,
       post_check=as.character(post),fit_measures(fit)),
       loadings=load,crave=crave,warnings=paste(cap$warnings,collapse=" | "))
}
cat("Fitting 8-factor ordinal WLSMV CFA...\n")
cfa8 <- fit_cfa(model8,"Eight-factor ordinal CFA")
cat("Fitting 7-factor ordinal WLSMV comparison CFA...\n")
cfa7 <- fit_cfa(model7,"Seven-factor ordinal CFA")
write_csv(rbind(cfa8$summary,cfa7$summary),"AI_CFA_Fit_And_Convergence.csv")
write_csv(cfa8$loadings,"AI_CFA_Standardized_Loadings_8factor.csv")
write_csv(cfa7$loadings,"AI_CFA_Standardized_Loadings_7factor.csv")
write_csv(cfa8$crave,"AI_CFA_CR_AVE_8factor.csv")
write_csv(cfa7$crave,"AI_CFA_CR_AVE_7factor.csv")
write_csv(data.frame(model="8-factor",warnings=cfa8$warnings),"AI_CFA_Warnings.csv")
write_csv(data.frame(model="7-factor",warnings=cfa7$warnings),"AI_CFA_7factor_Warnings.csv")
# Alpha is reported as descriptive reliability, not a substitute for ordinal CFA.
alpha <- do.call(rbind,lapply(names(constructs),function(nm) {
  a <- psych::alpha(dat[constructs[[nm]]],check.keys=FALSE,warnings=FALSE)
  data.frame(factor=nm,items=length(constructs[[nm]]),alpha=unname(a$total$raw_alpha))
}))
write_csv(alpha,"AI_Cronbach_Alpha.csv")
# HTMT/HTMT2 diagnostics are retained as returned by semTools; failures are logged.
htmt1 <- capture_fit(function() semTools::htmt(model8,data=dat,ordered=items,htmt2=FALSE))
htmt2 <- capture_fit(function() semTools::htmt(model8,data=dat,ordered=items,htmt2=TRUE))
if (is.na(htmt1$error)) {
  write_csv(as.data.frame(as.table(as.matrix(htmt1$object))),"AI_HTMT.csv")
} else {
  writeLines(htmt1$error,file.path(out,"AI_HTMT_ERROR.txt"))
}
if (is.na(htmt2$error)) {
  write_csv(as.data.frame(as.table(as.matrix(htmt2$object))),"AI_HTMT2.csv")
} else {
  writeLines(htmt2$error,file.path(out,"AI_HTMT2_ERROR.txt"))
}

sem_model <- paste0(model8,"
 CognitiveAITrust ~ ContentRelevance + Personalization + PerceivedTransparency + PrivacyConcern + AILiteracy
 AffectiveAITrust ~ ContentRelevance + Personalization + PerceivedTransparency + PrivacyConcern + AILiteracy
 PurchaseIntention ~ CognitiveAITrust + AffectiveAITrust + ContentRelevance + Personalization
")
fit_sem <- function(method) {
  ctrl <- if (method=="nlminb") list(iter.max=50000,eval.max=100000) else list(maxit=50000,reltol=1e-10)
  cap <- capture_fit(function() do.call(lavaan::sem,list(model=sem_model,data=dat,ordered=items,
    estimator="WLSMV",parameterization="theta",std.lv=TRUE,optim.method=method,control=ctrl)))
  if (!is.na(cap$error)) return(list(method=method,fit=NULL,error=cap$error,warnings=cap$warnings,
    converged=FALSE,post=NA,iterations=NA,max_gradient=NA,hessian_min=NA,vcov_min=NA))
  fit <- cap$object
  safe <- function(what) tryCatch(lavaan::lavInspect(fit,what),error=function(e) NULL)
  grad <- suppressWarnings(as.numeric(unlist(safe("optim.gradient")))); grad <- grad[is.finite(grad)]
  hess <- tryCatch(as.matrix(safe("hessian")),error=function(e) NULL)
  vc <- tryCatch(as.matrix(safe("vcov")),error=function(e) NULL)
  list(method=method,fit=fit,error=NA_character_,warnings=cap$warnings,
       converged=isTRUE(safe("converged")),post=as.character(safe("post.check"))[1],
       iterations=as.numeric(safe("iterations"))[1],
       max_gradient=if(length(grad)) max(abs(grad)) else NA_real_,
       hessian_min=min_eigen(hess),vcov_min=min_eigen(vc))
}
cat("Fitting WLSMV SEM with nlminb...\n")
sem1 <- fit_sem("nlminb")
cat("Fitting WLSMV SEM with BFGS sensitivity optimizer...\n")
sem2 <- fit_sem("BFGS")
sems <- list(sem1,sem2)
diag <- do.call(rbind,lapply(sems,function(x) data.frame(optimizer=x$method,converged=x$converged,
  post_check=x$post,iterations=x$iterations,max_abs_gradient=x$max_gradient,
  hessian_min_eigenvalue=x$hessian_min,vcov_min_eigenvalue=x$vcov_min,
  error=x$error,warnings=paste(x$warnings,collapse=" | "))))
write_csv(diag,"AI_SEM_Optimizer_And_Warning_Diagnostics.csv")
extract_sem <- function(x) {
  valid <- !is.null(x$fit) && isTRUE(x$converged) && identical(tolower(x$post),"true")
  if (!valid) return(NULL)
  fit <- x$fit; tag <- x$method
  write_csv(data.frame(optimizer=tag,n=nrow(dat),converged=x$converged,post_check=x$post,
                       fit_measures(fit)),paste0("AI_SEM_Fit_",tag,".csv"))
  pe <- lavaan::parameterEstimates(fit,standardized=TRUE,ci=TRUE)
  write_csv(pe,paste0("AI_SEM_Parameters_",tag,".csv"))
  st <- lavaan::standardizedSolution(fit,type="std.all",ci=TRUE)
  paths <- st[st$op=="~",,drop=FALSE]
  paths$Holm_adjusted_p <- p.adjust(paths$pvalue,method="holm")
  paths$significant_Holm_0_05 <- !is.na(paths$Holm_adjusted_p) & paths$Holm_adjusted_p<.05
  write_csv(paths,paste0("AI_SEM_Standardized_Paths_Holm_",tag,".csv"))
  r2 <- tryCatch(lavaan::lavInspect(fit,"r2"),error=function(e) NULL)
  if (!is.null(r2)) write_csv(data.frame(construct=names(r2),R2=as.numeric(r2)),paste0("AI_SEM_R2_",tag,".csv"))
  corlv <- tryCatch(as.matrix(lavaan::lavInspect(fit,"cor.lv")),error=function(e) NULL)
  if (!is.null(corlv)) write_csv(as.data.frame(corlv),paste0("AI_SEM_Latent_Correlations_",tag,".csv"))
  invisible(paths)
}
paths1 <- extract_sem(sem1); paths2 <- extract_sem(sem2)
if (is.null(paths1) && is.null(paths2)) stop("Neither SEM optimizer passed convergence and lavaan post-check.")
if (!is.null(paths1) && !is.null(paths2)) {
  key <- c("lhs","op","rhs")
  z <- merge(paths1[,c(key,"est.std","pvalue")],paths2[,c(key,"est.std","pvalue")],
             by=key,suffixes=c("_nlminb","_BFGS"),all=TRUE)
  z$absolute_standardized_difference <- abs(z$est.std_nlminb-z$est.std_BFGS)
  write_csv(z,"AI_SEM_Optimizer_Path_Sensitivity.csv")
}
summary <- c(
  "Vietnam AI ordinal CFA/SEM reproduction",
  paste0("Source workbook: ",basename(input)),
  paste0("N: ",nrow(dat),"; ordered indicators: ",length(items)),
  "Estimator: WLSMV; parameterization: theta; std.lv=TRUE.",
  "PC4 excluded; no imputation; no response values changed.",
  paste0("8-factor CFA converged: ",isTRUE(lavaan::lavInspect(cfa8$fit,"converged"))),
  paste0("8-factor CFA warnings: ",if(nzchar(cfa8$warnings)) cfa8$warnings else "None captured"),
  paste0("nlminb SEM converged: ",sem1$converged),
  paste0("BFGS SEM converged: ",sem2$converged),
  paste0("nlminb warnings: ",if(length(sem1$warnings)) paste(sem1$warnings,collapse=" | ") else "None captured"),
  paste0("BFGS warnings: ",if(length(sem2$warnings)) paste(sem2$warnings,collapse=" | ") else "None captured"),
  "Holm adjustment is applied to the 14 structural paths separately for each optimizer.",
  "This source measures AI trust but not platform trust; it does not estimate cross-target transfer."
)
writeLines(summary,file.path(out,"REPRODUCTION_SUMMARY.txt"))
capture.output(sessionInfo(),file=file.path(out,"R_sessionInfo.txt"))
cat(paste(summary,collapse="\n"),"\nOutputs saved to: ",out,"\n",sep="")
