package com.meseta.inventario.dto;

import jakarta.validation.Constraint;
import jakarta.validation.ConstraintValidator;
import jakarta.validation.ConstraintValidatorContext;
import jakarta.validation.Payload;
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;
import java.util.Set;

/** Comprueba que el IVA es uno de los tipos permitidos: 4, 10 o 21. */
@Target(ElementType.FIELD)
@Retention(RetentionPolicy.RUNTIME)
@Constraint(validatedBy = IvaValido.Validador.class)
public @interface IvaValido {

    String message() default "el IVA debe ser 4, 10 o 21";

    Class<?>[] groups() default {};

    Class<? extends Payload>[] payload() default {};

    class Validador implements ConstraintValidator<IvaValido, Integer> {

        private static final Set<Integer> PERMITIDOS = Set.of(4, 10, 21);

        @Override
        public boolean isValid(Integer iva, ConstraintValidatorContext context) {
            // Si falta el valor, el error lo da @NotNull.
            return iva == null || PERMITIDOS.contains(iva);
        }
    }
}
